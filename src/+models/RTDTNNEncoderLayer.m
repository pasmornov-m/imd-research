classdef RTDTNNEncoderLayer < nnet.layer.Layer & nnet.layer.Formattable
    %RTDTNNEncoderLayer Dual-band RTDTNN transformer block.
    %
    % Input/output format: CBT = [channels, batch, time].
    % The layer implements:
    %   1) Linear input embedding.
    %   2) Fixed sinusoidal positional encoding.
    %   3) Multi-head self-attention over the complete supplied window.
    %   4) Residual connection + layer normalization.
    %   5) RTDTNN convolutional FFN: Conv1D(kernel=1) maps T -> dFF,
    %      then Conv1D(kernel=1) maps dFF -> T, shared across dModel.
    %   6) Residual connection + layer normalization.
    %
    % This is a sequence-to-one behavioral model at network level. Each
    % input window ends at the target instant, so unrestricted attention
    % within this window does not access future samples.

    properties
        InputDim
        ModelDim
        NumHeads
        HeadDim
        SequenceLength
        FeedForwardDim
        Epsilon = 1e-5
        PositionalEncoding
        UsePositionalEncoding = true
    end

    properties (Learnable)
        WEmbedding
        BEmbedding

        WQuery
        WKey
        WValue
        WOutput
        BQuery
        BKey
        BValue
        BOutput

        GammaAttention
        BetaAttention
        GammaFFN
        BetaFFN

        WFFN1
        BFFN1
        WFFN2
        BFFN2
    end

    methods
        function layer = RTDTNNEncoderLayer( ...
                inputDim, modelDim, numHeads, sequenceLength, ...
                feedForwardDim, name, usePositionalEncoding)

            layer.Name = char(name);
            layer.Description = "RTDTNN embedding, multi-head attention and convolutional FFN";
            layer.Type = "RTDTNN Encoder";

            layer.InputDim = inputDim;
            layer.ModelDim = modelDim;
            layer.NumHeads = numHeads;
            layer.HeadDim = modelDim / numHeads;
            layer.SequenceLength = sequenceLength;
            layer.FeedForwardDim = feedForwardDim;

            assert(mod(modelDim, numHeads) == 0, ...
                "modelDim must be divisible by numHeads.");
            assert(sequenceLength >= 2, ...
                "sequenceLength must be at least two.");

            D = modelDim;
            F = inputDim;
            T = sequenceLength;
            FF = feedForwardDim;

            if nargin < 7 || isempty(usePositionalEncoding)
                usePositionalEncoding = true;
            end

            layer.UsePositionalEncoding = logical(usePositionalEncoding);

            % Input embedding.
            layer.WEmbedding = models.RTDTNNEncoderLayer.initGlorot(D, F);
            layer.BEmbedding = zeros(D, 1, "single");

            % Multi-head attention projections.
            layer.WQuery = models.RTDTNNEncoderLayer.initGlorot(D, D);
            layer.WKey = models.RTDTNNEncoderLayer.initGlorot(D, D);
            layer.WValue = models.RTDTNNEncoderLayer.initGlorot(D, D);
            layer.WOutput = models.RTDTNNEncoderLayer.initGlorot(D, D);
            layer.BQuery = zeros(D, 1, "single");
            layer.BKey = zeros(D, 1, "single");
            layer.BValue = zeros(D, 1, "single");
            layer.BOutput = zeros(D, 1, "single");

            % Layer-normalization parameters.
            layer.GammaAttention = ones(D, 1, "single");
            layer.BetaAttention = zeros(D, 1, "single");
            layer.GammaFFN = ones(D, 1, "single");
            layer.BetaFFN = zeros(D, 1, "single");

            % Paper-specific Conv1D(kernel=1) FFN.
            % The time axis is treated as the channel axis in these two
            % pointwise convolutions: T -> FF -> T, independently for each
            % embedding channel and batch element.
            layer.WFFN1 = models.RTDTNNEncoderLayer.initGlorot(FF, T);
            layer.BFFN1 = zeros(FF, 1, "single");
            layer.WFFN2 = models.RTDTNNEncoderLayer.initGlorot(T, FF);
            layer.BFFN2 = zeros(T, 1, "single");

            if layer.UsePositionalEncoding
                layer.PositionalEncoding = models.RTDTNNEncoderLayer.makeSinusoidalEncoding(D, T);
            else
                layer.PositionalEncoding = [];
            end

        end

        function Z = predict(layer, X)
            Z = forwardBlock(layer, X);
        end

        function Z = forward(layer, X)
            Z = forwardBlock(layer, X);
        end
    end

    methods (Access = private)
        function Z = forwardBlock(layer, X)

            Xraw = stripdims(X);              % [F,B,T]
            D = layer.ModelDim;
            H = layer.NumHeads;
            Dh = layer.HeadDim;
            B = size(Xraw, 2);
            T = size(Xraw, 3);

            assert(size(Xraw,1) == layer.InputDim, ...
                "RTDTNN encoder received an unexpected feature dimension.");
            assert(T == layer.SequenceLength, ...
                "RTDTNN expects a fixed window length of %d, received %d.", ...
                layer.SequenceLength, T);

            % ---------------------------------------------------------
            % Input embedding + optional positional encoding
            % ---------------------------------------------------------
            Xp = pagemtimes(layer.WEmbedding, Xraw) + ...
                reshape(layer.BEmbedding, [D, 1, 1]);

            if layer.UsePositionalEncoding
                referenceData = extractdata(Xraw);
                PE = cast(layer.PositionalEncoding, "like", referenceData);
                Xp = Xp + reshape(PE, [D, 1, T]);
            end

            % ---------------------------------------------------------
            % Multi-head self-attention
            % ---------------------------------------------------------
            Q = pagemtimes(layer.WQuery, Xp) + ...
                reshape(layer.BQuery, [D, 1, 1]);
            K = pagemtimes(layer.WKey, Xp) + ...
                reshape(layer.BKey, [D, 1, 1]);
            V = pagemtimes(layer.WValue, Xp) + ...
                reshape(layer.BValue, [D, 1, 1]);

            headOutputs = cell(H, 1);
            scale = sqrt(single(Dh));

            for h = 1:H
                channelIdx = (h-1)*Dh + (1:Dh);

                % [Dh,B,T] -> [Dh,T,B]
                qh = permute(Q(channelIdx,:,:), [1 3 2]);
                kh = permute(K(channelIdx,:,:), [1 3 2]);
                vh = permute(V(channelIdx,:,:), [1 3 2]);

                % [T,Dh,B] x [Dh,T,B] -> [T,T,B]
                scores = pagemtimes(permute(qh, [2 1 3]), kh) ./ scale;

                % Stable softmax over key positions (dimension 2).
                scores = scores - max(scores, [], 2);
                attentionWeights = exp(scores);
                attentionWeights = attentionWeights ./ ...
                    sum(attentionWeights, 2);

                % [Dh,T,B] x [T,T,B] -> [Dh,T,B]
                context = pagemtimes(vh, permute(attentionWeights, [2 1 3]));

                % Return to [Dh,B,T].
                headOutputs{h} = permute(context, [1 3 2]);
            end

            attentionConcat = cat(1, headOutputs{:});  % [D,B,T]
            attentionOutput = pagemtimes(layer.WOutput, attentionConcat) + ...
                reshape(layer.BOutput, [D, 1, 1]);

            % First residual + LayerNorm.
            X1 = models.RTDTNNEncoderLayer.layerNormChannels( ...
                Xp + attentionOutput, ...
                layer.GammaAttention, layer.BetaAttention, layer.Epsilon);

            % ---------------------------------------------------------
            % RTDTNN convolutional FFN
            % ---------------------------------------------------------
            % Treat temporal positions as Conv1D channels. This reproduces
            % the paper's pointwise Conv1D mapping T -> dFF -> T.
            X1TimeMajor = permute(X1, [3 1 2]);  % [T,D,B]

            FF1 = pagemtimes(layer.WFFN1, X1TimeMajor) + ...
                reshape(layer.BFFN1, [layer.FeedForwardDim, 1, 1]);
            FF1 = tanh(FF1);

            FF2 = pagemtimes(layer.WFFN2, FF1) + ...
                reshape(layer.BFFN2, [T, 1, 1]);
            FF2 = permute(FF2, [2 3 1]);        % [D,B,T]

            % Second residual + LayerNorm.
            X2 = models.RTDTNNEncoderLayer.layerNormChannels( ...
                X1 + FF2, layer.GammaFFN, layer.BetaFFN, layer.Epsilon);

            Z = dlarray(X2, "CBT");
        end
    end

    methods (Static, Access = private)
        function W = initGlorot(fanOut, fanIn)
            limit = sqrt(6 / (fanIn + fanOut));
            W = single((2 * rand(fanOut, fanIn) - 1) * limit);
        end

        function PE = makeSinusoidalEncoding(modelDim, sequenceLength)
            % Position zero is the oldest sample; the final column is n.
            PE = zeros(modelDim, sequenceLength, "single");
            for t = 0:(sequenceLength-1)
                for d = 0:(modelDim-1)
                    pairIndex = floor(d / 2);
                    denominator = 10000^(2 * pairIndex / modelDim);
                    if mod(d, 2) == 0
                        PE(d+1, t+1) = sin(t / denominator);
                    else
                        PE(d+1, t+1) = cos(t / denominator);
                    end
                end
            end
        end

        function Y = layerNormChannels(X, gamma, beta, epsilon)
            % Layer normalization over the feature/channel dimension.
            mu = mean(X, 1);
            variance = mean((X - mu).^2, 1);
            Xhat = (X - mu) ./ sqrt(variance + epsilon);
            D = size(X, 1);
            Y = Xhat .* reshape(gamma, [D, 1, 1]) + ...
                reshape(beta, [D, 1, 1]);
        end
    end
end

