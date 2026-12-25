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

% parameters estimation algorithm

algorithm_name = "ls";
% algorithm_name = "lms";
% algorithm_name = "blocklms";
% algorithm_name = "adam";
% algorithm_name = "gradient_descent";
% algorithm_name = "ridge_regression";


use_whitening = true;

% ls
reg_factor = 0.00;

% block lms param
block_size = 32;

% block lms and lms
num_epochs = 100;
shuffle = true;

% adam params
batch_size = 256;
lr = 1e-3;
num_epochs_adam = 400;

% gradient descent
opts.mu = 0;  % automatic initial step
opts.max_iter = 5000;
opts.tol = 1e-10;

% ridge regression
lambda = 1e-5;


base_path = "../data/";

switch filename
    case "lna_lte_data_20_40"
        f_1        = 5e6;                 % Bandwidth of the 1st signal, [Hz]
        f_2        = 5e6;                 % Bandwidth of the 2nd signal, [Hz]
        fs         = 245.76e6;            % Sample rate, [Hz]
        f_1_offset = 20e6;                % Carrier frequency of the 1st signal, [Hz]
        f_2_offset = 40e6;                % Carrier frequency of the 2nd signal, [Hz]
        f_pass     = 7.5e6;               % FIR filter pass frequency, [Hz]
        f_stop     = 9e6;                 % FIR filter stop frequency, [Hz]
        stopband_attenuation = 80;
        use_shift_and_filter = true;
        values = {"options", "pa_output", "waveform_1", "waveform_2"};
        load(base_path + filename + ".mat", values{:});
    case "lna_lte_data_5_20"
        f_1        = 5e6;                 % Bandwidth of the 1st signal, [Hz]
        f_2        = 5e6;                 % Bandwidth of the 2nd signal, [Hz]
        fs         = 245.76e6;            % Sample rate, [Hz]
        f_1_offset = 5e6;                % Carrier frequency of the 1st signal, [Hz]
        f_2_offset = 20e6;                % Carrier frequency of the 2nd signal, [Hz]
        f_pass     = 7.5e6;               % FIR filter pass frequency, [Hz]
        f_stop     = 9e6;                 % FIR filter stop frequency, [Hz]
        stopband_attenuation = 80;
        use_shift_and_filter = true;
        values = {"options", "pa_output", "waveform_1", "waveform_2"};
        load(base_path + filename + ".mat", values{:});
    case "lna_lte_data_10_80_2level_m8"
        f_1        = 5e6;                 % Bandwidth of the 1st signal, [Hz]
        f_2        = 5e6;                 % Bandwidth of the 2nd signal, [Hz]
        fs         = 184.32e6;
        f_1_offset = 10e6;                % Carrier frequency of the 1st signal, [Hz]
        f_2_offset = 80e6;                % Carrier frequency of the 2nd signal, [Hz]
        f_pass     = 7.5e6;               % FIR filter pass frequency, [Hz]
        f_stop     = 9e6;                 % FIR filter stop frequency, [Hz]
        stopband_attenuation = 80;
        use_shift_and_filter = true;
        values = {"options", "pa_output", "waveform_1", "waveform_2"};
        load(base_path + filename + ".mat", values{:});
        pa_output = resample(pa_output, 1, 2);
    case "lna_lte_data_12_77_2level_m8"
        f_1        = 10e6;                 % Bandwidth of the 1st signal, [Hz]
        f_2        = 10e6;                 % Bandwidth of the 2nd signal, [Hz]
        fs         = 184.32e6;
        f_1_offset = 12.5e6;                % Carrier frequency of the 1st signal, [Hz]
        f_2_offset = 77.5e6;                % Carrier frequency of the 2nd signal, [Hz]
        f_pass     = 15e6;                  % FIR filter pass frequency, [Hz]
        f_stop     = 18e6;                 % FIR filter stop frequency, [Hz]
        stopband_attenuation = 80;
        use_shift_and_filter = true;
        values = {"options", "pa_output", "waveform_1", "waveform_2"};
        load(base_path + filename + ".mat", values{:});
        pa_output = resample(pa_output, 1, 2);
    case "lna_lte_data_17_72_2level_m8"
        f_1        = 20e6;                 % Bandwidth of the 1st signal, [Hz]
        f_2        = 20e6;                 % Bandwidth of the 2nd signal, [Hz]
        fs         = 184.32e6;
        f_1_offset = 17.5e6;                % Carrier frequency of the 1st signal, [Hz]
        f_2_offset = 72.5e6;                % Carrier frequency of the 2nd signal, [Hz]
        f_pass     = 25e6;                  % FIR filter pass frequency, [Hz]
        f_stop     = 30e6;                 % FIR filter stop frequency, [Hz]
        stopband_attenuation = 80;
        use_shift_and_filter = true;
        values = {"options", "pa_output", "waveform_1", "waveform_2"};
        load(base_path + filename + ".mat", values{:});
        pa_output = resample(pa_output, 1, 2);
    case "lna_huawei_data_40_110_5bw"
        f_1        = 5e6;                 % Bandwidth of the 1st signal, [Hz]
        f_2        = 5e6;                 % Bandwidth of the 2nd signal, [Hz]
        fs         = 245.76e6;
        f_1_offset = 40e6;                % Carrier frequency of the 1st signal, [Hz]
        f_2_offset = 110e6;                % Carrier frequency of the 2nd signal, [Hz]
        f_pass     = 7.5e6;                  % FIR filter pass frequency, [Hz]
        f_stop     = 9e6;                 % FIR filter stop frequency, [Hz]
        stopband_attenuation = 1;
        use_shift_and_filter = true;
        values = {"pa_output", "waveform_1", "waveform_2"};
        load(base_path + filename + ".mat", values{:});
        %
        pa_output = pa_output(:);
        waveform_1 = waveform_1(:);
        waveform_2 = waveform_2(:);
        min_length = min([length(pa_output), length(waveform_1), length(waveform_2)]);
        waveform_1 = waveform_1(1:min_length);
        waveform_2 = waveform_2(1:min_length);
    case {"Info_RX_1", "Info_RX_2", "Info_RX_3", "Info_RX_4", "Info_RX_5", "Info_RX_6"}
        values = {"RX"};
        load(base_path + filename + ".mat", values{:});
        f_1        = RX.bw * 1e6;                 % Bandwidth of the 1st signal, [Hz]
        f_2        = RX.bw * 1e6;                 % Bandwidth of the 2nd signal, [Hz]
        fs         = 245.76e6;            % Sample rate, [Hz]
        switch RX.bw
            case 5
                f_1_offset = 40e6;                % Carrier frequency of the 1st signal, [Hz]
                f_2_offset = 110e6;                % Carrier frequency of the 2nd signal, [Hz]
                f_pass     = 7.5e6;               % FIR filter pass frequency, [Hz]
                f_stop     = 9e6;                 % FIR filter stop frequency, [Hz]
            case 10
                f_1_offset = 42.5e6;                % Carrier frequency of the 1st signal, [Hz]
                f_2_offset = 107.5e6;                % Carrier frequency of the 2nd signal, [Hz]
                f_pass     = 15e6;                  % FIR filter pass frequency, [Hz]
                f_stop     = 18e6;                 % FIR filter stop frequency, [Hz]
            case 20
                f_1_offset = 47.5e6;                % Carrier frequency of the 1st signal, [Hz]
                f_2_offset = 102.5e6;                % Carrier frequency of the 2nd signal, [Hz]
                f_pass     = 25e6;                  % FIR filter pass frequency, [Hz]
                f_stop     = 30e6;                 % FIR filter stop frequency, [Hz]
        end

        stopband_attenuation = 80;
        use_shift_and_filter = false;

        % pa_output = RX.noise(:);
        pa_output = RX.y(:);
        waveform_1 = RX.x1(:);
        waveform_2 = RX.x2(:);
    otherwise
        error("Unknown filename");
