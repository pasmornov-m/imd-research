function [P_normalized, P_original] = ...
    restore_model_coefficients(theta, state, y_scale)
%RESTORE_MODEL_COEFFICIENTS Map fitted coefficients to the original basis.
% P_normalized is compatible with X_test_normalized.
% P_original is compatible with the unnormalized regressor matrix and
% the unnormalized target.

    theta = theta(:);

    if state.use_whitening
        P_normalized = state.whitening_transform * theta;
    else
        P_normalized = theta;
    end

    P_original = (P_normalized ./ state.column_norms(:)) .* y_scale;
end
