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
filename = "Info_RX_1";
% filename = "Info_RX_2";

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
        load("../data/" + filename + ".mat", values{:});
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
        load("../data/" + filename + ".mat", values{:});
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
        load("../data/" + filename + ".mat", values{:});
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
        load("../data/" + filename + ".mat", values{:});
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
        load("../data/" + filename + ".mat", values{:});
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
        load("../data/" + filename + ".mat", values{:});
        %
        pa_output = pa_output(:);
        waveform_1 = waveform_1(:);
        waveform_2 = waveform_2(:);
        min_length = min([length(pa_output), length(waveform_1), length(waveform_2)]);
        waveform_1 = waveform_1(1:min_length);
        waveform_2 = waveform_2(1:min_length);
    case {"Info_RX_1", "Info_RX_2"}
        f_1        = 5e6;                 % Bandwidth of the 1st signal, [Hz]
        f_2        = 5e6;                 % Bandwidth of the 2nd signal, [Hz]
        fs         = 245.76e6;            % Sample rate, [Hz]
        f_1_offset = 40e6;                % Carrier frequency of the 1st signal, [Hz]
        f_2_offset = 110e6;                % Carrier frequency of the 2nd signal, [Hz]
        f_pass     = 7.5e6;               % FIR filter pass frequency, [Hz]
        f_stop     = 9e6;                 % FIR filter stop frequency, [Hz]
        stopband_attenuation = 80;
        use_shift_and_filter = false;
        values = {"RX"};
        load("../data/" + filename + ".mat", values{:});
        pa_output = RX.noise(:);
        % pa_output = RX.y(:);
        waveform_1 = RX.x1(:);
        waveform_2 = RX.x2(:);
    otherwise
        error("Unknown filename");
end

%%

max_params = 1000;

% LNA IMD model hyperparameters
N = 1e4;                         % Dataset size
P = 2;                            % Select 2 * f_1 - f_2
M = 10;                           % Memory depth
K = 7;                            % Nonlinearity order

% chebyshev
S  = 3;
L1 = 2;
L2 = 2;
Q1 = 4;
Q2 = 4;