end

%%

max_params = 1000;

% hyperparameters base regressor
P = 2;                            % Select 2 * f_1 - f_2
M = 10;                           % Memory depth
K = 7;                            % Nonlinearity order

% volterra
P_volterra = 5;
M_volterra = 7;
K_volterra = 4;
L_volterra = M_volterra;
SW_volterra = 1;

% chebyshev
S  = 3;
L1 = 2;
L2 = 2;
Q1 = 4;
Q2 = 4;

% gmp
A = struct(...
    'a_max', 2, ...
    'b_max', 2);

B = struct( ...
    'a_max', 2, ...
    'b_max', 2, ...
    'c_max', 2, ...
    'd_max', 2, ...
    'M', 4);

C = struct( ...
    'a_max', 2, ...
    'b_max', 2, ...
    'c_max', 2, ...
    'd_max', 2, ...
    'M', 4);

N = 1e4;                         % Dataset size

idx_train = 1:N;                  % Train idx
idx_test  = N + 1:2*N;          % Test idx
% idx_test  = idx_train;            % Test idx

df = 2 * f_1_offset - f_2_offset;


if use_shift_and_filter
    % shifting
    waveform_imd3   = pa_output.' .* exp(-1j * 2 * pi * (1:length(pa_output)) * df / fs);

    % FIR filter generation
    lpf = dsp.LowpassFilter(FilterType = 'FIR', ...
        PassbandFrequency = f_pass, ...
        StopbandFrequency = f_stop, ...
        SampleRate = fs, ...
        PassbandRipple = 0.1, ...
        StopbandAttenuation = stopband_attenuation);
    dt  = round(outputDelay(lpf) * fs);

    % filtering
    waveform_imd3_f = lpf(waveform_imd3.');
    waveform_imd3_f = waveform_imd3_f(dt + 1:end);

else
    waveform_imd3 = pa_output;
    waveform_imd3_f = pa_output;
end



%%

[psd_in, f]  = utils.compute_PSD(pa_output, fs);
[psd_target, ~]  = utils.compute_PSD(waveform_imd3_f, fs);
[psd_waveform_1, ~]  = utils.compute_PSD(waveform_1, fs);
[psd_waveform_2, ~]  = utils.compute_PSD(waveform_2, fs);

figure
hold on
plot(f/1e6, pow2db(psd_in/max(abs(psd_in))), ...
    Color = "magenta", LineStyle = "-", ...
    DisplayName = "Measured IMD3");
plot(f/1e6, pow2db(psd_target/max(abs(psd_target))), ...
    Color = "red", LineStyle = "-", ...
    DisplayName = "Filtered signal");
plot(f/1e6, pow2db(psd_waveform_1/max(abs(psd_waveform_1))), ...
    Color = "green", LineStyle = "-", ...
    DisplayName = "psd_waveform_1 signal");
plot(f/1e6, pow2db(psd_waveform_2/max(abs(psd_waveform_2))), ...
    Color = "blue", LineStyle = "-", ...
    DisplayName = "psd_waveform_2 signal");

xlim([-fs/1e6/2  fs/1e6/2]);
xlabel("f, MHz");
ylim([-60 0]);
ylabel("PSD, dBW");

grid on
grid minor
title("PSD by Welch");

legend("Location", "southwest");
fontsize(14, "points");

%%

% Signal normalization and train/test split.
% All scale factors are estimated from the training data and stored
% in signal_preproc for consistent inverse scaling.
[x1_train, x1_test, x2_train, x2_test, y_train, y_test, y_train_n, signal_preproc] = ...
    utils.preprocess_signals(waveform_1, waveform_2, waveform_imd3_f, idx_train, idx_test);

y_scale = signal_preproc.y_scale;

train_padding_idx = nan;
test_padding_idx = nan;

[X_train_volterra, train_padding_idx] = models.build_volterra_regressor(x1_train, x2_train, P_volterra, M_volterra, K_volterra, L_volterra, SW_volterra);
[X_test_volterra, test_padding_idx] = models.build_volterra_regressor(x1_test, x2_test, P_volterra, M_volterra, K_volterra, L_volterra, SW_volterra);

if ~isnan(train_padding_idx)
    x1_train = x1_train(train_padding_idx);
    x2_train = x2_train(train_padding_idx);
    y_train  = y_train(train_padding_idx);
    y_train_n = y_train_n(train_padding_idx);
end

if ~isnan(test_padding_idx)
    x1_test = x1_test(test_padding_idx);
    x2_test = x2_test(test_padding_idx);
    y_test  = y_test(test_padding_idx);
end

X_train = models.build_regressor(x1_train, x2_train, P, M, K);
X_test = models.build_regressor(x1_test, x2_test, P, M, K);

X_train_cheb = models.build_dualband_cheb_mp(x1_train, x2_train, S, L1, L2, Q1, Q2);
X_test_cheb = models.build_dualband_cheb_mp(x1_test, x2_test, S, L1, L2, Q1, Q2);

X_train_gmp = models.build_regressor_gmp(x1_train, x2_train, A, B, C);
X_test_gmp = models.build_regressor_gmp(x1_test, x2_test, A, B, C);

disp("Base regressor")
check_num_params(X_train, max_params);
disp("Chebyshev regressor")
check_num_params(X_train_cheb, max_params);
disp("GMP regressor")
check_num_params(X_train_gmp, max_params);
disp("volterra regressor")
check_num_params(X_train_volterra, max_params);

% Column normalization and optional whitening.
% Each regressor gets its own preprocessing state because its columns
% and covariance matrix are different.
preproc_cfg.use_whitening = use_whitening;
preproc_cfg.lambda_rel = 1e-10;

[Z_train, Z_test, preproc_base] = ...
    utils.preprocess_regressor(X_train, X_test, preproc_cfg);

[Z_train_cheb, Z_test_cheb, preproc_cheb] = ...
    utils.preprocess_regressor(X_train_cheb, X_test_cheb, preproc_cfg);

[Z_train_gmp, Z_test_gmp, preproc_gmp] = ...
    utils.preprocess_regressor(X_train_gmp, X_test_gmp, preproc_cfg);

[Z_train_volterra, Z_test_volterra, preproc_volterra] = ...
    utils.preprocess_regressor(X_train_volterra, X_test_volterra, preproc_cfg);


%%
% learning

step = analyze_lms_input(Z_train);
step_cheb = analyze_lms_input(Z_train_cheb);
step_gmp = analyze_lms_input(Z_train_gmp);
step_volterra = analyze_lms_input(Z_train_volterra);


disp("---------------");
disp(algorithm_name);
switch algorithm_name
    case "ls"
        theta = lsqminnorm(Z_train, y_train_n, RegularizationFactor=reg_factor);
        theta_cheb = lsqminnorm(Z_train_cheb, y_train_n, RegularizationFactor=reg_factor);
        theta_gmp = lsqminnorm(Z_train_gmp, y_train_n, RegularizationFactor=reg_factor);
        theta_volterra = lsqminnorm(Z_train_volterra, y_train_n, RegularizationFactor=reg_factor);
    case "lms"
        [theta, history] = lms(Z_train, y_train_n, step, num_epochs, shuffle);
        [theta_cheb, history_cheb] = lms(Z_train_cheb, y_train_n, step_cheb, num_epochs, shuffle);
        [theta_gmp, history_gmp] = lms(Z_train_gmp, y_train_n, step_gmp, num_epochs, shuffle);
        [theta_volterra, history_volterra] = lms(Z_train_volterra, y_train_n, step_volterra, num_epochs, shuffle);
    case "blocklms"
        [theta, history] = block_lms(Z_train, y_train_n, block_size, step, num_epochs, shuffle);
        [theta_cheb, history_cheb] = block_lms(Z_train_cheb, y_train_n, block_size, step_cheb, num_epochs, shuffle);
        [theta_gmp, history_gmp] = block_lms(Z_train_gmp, y_train_n, block_size, step_gmp, num_epochs, shuffle);
        [theta_volterra, history_volterra] = block_lms(Z_train_volterra, y_train_n, block_size, step_volterra, num_epochs, shuffle);
    case "adam"
        scheduler.enabled = true;
        scheduler.patience = 10;
        scheduler.factor = 0.5;
        scheduler.min_lr = 1e-6;
        scheduler.threshold = 1e-4;
        log_interval = 50;
        [theta, history] = adam_matlab(Z_train, y_train_n, batch_size, lr, num_epochs_adam, scheduler, log_interval);
        [theta_cheb, history_cheb] = adam_matlab(Z_train_cheb, y_train_n, batch_size, lr, num_epochs_adam, scheduler, log_interval);
        [theta_gmp, history_gmp] = adam_matlab(Z_train_gmp, y_train_n, batch_size, lr, num_epochs_adam, scheduler, log_interval);
        [theta_volterra, history_volterra] = adam_matlab(Z_train_volterra, y_train_n, batch_size, lr, num_epochs_adam, scheduler, log_interval);
    case "gradient_descent"
        [theta, history] = gradient_descent_complex(Z_train, y_train_n, opts);
        [theta_cheb, history_cheb] = gradient_descent_complex(Z_train_cheb, y_train_n, opts);
        [theta_gmp, history_gmp] = gradient_descent_complex(Z_train_gmp, y_train_n, opts);
        [theta_volterra, history_volterra] = gradient_descent_complex(Z_train_volterra, y_train_n, opts);
    case "ridge_regression"
        [theta, history] = ridge_regression_complex(Z_train, y_train_n, lambda);
        [theta_cheb, history_cheb] = ridge_regression_complex(Z_train_cheb, y_train_n, lambda);
        [theta_gmp, history_gmp] = ridge_regression_complex(Z_train_gmp, y_train_n, lambda);
        [theta_volterra, history_volterra] = ridge_regression_complex(Z_train_volterra, y_train_n, lambda);
    otherwise
        error("Unknown algorithm");
end
disp("---------------");

assert(all([ ...
    all(isfinite(theta), 'all'), ...
    all(isfinite(theta_cheb), 'all'), ...
    all(isfinite(theta_gmp), 'all'), ...
    all(isfinite(theta_volterra), 'all')]), ...
    'NaN or Inf values detected');



% Map estimated coefficients back to the original, unnormalized
% regressor basis. The returned P_n is in column-normalized coordinates
% and is used with the corresponding normalized test matrix.
[P_n, P_lna] = utils.restore_model_coefficients(theta, preproc_base, y_scale);
[P_n_cheb, P_lna_cheb] = utils.restore_model_coefficients(theta_cheb, preproc_cheb, y_scale);
[P_n_gmp, P_lna_gmp] = utils.restore_model_coefficients(theta_gmp, preproc_gmp, y_scale);
[P_n_volterra, P_lna_volterra] = utils.restore_model_coefficients(theta_volterra, preproc_volterra, y_scale);

waveform_imd3_f_out = (preproc_base.X_test_normalized * P_n) * y_scale;
waveform_imd3_f_out_cheb = (preproc_cheb.X_test_normalized * P_n_cheb) * y_scale;
waveform_imd3_f_out_gmp = (preproc_gmp.X_test_normalized * P_n_gmp) * y_scale;
waveform_imd3_f_out_volterra = (preproc_volterra.X_test_normalized * P_n_volterra) * y_scale;

% Final metrics
nmse  = utils.compute_NMSE(waveform_imd3_f_out, y_test);
acepr = utils.compute_ACEPR(waveform_imd3_f_out, y_test, f_pass * 2e-6, 0, f_pass * 2e-6, fs * 1e-6);
disp("Base regressor")
disp("NMSE:  " + num2str(nmse,  '%.2f') + " dB");
disp("ACEPR: " + num2str(acepr, '%.2f') + " dB");

nmse_cheb  = utils.compute_NMSE(waveform_imd3_f_out_cheb, y_test);
acepr_cheb = utils.compute_ACEPR(waveform_imd3_f_out_cheb, y_test, f_pass * 2e-6, 0, f_pass * 2e-6, fs * 1e-6);
disp("Chebyshev regressor")
disp("NMSE:  " + num2str(nmse_cheb,  '%.2f') + " dB");
disp("ACEPR: " + num2str(acepr_cheb, '%.2f') + " dB");

nmse_gmp  = utils.compute_NMSE(waveform_imd3_f_out_gmp, y_test);
acepr_gmp = utils.compute_ACEPR(waveform_imd3_f_out_gmp, y_test, f_pass * 2e-6, 0, f_pass * 2e-6, fs * 1e-6);
disp("gmp regressor")
disp("NMSE:  " + num2str(nmse_gmp,  '%.2f') + " dB");
disp("ACEPR: " + num2str(acepr_gmp, '%.2f') + " dB");

nmse_volterra  = utils.compute_NMSE(waveform_imd3_f_out_volterra, y_test);
acepr_volterra = utils.compute_ACEPR(waveform_imd3_f_out_volterra, y_test, f_pass * 2e-6, 0, f_pass * 2e-6, fs * 1e-6);
disp("volterra regressor")
disp("NMSE:  " + num2str(nmse_volterra,  '%.2f') + " dB");
disp("ACEPR: " + num2str(acepr_volterra, '%.2f') + " dB");
%%
% PSD plotting
[psd_in, f]  = utils.compute_PSD(waveform_imd3, fs);
[psd_target, ~]  = utils.compute_PSD(y_test, fs);
[psd_predicted, ~] = utils.compute_PSD(waveform_imd3_f_out, fs);
[psd_predicted_cheb, ~] = utils.compute_PSD(waveform_imd3_f_out_cheb, fs);
[psd_predicted_gmp, ~] = utils.compute_PSD(waveform_imd3_f_out_gmp, fs);
[psd_predicted_volterra, ~] = utils.compute_PSD(waveform_imd3_f_out_volterra, fs);
[psd_waveform_1, ~]  = utils.compute_PSD(waveform_1, fs);
[psd_waveform_2, ~]  = utils.compute_PSD(waveform_2, fs);

figure
hold on
plot(f/1e6, pow2db(psd_in/max(abs(psd_in))), ...
    Color = "magenta", LineStyle = "-", ...
    DisplayName = "Measured IMD3");
plot(f/1e6, pow2db(psd_predicted/max(abs(psd_predicted))), ...
    Color = "blue", LineStyle = "-", ...
    DisplayName = "Base Model (predicted IMD3)");
plot(f/1e6, pow2db(psd_predicted_cheb/max(abs(psd_predicted_cheb))), ...
    Color = "green", LineStyle = "-", ...
    DisplayName = "Chebyshev Model (predicted IMD3)");
plot(f/1e6, pow2db(psd_predicted_gmp/max(abs(psd_predicted_gmp))), ...
    Color = "#622308", LineStyle = "-", ...
    DisplayName = "GMP Model (predicted IMD3)");
plot(f/1e6, pow2db(psd_predicted_volterra/max(abs(psd_predicted_volterra))), ...
    Color = "#61067c", LineStyle = "-", ...
    DisplayName = "Volterra Model (predicted IMD3)");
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
ylabel("PSD, dBW");

grid on
grid minor
title("PSD", filename, 'Interpreter', 'none');

legend("Location", "southwest");
fontsize(14, "points");

if exist('history', 'var')
    figure
    hold on
    plot(history.mse, ...
        Color = "blue", LineStyle = "-", ...
        DisplayName = "Base Model");
    plot(history_cheb.mse, ...
        Color = "green", LineStyle = "-", ...
        DisplayName = "Chebyshev Model");
    plot(history_gmp.mse, ...
        Color = "black", LineStyle = "-", ...
        DisplayName = "GMP Model");
    plot(history_volterra.mse, ...
        Color = "yellow", LineStyle = "-", ...
        DisplayName = "Volterra Model");
    xlabel("num epochs");
    ylabel("loss");
    grid on
    title(algorithm_name, filename, 'Interpreter', 'none');
    legend();
end

%%
elapsed_time = toc(t);
fprintf("Execution time: %.4f seconds\n", elapsed_time);
%%
function check_num_params(x, max_params)
num_params = size(x, 2);
if num_params > max_params
    error("Model has too many complex coefficients: %d (max %d)", num_params, max_params);
else
    disp("Model has complex coefficients: " + num2str(num_params, '%d'));
end

end

%%


function [w, history] = lms(Phi, d, mu, num_epochs, shuffle)

if nargin < 4
    num_epochs = 1;
end

if nargin < 5
    shuffle = false;
end

[N, K] = size(Phi);

d = d(:);

assert(numel(d) == N, 'Phi and d must have the same number of samples.');

% Initialize coefficients
w = complex(zeros(K, 1));

% Training history
history.mse = zeros(num_epochs, 1);
history.gradient_norm = zeros(num_epochs, 1);

for epoch = 1:num_epochs

    if shuffle
        order = randperm(N);
    else
        order = 1:N;
    end

    for n = 1:N

        idx = order(n);

        % Current input vector
        phi = Phi(idx, :).';

        % Desired output
        desired = d(idx);

        % Prediction
        y_hat = phi.' * w;

        % Error
        e = desired - y_hat;

        % LMS coefficient update
        w = w + mu * conj(phi) * e;

    end

    % Full training-set MSE
    e_full = d - Phi * w;

    history.mse(epoch) = mean(abs(e_full).^2);

    % Gradient norm of the full objective
    history.gradient_norm(epoch) = norm(Phi' * e_full / N);

end

end

%%
function [w, history] = block_lms(Phi, d, block_size, mu0, num_epochs, shuffle, decay)

if nargin < 5
    num_epochs = 1;
end

if nargin < 6
    shuffle = false;
end

if nargin < 7
    decay = 0.01;
end

[N, K] = size(Phi);

w = zeros(K, 1);

num_blocks = ceil(N / block_size);
% fprintf("num_blocks: %d", num_blocks);

history.mse = zeros(num_epochs, 1);
history.gradient_norm = zeros(num_epochs, 1);
history.mu = zeros(num_epochs, 1);

for epoch = 1:num_epochs

    % Decreasing learning rate
    mu = mu0 / (1 + decay * (epoch - 1));

    history.mu(epoch) = mu;

    % Shuffle rows, preserving Phi-d correspondence
    if shuffle
        order = randperm(N);
    else
        order = 1:N;
    end

    for b = 1:num_blocks

        first_idx = (b - 1) * block_size + 1;
        last_idx = min(b * block_size, N);

        idx = order(first_idx:last_idx);

        Phi_b = Phi(idx, :);
        d_b = d(idx);

        B = numel(idx);

        e = d_b - Phi_b * w;

        gradient = (Phi_b' * e) / B;

        w = w + mu * gradient;

    end

    % Full training-set MSE after each epoch
    e_full = d - Phi * w;

    history.mse(epoch) = mean(abs(e_full).^2);

    % Gradient norm of the full objective
    history.gradient_norm(epoch) = ...
        norm(Phi' * e_full / N);

end
end

%%

function [w, history] = adam_matlab(Phi, d, batch_size, lr, num_epochs, scheduler, log_interval)

[N, K] = size(Phi);
d = d(:);

assert(numel(d) == N, ...
    'Phi and d must have equal sample counts.');

% Logging configuration
if nargin < 7 || isempty(log_interval)
    log_interval = 0;
end

assert(isscalar(log_interval) && log_interval >= 0 && ...
    log_interval == floor(log_interval), ...
    'log_interval must be a non-negative integer.');

% Scheduler configuration
if nargin < 6 || isempty(scheduler)
    scheduler = struct();
end

defaults.enabled = true;
defaults.patience = 10;
defaults.factor = 0.5;
defaults.min_lr = 1e-6;
defaults.threshold = 1e-4;

fields = fieldnames(defaults);

for i = 1:numel(fields)
    name = fields{i};

    if ~isfield(scheduler, name)
        scheduler.(name) = defaults.(name);
    end
end

assert(scheduler.patience >= 1, ...
    'patience must be >= 1.');

assert(scheduler.factor > 0 && scheduler.factor < 1, ...
    'factor must be between 0 and 1.');

assert(scheduler.min_lr > 0, ...
    'min_lr must be positive.');

% Complex parameters
w = complex(zeros(K, 1));

% Adam moments
m = complex(zeros(K, 1));
v = zeros(K, 1);

beta1 = 0.9;
beta2 = 0.999;
epsilon = 1e-8;

iteration = 0;
num_batches = ceil(N / batch_size);

% Scheduler state
best_mse = Inf;
bad_epochs = 0;

% History
history.mse = zeros(num_epochs, 1);
history.lr = zeros(num_epochs, 1);
history.lr_next = zeros(num_epochs, 1);
history.lr_reduced = false(num_epochs, 1);

for epoch = 1:num_epochs

    order = randperm(N);

    for b = 1:num_batches

        first_idx = (b - 1) * batch_size + 1;
        last_idx = min(b * batch_size, N);

        idx = order(first_idx:last_idx);

        Phi_b = Phi(idx, :);
        d_b = d(idx);

        B = numel(idx);

        % Gradient of complex-valued MSE
        residual = Phi_b * w - d_b;
        gradient = (Phi_b' * residual) / B;

        iteration = iteration + 1;

        % First moment
        m = beta1 * m + (1 - beta1) * gradient;

        % Second moment
        v = beta2 * v + (1 - beta2) * abs(gradient).^2;

        % Bias correction
        m_hat = m / (1 - beta1^iteration);
        v_hat = v / (1 - beta2^iteration);

        % Parameter update
        w = w - lr * m_hat ./ (sqrt(v_hat) + epsilon);

    end

    % Full training-set MSE
    residual = Phi * w - d;
    current_mse = mean(abs(residual).^2);

    history.mse(epoch) = current_mse;
    history.lr(epoch) = lr;

    % ReduceLROnPlateau
    if scheduler.enabled

        if current_mse < best_mse * (1 - scheduler.threshold)

            best_mse = current_mse;
            bad_epochs = 0;

        else

            bad_epochs = bad_epochs + 1;

        end

        if bad_epochs >= scheduler.patience && lr > scheduler.min_lr

            old_lr = lr;
            lr = max(lr * scheduler.factor, scheduler.min_lr);

            bad_epochs = 0;

            history.lr_reduced(epoch) = true;

            if log_interval > 0
                fprintf(['Epoch %d: MSE plateau detected. ', ...
                    'LR: %.3e -> %.3e\n'], ...
                    epoch, old_lr, lr);
            end

        end

    end

    history.lr_next(epoch) = lr;

    % Epoch logging
    if log_interval > 0 && mod(epoch, log_interval) == 0
        fprintf('Epoch [%d/%d] | MSE: %.6e | LR: %.3e\n', ...
            epoch, num_epochs, current_mse, lr);
    end

end

end


%%

function [w, history] = gradient_descent_complex(X, y, opts)

arguments
    X (:,:) double
    y (:,1) double
    opts struct = struct()
end

if ~isfield(opts, 'mu')
    opts.mu = 0;
end

if ~isfield(opts, 'max_iter')
    opts.max_iter = 1000;
end

if ~isfield(opts, 'tol')
    opts.tol = 1e-8;
end

[N, K] = size(X);

R = (X' * X) / N;
p = (X' * y) / N;

R = (R + R') / 2;

lambda_max = max(real(eig(R)));

if opts.mu == 0
    mu = 1 / lambda_max;
else
    mu = opts.mu;
end

w = complex(zeros(K, 1));

history.mse = zeros(opts.max_iter, 1);
history.grad_norm = zeros(opts.max_iter, 1);
history.weight_norm = zeros(opts.max_iter, 1);

for k = 1:opts.max_iter

    grad = R * w - p;

    w = w - mu * grad;

    residual = X * w - y;

    history.mse(k) = mean(abs(residual).^2);
    history.grad_norm(k) = norm(grad);
    history.weight_norm(k) = norm(w);

    if history.grad_norm(k) < opts.tol
        break;
    end
end

history.mse = history.mse(1:k);
history.grad_norm = history.grad_norm(1:k);
history.weight_norm = history.weight_norm(1:k);

history.iterations = k;
history.mu = mu;
history.lambda_max = lambda_max;
end

%%


function [w, info] = ridge_regression_complex(X, y, lambda, opts)
% Complex Ridge Regression
%
% Minimize:
%   ||X*w - y||^2 / N + lambda * ||w||^2
%
% Inputs:
%   X       - complex regressor matrix [N x K]
%   y       - complex target vector [N x 1]
%   lambda  - regularization parameter
%
% Options:
%   normalize_columns - normalize columns of X (default: true)
%   penalize_bias     - regularize all coefficients (default: true)
%
% Outputs:
%   w       - estimated coefficients in original basis
%   info    - diagnostics

arguments
    X (:,:) double
    y (:,1) double
    lambda (1,1) double {mustBeNonnegative}
    opts struct = struct()

end

if ~isfield(opts, 'normalize_columns')
    opts.normalize_columns = true;
end

if ~isfield(opts, 'penalize_bias')
    opts.penalize_bias = true;
end

[N, K] = size(X);

assert(numel(y) == N, ...
    'X and y must have compatible dimensions.');

% Column normalization
if opts.normalize_columns
    col_norms = vecnorm(X, 2, 1);
    col_norms(col_norms == 0) = 1;
else
    col_norms = ones(1, K);
end

Xn = X ./ col_norms;

% Normal equations
R = Xn' * Xn;
p = Xn' * y;

% Numerical Hermitian symmetry
R = (R + R') / 2;

% Regularization matrix
reg = eye(K);

if ~opts.penalize_bias
    reg(1,1) = 0;
end

% Ridge solution
A = R + N * lambda * reg;

wn = A \ p;

% Return coefficients to original basis
w = wn ./ col_norms.';

% Diagnostics
residual = X * w - y;

info.mse = mean(abs(residual).^2);

info.weight_norm = norm(w);
info.normalized_weight_norm = norm(wn);

info.lambda = lambda;
info.condition_X = cond(Xn);
info.condition_regularized = cond(A);

info.column_norms = col_norms;
info.normalized_weights = wn;
end


%%

function estimated_step = analyze_lms_input(Phi)

row_energy = sum(abs(Phi).^2, 2);
max_energy = max(row_energy);
estimated_step = 2 / max_energy;

% mean_energy = mean(row_energy);
% median_energy = median(row_energy);
% p99_energy = prctile(row_energy, 99);
% max_abs_element = max(abs(Phi), [], 'all');

end
