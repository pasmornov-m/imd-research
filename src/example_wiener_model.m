clear all
clearvars
close all
%%
rng(42);

t = tic;

% filename = "lna_lte_data_20_40";  % Dataset filename
% filename = "lna_lte_data_5_20";  % Dataset filename
% filename = "lna_lte_data_10_80_2level_m8";  % Dataset filename
% filename = "lna_lte_data_12_77_2level_m8";
% filename = "lna_lte_data_17_72_2level_m8";
% filename = "lna_huawei_data_40_110_5bw";
% filename = "Info_RX_1";
% filename = "Info_RX_2";
% filename = "Info_RX_3";
% filename = "Info_RX_4";
% filename = "Info_RX_5";
filename = "Info_RX_6";


data = utils.load_data_from_file(filename);

f_1 = data.f_1;
f_2 = data.f_2;
fs = data.fs;

f_1_offset = data.f_1_offset;
f_2_offset = data.f_2_offset;

f_pass = data.f_pass;
f_stop = data.f_stop;

stopband_attenuation = data.stopband_attenuation;
use_shift_and_filter = data.use_shift_and_filter;

pa_output = data.pa_output;
waveform_1 = data.waveform_1;
waveform_2 = data.waveform_2;

if isfield(data, "options")
    options = data.options;
end

if isfield(data, "RX")
    RX = data.RX;
end

noise = nan;
if isfield(data, "noise")
    noise = data.noise;
end

%%

max_params = 1000;

% -------------------------------------------------------------
% Model initialization
% -------------------------------------------------------------
cfg.M1 = 30;
cfg.M2 = 30;
cfg.K = 20;

cfg.initFilterNorm = 0.05;
cfg.initThetaStd = 1e-2;

model = init_2d_wiener(cfg);

fprintf("Trainable parameters: %d\n", model.num_params);

% -------------------------------------------------------------
% Training configuration
% -------------------------------------------------------------

trainCfg.epochs = 50;
trainCfg.batchSize = 64;

% Number of joint H={h1,h2} micro-iterations per mini-batch
trainCfg.iterationsH = 2;
% Number of Theta micro-iterations per mini-batch
trainCfg.iterationsTheta = 2;

% Warm-up
trainCfg.warmupEpochs = 100;
trainCfg.warmupMicroIterationsH = 10;

% Learning rates
trainCfg.muH = 1e-4;
trainCfg.muTheta = 1e-3;

% Adam
trainCfg.beta1 = 0.9;
trainCfg.beta2 = 0.999;
trainCfg.epsilon = 1e-8;

trainCfg.shuffle = true;
trainCfg.normalizeRMS = true;
trainCfg.verbose = true;

%%

% N = length(waveform_1);
% train_ratio = 0.8;
% N_train = floor(N * train_ratio);
% idx_train = 1:N_train;
% idx_test  = N_train+1:N;

N = 1e4;                         % Dataset size

idx_train = 1:N;                  % Train idx
% idx_test  = N + 1:2*N;          % Test idx
idx_test  = idx_train;            % Test idx

df = 2 * f_1_offset - f_2_offset;


