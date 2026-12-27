classdef DynamicPolynomialHeadLayer < nnet.layer.Layer & nnet.layer.Formattable
    % Predict time-varying complex coefficients for a fixed complex basis.
    % Input channels are [Mamba hidden state; original feature vector].
    % The original feature vector must contain seven complex basis terms in
    % channels 5:18, ordered as consecutive Re/Im pairs.

    properties
        HiddenDimension
        NumTerms
        FeatureDimension = 18
    end

    properties (Learnable)
        CoefficientWeights
        CoefficientBias
        BaseCoefficients
    end

    methods
        function layer = DynamicPolynomialHeadLayer( ...
                hiddenDimension, numTerms, name)

            if nargin < 3
                name = "dynamic_polynomial_head";
            end

            validateattributes(hiddenDimension, {'numeric'}, ...
                {'scalar','integer','positive'});
            validateattributes(numTerms, {'numeric'}, ...
                {'scalar','integer','positive'});

            if numTerms ~= 7
                error("This implementation expects seven complex polynomial terms.");
            end

            layer.Name = char(name);
            layer.Description = ...
                "Dynamic complex polynomial coefficient reconstruction";
            layer.HiddenDimension = hiddenDimension;
            layer.NumTerms = numTerms;

            % Small dynamic correction around trainable static coefficients.
            layer.CoefficientWeights = single(0.01 * randn( ...
                2*numTerms, hiddenDimension));
            layer.CoefficientBias = zeros(2*numTerms, 1, 'single');
            layer.BaseCoefficients = zeros(2*numTerms, 1, 'single');
        end

        function Y = predict(layer, X)
            Y = layer.applyHead(X);
        end

        function Y = forward(layer, X)
            Y = layer.applyHead(X);
        end
    end

    methods (Access = private)
        function value = unformatLearnable(~, value)
            if isa(value, 'dlarray')
                value = stripdims(value);
            end
        end

        function Y = applyHead(layer, X)

            X = stripdims(X);

            dHidden = layer.HiddenDimension;
            numTerms = layer.NumTerms;

            batchSize = size(X, 2);
            sequenceLength = size(X, 3);

            assert(size(X, 1) == dHidden + layer.FeatureDimension, ...
                'DynamicPolynomialHeadLayer:InputDimensionMismatch', ...
                ['Expected %d input channels (%d hidden + %d original), ' ...
                'received %d.'], ...
                dHidden + layer.FeatureDimension, ...
                dHidden, layer.FeatureDimension, size(X, 1));

            H = X(1:dHidden, :, :);
            OriginalFeatures = X(dHidden+1:end, :, :);

            if size(OriginalFeatures, 1) ~= layer.FeatureDimension
                error("DynamicPolynomialHeadLayer:Expected18Features", ...
                    "Expected 18 original input features, received %d.", ...
                    size(OriginalFeatures, 1));
            end

            W = layer.unformatLearnable(layer.CoefficientWeights);
            b = layer.unformatLearnable(layer.CoefficientBias);
            base = layer.unformatLearnable(layer.BaseCoefficients);

            HFlat = reshape(H, dHidden, batchSize*sequenceLength);
            coefficientFlat = W * HFlat + b;
            coefficients = reshape(coefficientFlat, ...
                [2*numTerms batchSize sequenceLength]);
            coefficients = coefficients + reshape(base, ...
                [2*numTerms 1 1]);

            % Seven complex polynomial basis terms are stored in U(5:18,:):
            % z3, z3*p1, z3*p2, z3*p1^2, z3*p1*p2, z3*p1^3, z3*p2^3.
            polynomialFeatures = OriginalFeatures(5:18, :, :);
            phiReal = polynomialFeatures(1:2:end, :, :);
            phiImag = polynomialFeatures(2:2:end, :, :);

            coefficientReal = coefficients(1:numTerms, :, :);
            coefficientImag = coefficients(numTerms+1:end, :, :);

            % Complex sum: y = sum_k theta_k * phi_k.
            yReal = sum( ...
                coefficientReal .* phiReal - coefficientImag .* phiImag, 1);
            yImag = sum( ...
                coefficientReal .* phiImag + coefficientImag .* phiReal, 1);

            Y = cat(1, yReal, yImag);
            Y = dlarray(Y, 'CBT');
        end
    end
end
