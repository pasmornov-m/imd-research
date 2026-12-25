function [Z_train, Z_test, state] = ...
    preprocess_regressor(X_train, X_test, cfg)
%PREPROCESS_REGRESSOR Normalize regressor columns and optionally whiten.
% All statistics/transforms are estimated using X_train only and then
% applied unchanged to X_test to prevent test-set leakage.

    arguments
        X_train (:,:) {mustBeNumeric}
        X_test  (:,:) {mustBeNumeric}
        cfg     (1,1) struct
    end

    assert(size(X_train, 2) == size(X_test, 2), ...
        'Train and test regressors must have equal column counts.');

    state.column_norms = vecnorm(X_train, 2, 1);
    state.column_norms(state.column_norms == 0) = 1;

    X_train_normalized = X_train ./ state.column_norms;
    X_test_normalized = X_test ./ state.column_norms;

    state.use_whitening = cfg.use_whitening;
    state.whitening_transform = [];

    if cfg.use_whitening
        state.whitening_transform = make_whitening_transform( ...
            X_train_normalized, cfg.lambda_rel);
        Z_train = X_train_normalized * state.whitening_transform;
        Z_test = X_test_normalized * state.whitening_transform;
    else
        Z_train = X_train_normalized;
        Z_test = X_test_normalized;
    end

    % Retain normalized test matrix for prediction in the original script.
    state.X_test_normalized = X_test_normalized;
end

function T = make_whitening_transform(X, lambda_rel)
%MAKE_WHITENING_TRANSFORM Regularized symmetric whitening transform.

    if nargin < 2 || isempty(lambda_rel)
        lambda_rel = 1e-3;
    end

    [N, ~] = size(X);
    R = (X' * X) / N;
    R = (R + R') / 2;

    [V, D] = eig(R);
    eigenvalues = real(diag(D));
    [eigenvalues, idx] = sort(eigenvalues, 'descend');
    V = V(:, idx);
    eigenvalues = max(eigenvalues, 0);

    lambda = lambda_rel * max(eigenvalues);
    T = V * diag(1 ./ sqrt(eigenvalues + lambda)) * V';
end
