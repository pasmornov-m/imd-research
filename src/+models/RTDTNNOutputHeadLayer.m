classdef RTDTNNOutputHeadLayer < nnet.layer.Layer & nnet.layer.Formattable
    %RTDTNNOutputHeadLayer Sequence-to-one regression head for RTDTNN.
    %
    % Inputs:
    %   X : transformer output, format CBT, size [dModel,B,T]
    %   U : original normalized input window, format CBT, [numFeatures,B,T]
    %
    % Output:
    %   Y : format CBT, size [2,B,1]
    %
    % Modes:
    %   direct: two output values (the original RTDTNN head).
    %   dynamicPolynomial: predict K complex coefficients from the flattened
    %       transformer output, then combine them with the K complex basis
    %       terms at the final (current) time position. This is an extension
    %       added for comparison with the user's Mamba experiment.

    properties
        ModelDim
        SequenceLength
        NumHidden
        OutputMode
        NumPolynomialTerms
        BasisStartChannel
    end

    properties (Learnable)
        WFC
        BFC
        WOutput
        BOutput
    end

    methods
        function layer = RTDTNNOutputHeadLayer( ...
                modelDim, sequenceLength, numHidden, outputMode, ...
                numPolynomialTerms, basisStartChannel, name)

            layer.Name = char(name);
            layer.Description = "RTDTNN flatten, FC and I/Q output head";
            layer.Type = "RTDTNN Output Head";
            layer.NumInputs = 2;

            layer.ModelDim = modelDim;
            layer.SequenceLength = sequenceLength;
            layer.NumHidden = numHidden;
            layer.OutputMode = string(outputMode);
            layer.NumPolynomialTerms = numPolynomialTerms;
            layer.BasisStartChannel = basisStartChannel;

            flattenedDim = modelDim * sequenceLength;

            if layer.OutputMode == "direct"
                outputDim = 2;
            elseif layer.OutputMode == "dynamicPolynomial"
                outputDim = 2 * numPolynomialTerms;
            else
                error("Unsupported RTDTNN output mode: %s", layer.OutputMode);
            end

            layer.WFC = models.RTDTNNOutputHeadLayer.initGlorot(numHidden, flattenedDim);
            layer.BFC = zeros(numHidden, 1, "single");
            layer.WOutput = models.RTDTNNOutputHeadLayer.initGlorot(outputDim, numHidden);
            layer.BOutput = zeros(outputDim, 1, "single");
        end

        function Z = predict(layer, X, U)
            Z = forwardHead(layer, X, U);
        end

        function Z = forward(layer, X, U)
            Z = forwardHead(layer, X, U);
        end
    end

    methods (Access = private)
        function Z = forwardHead(layer, X, U)
            Xraw = stripdims(X);  % [D,B,T]
            Uraw = stripdims(U);  % [F,B,T]

            D = layer.ModelDim;
            T = layer.SequenceLength;
            B = size(Xraw, 2);

            assert(size(Xraw,1) == D && size(Xraw,3) == T, ...
                "Unexpected transformer output dimensions.");
            assert(size(Uraw,2) == B && size(Uraw,3) == T, ...
                "RTDTNN output head received inconsistent input-window dimensions.");

            % Flatten the full T-by-dModel transformer representation.
            Xflat = reshape(permute(Xraw, [1 3 2]), [D*T, B]);
            H = tanh(layer.WFC * Xflat + layer.BFC);
            rawOutput = layer.WOutput * H + layer.BOutput;

            if layer.OutputMode == "direct"
                Y = rawOutput;
            else
                K = layer.NumPolynomialTerms;
                startChannel = layer.BasisStartChannel;
                realIdx = startChannel + (0:2:(2*K-2));
                imagIdx = realIdx + 1;

                assert(max(imagIdx) <= size(Uraw,1), ...
                    "Polynomial basis indices exceed the input feature count.");

                % Coefficients c_k = a_k + j*b_k.
                coeffReal = rawOutput(1:K, :);
                coeffImag = rawOutput(K+1:2*K, :);

                % The polynomial head uses the basis at the current sample n.
                basisNow = Uraw(:,:,T);
                phiReal = basisNow(realIdx, :);
                phiImag = basisNow(imagIdx, :);

                yReal = sum(coeffReal .* phiReal - coeffImag .* phiImag, 1);
                yImag = sum(coeffReal .* phiImag + coeffImag .* phiReal, 1);
                Y = cat(1, yReal, yImag);
            end

            Z = dlarray(reshape(Y, [2, B, 1]), "CBT");
        end
    end

    methods (Static, Access = private)
        function W = initGlorot(fanOut, fanIn)
            limit = sqrt(6 / (fanIn + fanOut));
            W = single((2 * rand(fanOut, fanIn) - 1) * limit);
        end
    end
end

