function [x1_train, x1_test, x2_train, x2_test, ...
    y_train, y_test, y_train_normalized, state] = ...
    preprocess_signals(waveform_1, waveform_2, target, idx_train, idx_test)
%PREPROCESS_SIGNALS Normalize two input waveforms and the target.
% Scale factors are estimated from the full input waveforms (x1/x2) and
% from the training target only, matching the original script behavior.

    waveform_1 = waveform_1(:);
    waveform_2 = waveform_2(:);
    target = target(:);

    assert(numel(waveform_1) == numel(waveform_2), ...
        'Input waveforms must have equal lengths.');
    assert(numel(target) >= max([idx_train(:); idx_test(:)]), ...
        'Target is shorter than the requested train/test indices.');

    state.x1_scale = max(abs(waveform_1));
    state.x2_scale = max(abs(waveform_2));

    assert(isfinite(state.x1_scale) && state.x1_scale > 0, ...
        'waveform_1 has zero or invalid scale.');
    assert(isfinite(state.x2_scale) && state.x2_scale > 0, ...
        'waveform_2 has zero or invalid scale.');

    x1 = waveform_1 ./ state.x1_scale;
    x2 = waveform_2 ./ state.x2_scale;

    x1_train = x1(idx_train);
    x1_test = x1(idx_test);
    x2_train = x2(idx_train);
    x2_test = x2(idx_test);

    y_train = target(idx_train);
    y_test = target(idx_test);

    state.y_scale = max(abs(y_train));
    assert(isfinite(state.y_scale) && state.y_scale > 0, ...
        'Training target has zero or invalid scale.');

    y_train_normalized = y_train ./ state.y_scale;
end