if use_shift_and_filter
    % shifting
    waveform_imd3 = pa_output.' .* exp(-1j * 2 * pi * (1:length(pa_output)) * df / fs);

    % FIR filter generation
    lpf = dsp.LowpassFilter(FilterType = 'FIR', ...
        PassbandFrequency = f_pass, ...
        StopbandFrequency = f_stop, ...
        SampleRate = fs, ...
        PassbandRipple = 0.1, ...
        StopbandAttenuation = stopband_attenuation);
    dt  = round(outputDelay(lpf) * fs);

    % filtering
    waveform_imd3_f_unaligned = lpf(waveform_imd3.');
    waveform_imd3_f = waveform_imd3_f_unaligned(dt + 1:end);

else
    waveform_imd3 = pa_output;
    waveform_imd3_f = pa_output;
    waveform_imd3_f_unaligned = pa_output;
end

if ~isnan(noise)
    [INR_IMD_dB, y_imd_power, noise_power] = utils.measure_inr(waveform_imd3_f_unaligned, noise);
    fprintf("\nIMD3 band INR: %.3f dB\n", INR_IMD_dB);
end

%%

[x1_train, x1_test, x2_train, x2_test, y_train, y_test] = ...
    split_train_test(waveform_1, waveform_2, waveform_imd3_f, idx_train, idx_test);

% -------------------------------------------------------------
% Training
% -------------------------------------------------------------

[model, history] = train_2d_wiener(model, x1_train, x2_train, y_train, trainCfg);

% -------------------------------------------------------------
% Prediction
% -------------------------------------------------------------

y_pred = predict_2d_wiener(model, x1_test, x2_test);

residual_signal = y_test - y_pred;

% -------------------------------------------------------------
% NMSE
% -------------------------------------------------------------

nmse  = utils.compute_NMSE(y_pred, y_test);
acepr = utils.compute_ACEPR(y_pred, y_test, f_pass * 2e-6, 0, f_pass * 2e-6, fs * 1e-6);

disp("NMSE:  " + num2str(nmse,  '%.2f') + " db");
disp("ACEPR: " + num2str(acepr, '%.2f') + " db");
if ~isnan(noise)
    [residual_inr_db, residualPower_db, noisePower_db] = utils.measure_inr(residual_signal, noise);
    fprintf("Noise power: %.3f db\n", noisePower_db);
    fprintf("Residual power: %.3f db\n", residualPower_db);
    fprintf("Residual power - Noise power: %.3f db\n", residualPower_db - noisePower_db);
end

%%
% PSD plotting
[psd_in, f]  = utils.compute_PSD(waveform_imd3, fs);
[psd_target, ~]  = utils.compute_PSD(y_test, fs);
[psd_predicted, ~] = utils.compute_PSD(y_pred, fs);
[psd_waveform_1, ~]  = utils.compute_PSD(waveform_1, fs);
[psd_waveform_2, ~]  = utils.compute_PSD(waveform_2, fs);

figure
hold on
plot(f/1e6, pow2db(psd_in/max(abs(psd_in))), ...
    Color = "magenta", LineStyle = "-", ...
    DisplayName = "Measured IMD3");
plot(f/1e6, pow2db(psd_predicted/max(abs(psd_predicted))), ...
    Color = "blue", LineStyle = "-", ...
    DisplayName = "Wiener Model (predicted IMD3)");
plot(f/1e6, pow2db(psd_target/max(abs(psd_target))), ...
    Color = "red", LineStyle = "-", ...
    DisplayName = "Target signal");
plot(f/1e6, pow2db(psd_waveform_1/max(abs(psd_waveform_1))), ...
    Color = "#19cf80", LineStyle = "-", ...
    DisplayName = "input signal 1");
plot(f/1e6, pow2db(psd_waveform_2/max(abs(psd_waveform_2))), ...
    Color = "#d1ba24", LineStyle = "-", ...
    DisplayName = "input signal 2");

xlim([-fs/1e6/2  fs/1e6/2]);
xlabel("f, MHz");
ylim([-60 0]);
ylabel("PSD, dbW");

grid on
grid minor
title("PSD", filename, 'Interpreter', 'none');

legend("Location", "southwest");
fontsize(14, "points");

if exist('history', 'var')
    figure
    hold on
    plot(history.loss, ...
        Color = "blue", LineStyle = "-", ...
        DisplayName = "wiener Model");
    xlabel("num epochs");
    ylabel("loss");
    grid on
    title(filename, 'Interpreter', 'none');
    legend();
end

%%
elapsed_time = toc(t);
fprintf("Execution time: %.4f seconds\n", elapsed_time);

%%

function model = init_2d_wiener(cfg)
% INIT_2D_WIENER
%
% Initialize a 2D Wiener model.
%
% Model parameters:
%   h1    - FIR coefficients of the first band
%   h2    - FIR coefficients of the second band
%   theta - coefficients of static nonlinear block
%
% Architecture:
%   M1, M2 - FIR filter lengths
%   K      - nonlinear order parameter

    if nargin < 1 || isempty(cfg)
        cfg = struct();
    end

    cfg = set_default(cfg, 'M1', 5);
    cfg = set_default(cfg, 'M2', 5);
    cfg = set_default(cfg, 'K', 3);

    % Random initialization
    cfg = set_default(cfg, 'initFilterNorm', 0.5);
    cfg = set_default(cfg, 'initThetaStd', 1e-2);

    cfg = set_default(cfg, 'seed', []);

    assert(cfg.M1 >= 1 && cfg.M2 >= 1 && cfg.K >= 1);

    % -------------------------------------------------------------
    % FIR filter initialization
    % -------------------------------------------------------------

    h1 = cfg.initFilterNorm / sqrt(2 * cfg.M1) * ...
        (randn(cfg.M1, 1) + 1i * randn(cfg.M1, 1));

    h2 = cfg.initFilterNorm / sqrt(2 * cfg.M2) * ...
        (randn(cfg.M2, 1) + 1i * randn(cfg.M2, 1));

    % -------------------------------------------------------------
    % Nonlinear coefficients initialization
    % -------------------------------------------------------------

    K = cfg.K;

    theta = complex(zeros(K, K));

    for k = 0:K-1

        for r = 0:k

            theta(k+1, r+1) = cfg.initThetaStd / sqrt(2) * (randn() + 1i * randn());

        end
    end

    % -------------------------------------------------------------
    % Model structure
    % -------------------------------------------------------------

    model.type = '2D Wiener';

    % Architecture
    model.M1 = cfg.M1;
    model.M2 = cfg.M2;
    model.K = cfg.K;

    % Trainable parameters
    model.h1 = h1;
    model.h2 = h2;
    model.theta = theta;

    model.num_params = numel(h1) + numel(h2) + K * (K + 1) / 2;

    % Input/output normalization
    model.scaleX1 = 1;
    model.scaleX2 = 1;
    model.scaleY = 1;

    % Initialization parameters
    model.initFilterNorm = cfg.initFilterNorm;
    model.initThetaStd = cfg.initThetaStd;

    model.config = cfg;

end


function cfg = set_default(cfg, name, value)

    if ~isfield(cfg, name) || isempty(cfg.(name))
        cfg.(name) = value;
    end

end

%%

function [yhat, cache] = forward_2d_wiener( ...
    model, x1, x2, idx, needDerivatives)
% FORWARD_2D_WIENER
%
% Forward pass of the 2D Wiener model.
%
% Inputs:
%   model           - 2D Wiener model structure
%   x1, x2          - input signals
%   idx             - indices of samples to process
%   needDerivatives - calculate derivatives for training
%
% Outputs:
%   yhat  - model output (normalized target scale)
%   cache - intermediate values required for gradient calculation

    x1 = x1(:);
    x2 = x2(:);

    if nargin < 4 || isempty(idx)
        idx = (1:numel(x1)).';
    end

    if nargin < 5
        needDerivatives = false;
    end

    idx = idx(:);

    assert(numel(x1) == numel(x2), ...
        'Input signals must have equal lengths.');

    assert(all(idx >= 1 & idx <= numel(x1)), ...
        'Invalid sample indices.');

    % -------------------------------------------------------------
    % Input normalization
    % -------------------------------------------------------------

    x1 = x1 / model.scaleX1;
    x2 = x2 / model.scaleX2;

    % -------------------------------------------------------------
    % FIR filtering
    % -------------------------------------------------------------

    X1 = make_delay_matrix(x1, idx, model.M1);
    X2 = make_delay_matrix(x2, idx, model.M2);

    u1 = X1 * model.h1;
    u2 = X2 * model.h2;

    % -------------------------------------------------------------
    % Static nonlinear block
    % -------------------------------------------------------------

    K = model.K;

    B = numel(idx);
    P = K * (K + 1) / 2;

    a1 = abs(u1).^2;
    a2 = abs(u2).^2;

    yhat = complex(zeros(B, 1));
    Phi = complex(zeros(B, P));

    if needDerivatives

        dy_du1c = complex(zeros(B, 1));
        dyc_du1c = complex(zeros(B, 1));

        dy_du2c = complex(zeros(B, 1));
        dyc_du2c = complex(zeros(B, 1));

    end

    j = 0;

    for k = 0:K-1

        for r = 0:k

            p = k - r;

            th = model.theta(k+1, r+1);

            % -----------------------------------------------------
            % Nonlinear basis function
            % -----------------------------------------------------

            phi = u1.^2 .* conj(u2) .* ...
                a1.^p .* a2.^r;

            j = j + 1;

            Phi(:, j) = phi;

            yhat = yhat + th .* phi;

            if ~needDerivatives
                continue;
            end

            % -----------------------------------------------------
            % dy / du1*
            % -----------------------------------------------------

            if p > 0

                dy_du1c = dy_du1c + ...
                    th .* p .* ...
                    u1.^3 .* conj(u2) .* ...
                    a1.^(p-1) .* a2.^r;

            end

            % -----------------------------------------------------
            % dy* / du1*
            % -----------------------------------------------------

            dyc_du1c = dyc_du1c + ...
                conj(th) .* (p+2) .* ...
                conj(u1) .* u2 .* ...
                a1.^p .* a2.^r;

            % -----------------------------------------------------
            % dy / du2*
            % -----------------------------------------------------

            dy_du2c = dy_du2c + ...
                th .* (r+1) .* ...
                u1.^2 .* ...
                a1.^p .* a2.^r;

            % -----------------------------------------------------
            % dy* / du2*
            % -----------------------------------------------------

            if r > 0

                dyc_du2c = dyc_du2c + ...
                    conj(th) .* r .* ...
                    conj(u1).^2 .* u2.^2 .* ...
                    a1.^p .* a2.^(r-1);

            end

        end
    end

    % -------------------------------------------------------------
    % Intermediate values for training
    % -------------------------------------------------------------

    if needDerivatives

        cache.X1 = X1;
        cache.X2 = X2;

        cache.u1 = u1;
        cache.u2 = u2;

        cache.Phi = Phi;

        cache.dy_du1c = dy_du1c;
        cache.dyc_du1c = dyc_du1c;

        cache.dy_du2c = dy_du2c;
        cache.dyc_du2c = dyc_du2c;

    end

end


% =================================================================
% Delayed input matrix
% =================================================================

function X = make_delay_matrix(x, idx, M)

    B = numel(idx);

    X = zeros(B, M, 'like', x);

    for m = 0:M-1

        delayedIdx = idx - m;

        valid = delayedIdx >= 1 & delayedIdx <= numel(x);

        X(valid, m+1) = x(delayedIdx(valid));

    end

end

%%

function [model, history] = train_2d_wiener( ...
    model, x1, x2, d, cfg)
% TRAIN_2D_WIENER
%
% Alternating mini-batch Adam with two parameter groups:
%
% Group 1: H = {h1, h2}
%   Jointly update h1 and h2 using gradients computed
%   from the same model state.
%
% Group 2: Theta
%   Update nonlinear polynomial coefficients with fixed H.
%
% Warm-up:
%   Fix theta(1,1) = 1 and all other coefficients to zero.
%   Train H = {h1,h2} jointly.

    if nargin < 5 || isempty(cfg)
        cfg = struct();
    end

    % -------------------------------------------------------------
    % Configuration
    % -------------------------------------------------------------

    cfg = set_default(cfg, 'epochs', 100);
    cfg = set_default(cfg, 'batchSize', 256);

    cfg = set_default(cfg, 'iterationsH', 1);
    cfg = set_default(cfg, 'iterationsTheta', 1);

    cfg = set_default(cfg, 'warmupEpochs', 0);
    cfg = set_default(cfg, 'warmupMicroIterationsH', 1);

    cfg = set_default(cfg, 'muH', 1e-3);
    cfg = set_default(cfg, 'muTheta', 1e-3);

    cfg = set_default(cfg, 'beta1', 0.9);
    cfg = set_default(cfg, 'beta2', 0.999);
    cfg = set_default(cfg, 'epsilon', 1e-8);

    cfg = set_default(cfg, 'shuffle', true);
    cfg = set_default(cfg, 'normalizeRMS', true);
    cfg = set_default(cfg, 'verbose', true);

    assert(cfg.epochs >= 1 && cfg.batchSize >= 1);

    assert(cfg.iterationsH >= 1);
    assert(cfg.iterationsTheta >= 1);

    assert(cfg.warmupEpochs >= 0);
    assert(cfg.warmupMicroIterationsH >= 1);

    assert(cfg.muH > 0 && cfg.muTheta > 0);

    assert(cfg.beta1 >= 0 && cfg.beta1 < 1);
    assert(cfg.beta2 >= 0 && cfg.beta2 < 1);
    assert(cfg.epsilon > 0);

    % -------------------------------------------------------------
    % Input preparation
    % -------------------------------------------------------------

    x1 = double(x1(:));
    x2 = double(x2(:));
    d = double(d(:));

    assert(numel(x1) == numel(x2) && numel(x1) == numel(d), ...
        'Input signals must have equal lengths.');

    assert(all(isfinite(x1)) && ...
           all(isfinite(x2)) && ...
           all(isfinite(d)), ...
        'Signals must contain finite values.');

    N = numel(d);

    assert(N > 0, 'Training signals cannot be empty.');

    % -------------------------------------------------------------
    % Normalization
    % -------------------------------------------------------------

    if cfg.normalizeRMS

        model.scaleX1 = sqrt(mean(abs(x1).^2));
        model.scaleX2 = sqrt(mean(abs(x2).^2));
        model.scaleY = sqrt(mean(abs(d).^2));

        assert(model.scaleX1 > eps && ...
               model.scaleX2 > eps && ...
               model.scaleY > eps, ...
            'Cannot normalize a zero-power signal.');

    else

        model.scaleX1 = 1;
        model.scaleX2 = 1;
        model.scaleY = 1;

    end

    dNorm = d / model.scaleY;

    % -------------------------------------------------------------
    % Adam initialization
    % -------------------------------------------------------------

    K = model.K;

    % First moments
    mH1 = complex(zeros(size(model.h1)));
    mH2 = complex(zeros(size(model.h2)));
    mTheta = complex(zeros(size(model.theta)));

    % Second moments
    vH1 = zeros(size(model.h1));
    vH2 = zeros(size(model.h2));
    vTheta = zeros(size(model.theta));

    % Separate counters for parameter groups
    tH = 0;
    tTheta = 0;

    % -------------------------------------------------------------
    % WARM-UP
    % -------------------------------------------------------------

    history.warmupLoss = zeros(cfg.warmupEpochs, 1);

    if cfg.warmupEpochs > 0

        % Fixed nonlinear block:
        % yhat = u1^2 * conj(u2)

        model.theta(:) = 0;
        model.theta(1,1) = 1;

        fprintf('\nWarm-up: %d epochs\n', cfg.warmupEpochs);

        for epoch = 1:cfg.warmupEpochs

            if cfg.shuffle
                order = randperm(N);
            else
                order = 1:N;
            end

            epochLoss = 0;

            for batchStart = 1:cfg.batchSize:N

                batchEnd = min( ...
                    batchStart + cfg.batchSize - 1, N);

                idx = order(batchStart:batchEnd);

                B = numel(idx);
                target = dNorm(idx);

                % -------------------------------------------------
                % Joint optimization of H = {h1,h2}
                % -------------------------------------------------

                for iterH = 1:cfg.warmupMicroIterationsH

                    [yhat, cache] = forward_2d_wiener( ...
                        model, x1, x2, idx, true);

                    e = target - yhat;

                    % Compute both gradients using the same
                    % forward pass and the same model parameters.

                    q1 = -0.5 * ( ...
                        conj(e) .* cache.dy_du1c + ...
                        e .* cache.dyc_du1c);

                    q2 = -0.5 * ( ...
                        conj(e) .* cache.dy_du2c + ...
                        e .* cache.dyc_du2c);

                    gradH1 = cache.X1' * q1 / B;
                    gradH2 = cache.X2' * q2 / B;

                    % Adam update for the joint H group

                    tH = tH + 1;

                    mH1 = cfg.beta1 * mH1 + ...
                        (1 - cfg.beta1) * gradH1;

                    mH2 = cfg.beta1 * mH2 + ...
                        (1 - cfg.beta1) * gradH2;

                    vH1 = cfg.beta2 * vH1 + ...
                        (1 - cfg.beta2) * abs(gradH1).^2;

                    vH2 = cfg.beta2 * vH2 + ...
                        (1 - cfg.beta2) * abs(gradH2).^2;

                    % Bias correction

                    mH1Hat = mH1 / (1 - cfg.beta1^tH);
                    mH2Hat = mH2 / (1 - cfg.beta1^tH);

                    vH1Hat = vH1 / (1 - cfg.beta2^tH);
                    vH2Hat = vH2 / (1 - cfg.beta2^tH);

                    % Update both filters

                    model.h1 = model.h1 - cfg.muH * ...
                        mH1Hat ./ (sqrt(vH1Hat) + cfg.epsilon);

                    model.h2 = model.h2 - cfg.muH * ...
                        mH2Hat ./ (sqrt(vH2Hat) + cfg.epsilon);

                end

                % -------------------------------------------------
                % Loss after H updates
                % -------------------------------------------------

                yPost = forward_2d_wiener( ...
                    model, x1, x2, idx, false);

                ePost = target - yPost;

                epochLoss = epochLoss + ...
                    0.5 * sum(abs(ePost).^2);

            end

            history.warmupLoss(epoch) = epochLoss / N;

            fprintf('Warm-up %3d/%3d | Loss = %.6e\n', ...
                epoch, cfg.warmupEpochs, ...
                history.warmupLoss(epoch));

        end

        fprintf('Warm-up completed.\n\n');

    end

    % -------------------------------------------------------------
    % MAIN TRAINING
    % -------------------------------------------------------------

    history.loss = zeros(cfg.epochs, 1);

    for epoch = 1:cfg.epochs

        if cfg.shuffle
            order = randperm(N);
        else
            order = 1:N;
        end

        epochLoss = 0;

        for batchStart = 1:cfg.batchSize:N

            batchEnd = min( ...
                batchStart + cfg.batchSize - 1, N);

            idx = order(batchStart:batchEnd);

            B = numel(idx);
            target = dNorm(idx);

            % =====================================================
            % STEP 1: JOINT OPTIMIZATION OF H = {h1,h2}
            % =====================================================

            for iterH = 1:cfg.iterationsH

                [yhat, cache] = forward_2d_wiener( ...
                    model, x1, x2, idx, true);

                e = target - yhat;

                % Compute both gradients before updating
                % either of the filters.

                q1 = -0.5 * ( ...
                    conj(e) .* cache.dy_du1c + ...
                    e .* cache.dyc_du1c);

                q2 = -0.5 * ( ...
                    conj(e) .* cache.dy_du2c + ...
                    e .* cache.dyc_du2c);

                gradH1 = cache.X1' * q1 / B;
                gradH2 = cache.X2' * q2 / B;

                % Adam update for H

                tH = tH + 1;

                mH1 = cfg.beta1 * mH1 + ...
                    (1 - cfg.beta1) * gradH1;

                mH2 = cfg.beta1 * mH2 + ...
                    (1 - cfg.beta1) * gradH2;

                vH1 = cfg.beta2 * vH1 + ...
                    (1 - cfg.beta2) * abs(gradH1).^2;

                vH2 = cfg.beta2 * vH2 + ...
                    (1 - cfg.beta2) * abs(gradH2).^2;

                % Bias correction

                mH1Hat = mH1 / (1 - cfg.beta1^tH);
                mH2Hat = mH2 / (1 - cfg.beta1^tH);

                vH1Hat = vH1 / (1 - cfg.beta2^tH);
                vH2Hat = vH2 / (1 - cfg.beta2^tH);

                % Update both filters simultaneously

                model.h1 = model.h1 - cfg.muH * ...
                    mH1Hat ./ (sqrt(vH1Hat) + cfg.epsilon);

                model.h2 = model.h2 - cfg.muH * ...
                    mH2Hat ./ (sqrt(vH2Hat) + cfg.epsilon);

            end

            % =====================================================
            % STEP 2: OPTIMIZATION OF THETA
            % =====================================================

            for iterTheta = 1:cfg.iterationsTheta

                % Recalculate output using updated H
                % and current theta.

                [yhat, cache] = forward_2d_wiener( ...
                    model, x1, x2, idx, true);

                e = target - yhat;

                gradTheta = complex(zeros(K, K));

                j = 0;

                for k = 0:K-1

                    for r = 0:k

                        j = j + 1;

                        gradTheta(k+1, r+1) = ...
                            -0.5 * sum( ...
                            e .* conj(cache.Phi(:,j))) / B;

                    end

                end

                % Adam update for Theta

                tTheta = tTheta + 1;

                mTheta = cfg.beta1 * mTheta + ...
                    (1 - cfg.beta1) * gradTheta;

                vTheta = cfg.beta2 * vTheta + ...
                    (1 - cfg.beta2) * abs(gradTheta).^2;

                % Bias correction

                mThetaHat = mTheta / ...
                    (1 - cfg.beta1^tTheta);

                vThetaHat = vTheta / ...
                    (1 - cfg.beta2^tTheta);

                % Update Theta

                model.theta = model.theta - cfg.muTheta * ...
                    mThetaHat ./ ...
                    (sqrt(vThetaHat) + cfg.epsilon);

                % Keep only triangular coefficients

                model.theta(triu(true(K), 1)) = 0;

            end

            % =====================================================
            % LOSS AFTER BOTH PARAMETER GROUPS
            % =====================================================

            yPost = forward_2d_wiener( ...
                model, x1, x2, idx, false);

            ePost = target - yPost;

            epochLoss = epochLoss + ...
                0.5 * sum(abs(ePost).^2);

        end

        history.loss(epoch) = epochLoss / N;

        if cfg.verbose

            fprintf('Epoch %3d/%3d | Loss = %.6e\n', ...
                epoch, cfg.epochs, history.loss(epoch));

        end

    end

    model.trainConfig = cfg;

end

%%

function yhat = predict_2d_wiener(model, x1, x2)
% PREDICT_2D_WIENER
%
% Apply a trained 2D Wiener model.

    x1 = x1(:);
    x2 = x2(:);

    assert(numel(x1) == numel(x2), ...
        'Input signals must have equal lengths.');

    % Forward pass
    yNorm = forward_2d_wiener( ...
        model, x1, x2, [], false);

    % Restore original target scale
    yhat = yNorm * model.scaleY;

end

%%


function [x1_train, x1_test, x2_train, x2_test, y_train, y_test] = ...
    split_train_test(x1, x2, y, idx_train, idx_test)
%SPLIT_TRAIN_TEST Разбиение сигналов на обучающую и тестовую выборки.
%
% Inputs:
%   x1, x2    - входные сигналы
%   y         - выходной сигнал
%   idx_train - индексы обучающей выборки
%   idx_test  - индексы тестовой выборки
%
% Outputs:
%   x1_train, x1_test
%   x2_train, x2_test
%   y_train, y_test

    % Приведение сигналов к столбцам
    x1 = x1(:);
    x2 = x2(:);
    y  = y(:);

    % Проверка согласованности длин
    N = length(x1);

    % assert(length(x2) == N && length(y) == N, ...
    %     'Input signals must have the same length.');

    % Проверка индексов
    assert(isnumeric(idx_train) && isnumeric(idx_test), ...
        'Indices must be numeric.');

    assert(all(idx_train >= 1 & idx_train <= N & idx_train == floor(idx_train)), ...
        'Invalid training indices.');

    assert(all(idx_test >= 1 & idx_test <= N & idx_test == floor(idx_test)), ...
        'Invalid testing indices.');

    % assert(isempty(intersect(idx_train, idx_test)), ...
    %     'Training and testing indices must not overlap.');

    % Разбиение сигналов
    x1_train = x1(idx_train);
    x1_test  = x1(idx_test);

    x2_train = x2(idx_train);
    x2_test  = x2(idx_test);

    y_train = y(idx_train);
    y_test  = y(idx_test);

end
