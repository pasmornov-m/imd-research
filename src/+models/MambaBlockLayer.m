classdef MambaBlockLayer < nnet.layer.Layer & nnet.layer.Formattable
    % Mamba-style selective state-space block for CBT sequence data.
    %
    % The block contains:
    %   1) pre-normalization;
    %   2) input projection into signal and gate streams;
    %   3) causal depthwise convolution + SiLU;
    %   4) input-dependent low-rank delta projection and B/C projections;
    %   5) diagonal selective SSM with a differentiable parallel prefix scan;
    %   6) skip connection and output projection.
    %
    % This is a MATLAB reference implementation. It reproduces the core
    % selective-SSM structure but does not use the fused CUDA selective-scan
    % kernel from the official PyTorch implementation.

    properties
        ModelDimension
        StateDimension
        ExpandFactor
        InnerDimension
        DtRank
        ConvKernelSize
        Epsilon = 1e-5
        MaxDelta = 0.5
        MaxA = 16
    end

    properties (Learnable)
        NormScale
        NormBias

        InputWeights
        InputBias

        ConvWeights
        ConvBias

        SelectWeights
        SelectBias
        DeltaWeights
        DeltaBias

        ALog
        D

        OutputWeights
        OutputBias
    end

    methods
        function layer = MambaBlockLayer( ...
                modelDimension, stateDimension, expandFactor, ...
                convKernelSize, name)

            if nargin < 5
                name = "mamba_block";
            end

            validateattributes(modelDimension, {'numeric'}, ...
                {'scalar','integer','positive'});
            validateattributes(stateDimension, {'numeric'}, ...
                {'scalar','integer','positive'});
            validateattributes(expandFactor, {'numeric'}, ...
                {'scalar','integer','positive'});
            validateattributes(convKernelSize, {'numeric'}, ...
                {'scalar','integer','positive'});

            layer.Name = char(name);
            layer.Description = ...
                "Mamba-style selective state-space sequence block";

            layer.ModelDimension = modelDimension;
            layer.StateDimension = stateDimension;
            layer.ExpandFactor = expandFactor;
            layer.InnerDimension = modelDimension * expandFactor;
            layer.DtRank = max(1, ceil(modelDimension / 16));
            layer.ConvKernelSize = convKernelSize;

            dModel = modelDimension;
            dState = stateDimension;
            dInner = layer.InnerDimension;
            dtRank = layer.DtRank;
            kernelSize = convKernelSize;

            layer.NormScale = ones(dModel, 1, 'single');
            layer.NormBias = zeros(dModel, 1, 'single');

            layer.InputWeights = single(randn(2*dInner, dModel)) * ...
                sqrt(2 / (dModel + 2*dInner));
            layer.InputBias = zeros(2*dInner, 1, 'single');

            layer.ConvWeights = single(randn(dInner, kernelSize)) * ...
                sqrt(1 / kernelSize);
            layer.ConvBias = zeros(dInner, 1, 'single');

            % The input projection emits a low-rank delta representation
            % plus the input-dependent B and C state vectors.
            numSelectFeatures = dtRank + 2*dState;
            layer.SelectWeights = single(randn( ...
                numSelectFeatures, dInner)) * ...
                sqrt(2 / (dInner + numSelectFeatures));
            layer.SelectBias = zeros(numSelectFeatures, 1, 'single');

            % Mamba-style low-rank delta projection (dt_rank -> inner_dim).
            layer.DeltaWeights = single(0.1 * randn(dInner, dtRank));

            % softplus(DeltaBias) is initialized near 0.1.
            dtInitial = single(0.1);
            dtBiasInitial = log(exp(dtInitial) - 1);
            layer.DeltaBias = repmat(dtBiasInitial, dInner, 1);

            % Negative diagonal A = -exp(ALog), initialized with rates 1..N.
            layer.ALog = repmat(log(single(1:dState)), dInner, 1);
            layer.D = ones(dInner, 1, 'single');

            layer.OutputWeights = single(randn(dModel, dInner)) * ...
                sqrt(2 / (dModel + dInner));
            layer.OutputBias = zeros(dModel, 1, 'single');
        end

        function Z = predict(layer, X)
            Z = layer.runBlock(X);
        end

        function Z = forward(layer, X)
            Z = layer.runBlock(X);
        end
    end

    methods (Access = private)
        function value = unformatLearnable(~, value)
            if isa(value, 'dlarray')
                value = stripdims(value);
            end
        end

        function Z = runBlock(layer, X)

            % Work with unformatted arrays internally; restore CBT on output.
            X = stripdims(X);

            dModel = layer.ModelDimension;
            dState = layer.StateDimension;
            dInner = layer.InnerDimension;
            kernelSize = layer.ConvKernelSize;

            batchSize = size(X, 2);
            sequenceLength = size(X, 3);

            % Learnables are unformatted in dlnetwork. stripdims also makes
            % this method robust to learnables that carry dimension labels.
            normScale = layer.unformatLearnable(layer.NormScale);
            normBias = layer.unformatLearnable(layer.NormBias);
            inputWeights = layer.unformatLearnable(layer.InputWeights);
            inputBias = layer.unformatLearnable(layer.InputBias);
            convWeights = layer.unformatLearnable(layer.ConvWeights);
            convBias = layer.unformatLearnable(layer.ConvBias);
            selectWeights = layer.unformatLearnable(layer.SelectWeights);
            selectBias = layer.unformatLearnable(layer.SelectBias);
            deltaWeights = layer.unformatLearnable(layer.DeltaWeights);
            deltaBias = layer.unformatLearnable(layer.DeltaBias);
            aLog = layer.unformatLearnable(layer.ALog);
            skipD = layer.unformatLearnable(layer.D);
            outputWeights = layer.unformatLearnable(layer.OutputWeights);
            outputBias = layer.unformatLearnable(layer.OutputBias);

            % Pre-normalization over feature channels, independently per
            % batch item and time step.
            meanX = mean(X, 1);
            centeredX = X - meanX;
            varianceX = mean(centeredX.^2, 1);
            XNorm = centeredX ./ sqrt(varianceX + layer.Epsilon);
            XNorm = XNorm .* reshape(normScale, [dModel 1 1]) + ...
                reshape(normBias, [dModel 1 1]);

            % Input projection. The second stream is the multiplicative gate.
            XNormFlat = reshape(XNorm, dModel, batchSize*sequenceLength);
            projectedFlat = inputWeights * XNormFlat + inputBias;
            projected = reshape(projectedFlat, [2*dInner batchSize sequenceLength]);

            XStream = projected(1:dInner, :, :);
            ZGate = projected(dInner+1:end, :, :);

            % Causal depthwise convolution. Each hidden channel has its own
            % short FIR kernel; no future samples are accessed.
            XConv = zeros(size(XStream), 'like', XStream);
            zeroStream = zeros(size(XStream), 'like', XStream);

            for k = 1:kernelSize
                if k > sequenceLength
                    break;
                end

                if k == 1
                    shifted = XStream;
                else
                    shifted = cat(3, ...
                        zeroStream(:, :, 1:k-1), ...
                        XStream(:, :, 1:sequenceLength-k+1));
                end

                XConv = XConv + ...
                    reshape(convWeights(:, k), [dInner 1 1]) .* shifted;
            end

            XConv = XConv + reshape(convBias, [dInner 1 1]);
            XConv = XConv ./ (1 + exp(-XConv)); % SiLU

            % Input-dependent selective parameters. The projection produces
            % low-rank delta features and the state vectors B_n and C_n.
            XConvFlat = reshape(XConv, dInner, batchSize*sequenceLength);
            selectFlat = selectWeights * XConvFlat + selectBias;
            selectParams = reshape(selectFlat, ...
                [layer.DtRank + 2*dState batchSize sequenceLength]);

            dtLatent = selectParams(1:layer.DtRank, :, :);
            dtFlat = deltaWeights * reshape( ...
                dtLatent, layer.DtRank, batchSize*sequenceLength) + deltaBias;
            deltaRaw = reshape(dtFlat, ...
                [dInner batchSize sequenceLength]);

            % Stable softplus, followed by a conservative upper bound.
            delta = max(deltaRaw, 0) + log(1 + exp(-abs(deltaRaw)));
            delta = min(delta, layer.MaxDelta);

            BInput = selectParams(layer.DtRank+1:layer.DtRank+dState, :, :);
            CInput = selectParams(layer.DtRank+dState+1:end, :, :);

            % Diagonal continuous-time state matrix A. Capping its magnitude
            % protects the parallel recurrence from extreme exponentials.
            A = -exp(min(aLog, log(layer.MaxA)));
            A4 = reshape(A, [dInner dState 1 1]);
            Delta4 = reshape(delta, [dInner 1 batchSize sequenceLength]);

            % Mamba-style selective discretization:
            % Abar = exp(delta*A),  b_n = delta .* B_n .* u_n.
            ASequence = exp(A4 .* Delta4);
            B4 = reshape(BInput, [1 dState batchSize sequenceLength]);
            U4 = reshape(XConv, [dInner 1 batchSize sequenceLength]);
            BSequence = Delta4 .* B4 .* U4;

            % Parallel inclusive scan of affine state transitions.
            % Each transition is (A_t, b_t): s_t = A_t*s_(t-1) + b_t.
            % The associative composition is implemented with log2(T)
            % vectorized stages instead of a MATLAB loop over every sample.
            AScan = ASequence;
            BScan = BSequence;
            offset = 1;

            while offset < sequenceLength
                APrevious = cat(4, ...
                    ones(dInner, dState, batchSize, offset, 'like', AScan), ...
                    AScan(:, :, :, 1:sequenceLength-offset));
                BPrevious = cat(4, ...
                    zeros(dInner, dState, batchSize, offset, 'like', BScan), ...
                    BScan(:, :, :, 1:sequenceLength-offset));

                AOld = AScan;
                BOld = BScan;

                AScan = AOld .* APrevious;
                BScan = BOld + AOld .* BPrevious;

                offset = 2 * offset;
            end

            % Initial state is zero at the beginning of each supplied window.
            % Context samples in the training/inference code warm up this state.
            C4 = reshape(CInput, [1 dState batchSize sequenceLength]);
            SSMOutput = sum(BScan .* C4, 2);
            SSMOutput = reshape(SSMOutput, ...
                [dInner batchSize sequenceLength]);

            % Mamba skip path, multiplicative gate and output projection.
            SSMOutput = SSMOutput + ...
                reshape(skipD, [dInner 1 1]) .* XConv;

            GateActivation = ZGate ./ (1 + exp(-ZGate));
            SSMOutput = SSMOutput .* GateActivation;

            SSMFlat = reshape(SSMOutput, dInner, batchSize*sequenceLength);
            OutputFlat = outputWeights * SSMFlat + outputBias;
            Output = reshape(OutputFlat, [dModel batchSize sequenceLength]);

            % Residual connection.
            Output = Output + X;
            Z = dlarray(Output, 'CBT');
        end
    end
end