% gmp
A = struct('a_max', 2, ...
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


idx_train = 1:N;                  % Train idx
% idx_test  = N + 1:2*N;          % Test idx
idx_test  = idx_train;            % Test idx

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

scale1 = max(abs(waveform_1));
scale2 = max(abs(waveform_2));
x1 = waveform_1 / scale1;
x2 = waveform_2 / scale2;

x1_train = x1(idx_train);
x1_test = x1(idx_test);
x2_train = x2(idx_train);
x2_test = x2(idx_test);

y_train  = waveform_imd3_f(idx_train);
y_test   = waveform_imd3_f(idx_test);
y_scale  = max(abs(y_train));
y_train_n = y_train / y_scale;

X_train = build_regressor(x1_train, x2_train, P, M, K);
X_train_cheb = build_dualband_cheb_gmp(x1_train, x2_train, S, L1, L2, Q1, Q2);
X_test = build_regressor(x1_test, x2_test, P, M, K);
X_test_cheb = build_dualband_cheb_gmp(x1_test, x2_test, S, L1, L2, Q1, Q2);
X_train_gmp = build_regressor_gmp(x1_train, x2_train, A, B, C);
X_test_gmp = build_regressor_gmp(x1_test, x2_test, A, B, C);


disp("Base regressor")
check_num_params(X_train, max_params);
disp("Chebyshev regressor")
check_num_params(X_train_cheb, max_params);
disp("GMP regressor")
check_num_params(X_train_gmp, max_params);

col_norms = vecnorm(X_train);
col_norms_cheb = vecnorm(X_train_cheb);
col_norms_gmp = vecnorm(X_train_gmp);
col_norms(col_norms == 0) = 1;
col_norms_cheb(col_norms_cheb == 0) = 1;
col_norms_gmp(col_norms_gmp == 0) = 1;
X_train_n = X_train ./ col_norms;
X_train_n_cheb = X_train_cheb ./ col_norms_cheb;
X_train_n_gmp = X_train_gmp ./ col_norms_gmp;
X_test_n = X_test ./ col_norms;
X_test_n_cheb = X_test_cheb ./ col_norms_cheb;
X_test_n_gmp = X_test_gmp ./ col_norms_gmp;

if use_whitening

    lambda_rel = 1e-10;

    T = make_whitening_transform(X_train_n, lambda_rel);
    T_cheb = make_whitening_transform(X_train_n_cheb, lambda_rel);
    T_gmp = make_whitening_transform(X_train_n_gmp, lambda_rel);

    Z_train = X_train_n * T;
    Z_test = X_test_n * T;

    Z_train_cheb = X_train_n_cheb * T_cheb;
    Z_test_cheb = X_test_n_cheb * T_cheb;

    Z_train_gmp = X_train_n_gmp * T_gmp;
    Z_test_gmp = X_test_n_gmp * T_gmp;

else

    Z_train = X_train_n;
    Z_test = X_test_n;

    Z_train_cheb = X_train_n_cheb;
    Z_test_cheb = X_test_n_cheb;

    Z_train_gmp = X_train_n_gmp;
    Z_test_gmp = X_test_n_gmp;

end

%% learning

step = analyze_lms_input(Z_train);
step_cheb = analyze_lms_input(Z_train_cheb);
step_gmp = analyze_lms_input(Z_train_gmp);

disp("---------------");
disp(algorithm_name);
switch algorithm_name
    case "ls"
        theta = lsqminnorm(Z_train, y_train_n, RegularizationFactor=reg_factor);
        theta_cheb = lsqminnorm(Z_train_cheb, y_train_n, RegularizationFactor=reg_factor);
        theta_gmp = lsqminnorm(Z_train_gmp, y_train_n, RegularizationFactor=reg_factor);
    case "lms"
        [theta, history] = lms(Z_train, y_train_n, step, num_epochs, shuffle);
        [theta_cheb, history_cheb] = lms(Z_train_cheb, y_train_n, step_cheb, num_epochs, shuffle);
        [theta_gmp, history_gmp] = lms(Z_train_gmp, y_train_n, step_gmp, num_epochs, shuffle);
    case "blocklms"
        [theta, history] = block_lms(Z_train, y_train_n, block_size, step, num_epochs, shuffle);
        [theta_cheb, history_cheb] = block_lms(Z_train_cheb, y_train_n, block_size, step_cheb, num_epochs, shuffle);
        [theta_gmp, history_gmp] = block_lms(Z_train_gmp, y_train_n, block_size, step_gmp, num_epochs, shuffle);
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
    case "gradient_descent"
        [theta, history] = gradient_descent_complex(Z_train, y_train_n, opts);
        [theta_cheb, history_cheb] = gradient_descent_complex(Z_train_cheb, y_train_n, opts);
        [theta_gmp, history_gmp] = gradient_descent_complex(Z_train_gmp, y_train_n, opts);
    case "ridge_regression"
        [theta, history] = ridge_regression_complex(Z_train, y_train_n, lambda);
        [theta_cheb, history_cheb] = ridge_regression_complex(Z_train_cheb, y_train_n, lambda);
        [theta_gmp, history_gmp] = ridge_regression_complex(Z_train_gmp, y_train_n, lambda);
    otherwise
        error("Unknown algorithm");
end
disp("---------------");

assert(all([ ...
    all(isfinite(theta), 'all'), ...
    all(isfinite(theta_cheb), 'all'), ...
    all(isfinite(theta_gmp), 'all')]), ...
    'NaN or Inf values detected');

if use_whitening

    P_n = T * theta;
    P_n_cheb = T_cheb * theta_cheb;
    P_n_gmp = T_gmp * theta_gmp;

else

    P_n = theta;
    P_n_cheb = theta_cheb;
    P_n_gmp = theta_gmp;

end


P_lna = P_n ./ col_norms(:) * y_scale;
P_lna_cheb = P_n_cheb ./ col_norms_cheb(:) * y_scale;
P_lna_gmp = P_n_gmp ./ col_norms_gmp(:) * y_scale;

waveform_imd3_f_out = (X_test_n * P_n) * y_scale;
waveform_imd3_f_out_cheb = (X_test_n_cheb * P_n_cheb) * y_scale;
waveform_imd3_f_out_gmp = (X_test_n_gmp * P_n_gmp) * y_scale;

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
%%
% PSD plotting
[psd_in, f]  = utils.compute_PSD(waveform_imd3, fs);
[psd_target, ~]  = utils.compute_PSD(y_test, fs);
[psd_predicted, ~] = utils.compute_PSD(waveform_imd3_f_out, fs);
[psd_predicted_cheb, ~] = utils.compute_PSD(waveform_imd3_f_out_cheb, fs);
[psd_predicted_gmp, ~] = utils.compute_PSD(waveform_imd3_f_out_gmp, fs);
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
function X = build_regressor(x1, x2, P, M, K)
% BUILD_REGRESSOR
%
% Implements:
%
% phi(p,m,k,r,n) =
%   x1(n-m)^(p+1) * conj(x2(n-m))^p *
%   |x1(n-m)|^(2*(k-r)) *
%   |x2(n-m)|^(2*r)
%
% P        : maximum power, p = 1:P
% M        : maximum memory delay, m = 0:M
% K        : maximum nonlinearity parameter
%
% X        : regression matrix

    x1 = x1(:);
    x2 = x2(:);

    m_values = 0:M;
    p_values = 1:P;
    L = numel(x1);

    assert(numel(x2) == L, 'x1 and x2 must have equal lengths.');
    assert(all(p_values >= 0 & p_values <= K + 1), 'Each p must satisfy 1 <= p <= K+1.');
    assert(M < L, 'Memory depth must be smaller than signal length.');

    num_coeffs = 0;

    for p = p_values
        q = K - p + 1;

        % Number of (k,r) combinations:
        num_kr = (q + 1) * (q + 2) / 2;

        num_coeffs = num_coeffs + numel(m_values) * num_kr;
    end

    X = complex(zeros(L, num_coeffs));

    col = 0;

    for p = p_values

        for m = m_values

            rows = (m + 1):L;

            a = x1(rows - m);
            b = x2(rows - m);

            for k = 0:(K - p + 1)
                for r = 0:k
                    col = col + 1;

                    phi = ...
                        a.^(p + 1) .* ...
                        conj(b).^p .* ...
                        abs(a).^(2 * (k - r)) .* ...
                        abs(b).^(2 * r);

                    X(rows, col) = phi;

                end
            end
        end
    end
end



function X = build_dualband_cheb_gmp(x1, x2, S, L1, L2, Q1, Q2)

    x1 = x1(:);
    x2 = x2(:);

    N = numel(x1);

    assert(numel(x2) == N, 'x1 and x2 must have equal lengths.');

    assert(S < N && L1 < N && L2 < N, 'Memory depths must be smaller than signal length.');

    % Normalized power mapped to [-1, 1].
    % Assumes max(abs(x1)) and max(abs(x2)) <= 1.
    z1 = 2 * abs(x1).^2 - 1;
    z2 = 2 * abs(x2).^2 - 1;

    % Precompute Chebyshev polynomials.
    T1 = chebyshev_matrix(z1, Q1);
    T2 = chebyshev_matrix(z2, Q2);

    % Number of coefficients for one complex-signal delay.
    num_per_s = 1 + Q1 * (L1 + 1) + Q2 * (L2 + 1) + Q1 * Q2 * (L1 + 1) * (L2 + 1);

    num_coeffs = (S + 1) * num_per_s;

    X = complex(zeros(N, num_coeffs));

    % Columns in X:
    % [s, l1, l2, i, j]

    col = 0;

    for s = 0:S

        % Basic phase-aligned term: T0(z1) * T0(z2)

        rows = (s + 1):N;

        a = x1(rows - s);
        b = x2(rows - s);

        col = col + 1;

        X(rows, col) = a.^2 .* conj(b);

        % First-band envelope terms: i > 0, j = 0

        for i = 1:Q1
            for l1 = 0:L1

                rows = (max(s, l1) + 1):N;

                a = x1(rows - s);
                b = x2(rows - s);

                envelope = T1(rows - l1, i + 1);

                col = col + 1;

                X(rows, col) = a.^2 .* conj(b) .* envelope;

            end
        end

        % Second-band envelope terms: i = 0, j > 0

        for j = 1:Q2
            for l2 = 0:L2

                rows = (max(s, l2) + 1):N;

                a = x1(rows - s);
                b = x2(rows - s);

                envelope = T2(rows - l2, j + 1);

                col = col + 1;

                X(rows, col) = a.^2 .* conj(b) .* envelope;

            end
        end

        % Cross-band envelope terms: i > 0, j > 0

        for i = 1:Q1
            for j = 1:Q2

                for l1 = 0:L1
                    for l2 = 0:L2

                        max_delay = max([s, l1, l2]);

                        rows = (max_delay + 1):N;

                        a = x1(rows - s);
                        b = x2(rows - s);

                        env1 = T1(rows - l1, i + 1);
                        env2 = T2(rows - l2, j + 1);

                        col = col + 1;

                        X(rows, col) = a.^2 .* conj(b) .* env1 .* env2;

                    end
                end
            end
        end
    end

    assert(col == num_coeffs, 'Unexpected number of generated coefficients.');

end


function T = chebyshev_matrix(z, Q)

    N = numel(z);

    T = zeros(N, Q + 1);

    T(:, 1) = 1;

    if Q >= 1
        T(:, 2) = z;
    end

    for q = 2:Q
        T(:, q + 1) = 2 * z .* T(:, q) - T(:, q - 1);
    end

end

function X = build_regressor_gmp(x1, x2, A, B, C)
% BUILD_REGRESSOR_IMD3_GMP
%
% IMD3-oriented GMP regression matrix.
%
% Target frequency: 2*f1 - f2
%
% Base nonlinear interaction:
%   z3(n) = x1(n)^2 * conj(x2(n))
%
% Group A: Memoryless terms
%
%   phi_A(a,b,n) =
%       z3(n) * |x1(n)|^(2*a) * |x2(n)|^(2*b)
%
% Group B: Lagging envelope terms
%
%   phi_B(a,b,c,d,m,n) =
%       z3(n) *
%       |x1(n)|^(2*a) * |x2(n)|^(2*b) *
%       |x1(n-m)|^(2*c) * |x2(n-m)|^(2*d)
%
% Group C: Leading envelope terms
%
%   phi_C(a,b,c,d,m,n) =
%       z3(n-m) *
%       |x1(n)|^(2*a) * |x2(n)|^(2*b) *
%       |x1(n-m)|^(2*c) * |x2(n-m)|^(2*d)
%
% Parameters:
%
% A.a_max : maximum current x1 envelope exponent index
% A.b_max : maximum current x2 envelope exponent index
%
% B.a_max : maximum current x1 envelope exponent index
% B.b_max : maximum current x2 envelope exponent index
% B.c_max : maximum delayed x1 envelope exponent index
% B.d_max : maximum delayed x2 envelope exponent index
% B.M     : maximum memory delay
%
% C.a_max : maximum current x1 envelope exponent index
% C.b_max : maximum current x2 envelope exponent index
% C.c_max : maximum delayed x1 envelope exponent index
% C.d_max : maximum delayed x2 envelope exponent index
% C.M     : maximum memory delay
%
% All exponent indices start at zero.
%
% Example:
%
% A = struct('a_max', 2, 'b_max', 2);
% B = struct('a_max', 1, 'b_max', 1, ...
%            'c_max', 1, 'd_max', 1, 'M', 5);
% C = struct('a_max', 1, 'b_max', 1, ...
%            'c_max', 1, 'd_max', 1, 'M', 5);
%
% X = build_regressor_imd3_gmp(x1, x2, A, B, C);
%
% Output:
%   X : regression matrix, one column per nonlinear basis function.

    x1 = x1(:);
    x2 = x2(:);

    L = numel(x1);

    assert(numel(x2) == L, ...
        'x1 and x2 must have equal lengths.');

    % Validate configuration
    validate_group_A(A);
    validate_group_BC(B, 'B');
    validate_group_BC(C, 'C');

    % Number of coefficients
    num_A = 0;
    num_B = 0;
    num_C = 0;

    if ~isempty(A)
        num_A = (A.a_max + 1) * (A.b_max + 1);
    end

    if ~isempty(B)
        num_B = (B.a_max + 1) * (B.b_max + 1) * ...
                (B.c_max + 1) * (B.d_max + 1) * B.M;
    end

    if ~isempty(C)
        num_C = (C.a_max + 1) * (C.b_max + 1) * ...
                (C.c_max + 1) * (C.d_max + 1) * C.M;
    end

    num_coeffs = num_A + num_B + num_C;

    X = complex(zeros(L, num_coeffs));

    col = 0;

    % Base IMD3 interaction

    z3 = x1.^2 .* conj(x2);

    p1 = abs(x1).^2;
    p2 = abs(x2).^2;

    % Group A: Memoryless terms

    if ~isempty(A)

        for a = 0:A.a_max
            for b = 0:A.b_max

                col = col + 1;

                phi = z3 .* ...
                      p1.^a .* ...
                      p2.^b;

                X(:, col) = phi;

            end
        end
    end

    % Group B: Lagging envelope terms

    if ~isempty(B)

        for m = 1:B.M

            rows = (m + 1):L;

            z = z3(rows);

            p1_now = p1(rows);
            p2_now = p2(rows);

            p1_delayed = p1(rows - m);
            p2_delayed = p2(rows - m);

            for a = 0:B.a_max
                for b = 0:B.b_max
                    for c = 0:B.c_max
                        for d = 0:B.d_max

                            col = col + 1;

                            phi = z .* ...
                                  p1_now.^a .* ...
                                  p2_now.^b .* ...
                                  p1_delayed.^c .* ...
                                  p2_delayed.^d;

                            X(rows, col) = phi;

                        end
                    end
                end
            end
        end
    end

    % Group C: Leading envelope terms

    if ~isempty(C)

        for m = 1:C.M

            rows = (m + 1):L;

            z_delayed = z3(rows - m);

            p1_now = p1(rows);
            p2_now = p2(rows);

            p1_delayed = p1(rows - m);
            p2_delayed = p2(rows - m);

            for a = 0:C.a_max
                for b = 0:C.b_max
                    for c = 0:C.c_max
                        for d = 0:C.d_max

                            col = col + 1;

                            phi = z_delayed .* ...
                                  p1_now.^a .* ...
                                  p2_now.^b .* ...
                                  p1_delayed.^c .* ...
                                  p2_delayed.^d;

                            X(rows, col) = phi;

                        end
                    end
                end
            end
        end
    end

    assert(col == num_coeffs, ...
        'Unexpected number of generated regressors.');

end


% Validation functions

function validate_group_A(S)

    if isempty(S)
        return;
    end

    required = {'a_max', 'b_max'};

    for k = 1:numel(required)
        assert(isfield(S, required{k}), ...
            'Group A must contain field %s.', required{k});
    end

    assert(S.a_max >= 0 && S.a_max == floor(S.a_max));
    assert(S.b_max >= 0 && S.b_max == floor(S.b_max));

end


function validate_group_BC(S, name)

    if isempty(S)
        return;
    end

    required = {'a_max', 'b_max', 'c_max', 'd_max', 'M'};

    for k = 1:numel(required)
        assert(isfield(S, required{k}), ...
            'Group %s must contain field %s.', name, required{k});
    end

    fields = {'a_max', 'b_max', 'c_max', 'd_max', 'M'};

    for k = 1:numel(fields)
        value = S.(fields{k});

        assert(value >= 0 && value == floor(value), ...
            'Group %s: %s must be a non-negative integer.', ...
            name, fields{k});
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

function T = make_whitening_transform(X, lambda_rel)

    if nargin < 2
        lambda_rel = 1e-3;
    end

    [N, ~] = size(X);

    % Empirical covariance matrix
    R = (X' * X) / N;

    % Numerical Hermitian symmetry
    R = (R + R') / 2;

    % Eigendecomposition
    [V, D] = eig(R);

    eigenvalues = real(diag(D));

    % Sort eigenvalues in descending order
    [eigenvalues, idx] = sort(eigenvalues, 'descend');
    V = V(:, idx);

    eigenvalues = max(eigenvalues, 0);

    % Regularization
    lambda = lambda_rel * max(eigenvalues);

    % Whitening transform
    T = V * diag(1 ./ sqrt(eigenvalues + lambda)) * V';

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
