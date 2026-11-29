clear all
clearvars
close all

% Options
fs         = 245.76e6;            % Sample rate, [Hz]
f_1        = 5e6;                 % Bandwidth of the 1st signal, [Hz]
f_2        = 5e6;                 % Bandwidth of the 2nd signal, [Hz]
f_1_offset = 20e6;                % Carrier frequency of the 1st signal, [Hz]
f_2_offset = 40e6;                % Carrier frequency of the 2nd signal, [Hz]
f_pass     = 7.5e6;               % FIR filter pass frequency, [Hz]
f_stop     = 9e6;                 % FIR filter stop frequency, [Hz]

% LNA IMD model hyperparameters
N = 10e3;                         % Dataset size
P = 1;                            % Select 2 * f_1 - f_2
M = 15;                           % Memory depth
K = 6;                            % Nonlinearity order

idx_train = 1:N;                  % Train idx
% idx_test  = N + 1:2*N;          % Test idx
idx_test  = idx_train;            % Test idx

filename = "lna_lte_data_20_40";  % Dataset filename

df = 2 * f_1_offset - f_2_offset;

% FIR filter generation
lpf = dsp.LowpassFilter(FilterType = 'FIR', ...
                        PassbandFrequency = f_pass, ...
                        StopbandFrequency = f_stop, ...
                        SampleRate = fs, ...
                        PassbandRipple = 0.1, ...
                        StopbandAttenuation = 120);
dt  = round(outputDelay(lpf) * fs);

% Data loading
load("../data/" + filename + ".mat", 'pa_input', 'pa_output', 'waveform_1', 'waveform_2');

% Shifting and filtering
waveform_imd3   = pa_output.' .* exp(-1j * 2 * pi * (1:length(pa_output)) * df / fs);
waveform_imd3_f = lpf(waveform_imd3.');
waveform_imd3_f = waveform_imd3_f(dt + 1:end);

%%

% PSD plotting
[psd_pa_output, f]  = utils.compute_PSD(waveform_imd3_f, fs);

figure
hold on
plot(f/1e6, pow2db(psd_pa_output/max(abs(psd_pa_output))), ...
    Color = [0 0 0], LineWidth = 0.8, LineStyle = "-", ...
    DisplayName = "pa output");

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

% 4. Регрессор на train + нормировка колонок
X_train = build_regressor(x1_train, x2_train, P, M, K);
col_norms = vecnorm(X_train);
col_norms(col_norms == 0) = 1;
X_train_n = X_train ./ col_norms;

P_n = lsqminnorm(X_train_n, y_train_n, RegularizationFactor=0);

P_lna = P_n ./ col_norms(:) * y_scale;

num_params = numel(P_lna);

if num_params > 700
    error("P_lna has too many complex coefficients: %d (max 700)", num_params);
else
    disp("P_lna has complex coefficients: " + num2str(num_params, '%d'));
end

X_test = build_regressor(x1_test, x2_test, P, M, K);
X_test_n = X_test ./ col_norms;
waveform_imd3_f_out = (X_test_n * P_n) * y_scale;

% Final metrics
nmse  = utils.compute_NMSE(waveform_imd3_f_out, y_test);
acepr = utils.compute_ACEPR(waveform_imd3_f_out, y_test, f_pass * 2e-6, 0, f_pass * 2e-6, fs * 1e-6);

disp("NMSE:  " + num2str(nmse,  '%.2f') + " dB");
disp("ACEPR: " + num2str(acepr, '%.2f') + " dB");
%%
% PSD plotting
[psd_in, ~]  = utils.compute_PSD(waveform_imd3, fs);
[psd_target, f]  = utils.compute_PSD(y_test, fs);
[psd_predicted, ~] = utils.compute_PSD(waveform_imd3_f_out, fs);

figure
hold on
plot(f/1e6, pow2db(psd_in/max(abs(psd_in))), ...
    Color = "magenta", LineStyle = "-", ...
    DisplayName = "Output signal");
plot(f/1e6, pow2db(psd_target/max(abs(psd_target))), ...
    Color = [0 0 0], LineStyle = "-", ...
    DisplayName = "Model (predicted IMD3)");
plot(f/1e6, pow2db(psd_predicted/max(abs(psd_predicted))), ...
    Color = [1 0 0], LineStyle = "-", ...
    DisplayName = "Measured IMD3");

xlim([-fs/1e6/2  fs/1e6/2]);
xlabel("f, MHz");
ylim([-60 0]);
ylabel("PSD, dBW");

grid on
grid minor
title("PSD by Welch");

legend("Location", "southwest");
fontsize(14, "points");


function X = build_regressor(x1, x2, P, M, K)
% BUILD_REGRESSOR  Build the generalized Volterra regressor matrix.
%
%   X = build_regressor(x1, x2, P, M, K) returns a matrix of size
%   [numel(x1) x (P*M*K*K)] whose columns are basis functions evaluated
%   for every admissible combination of (p, m, k, r).
%
%   x1, x2 : input waveforms (column vectors)
%   P      : intermodulation order selector (p = P)
%   M      : memory depth
%   K      : nonlinearity order

    L = numel(x1);

    X_tensor = zeros(L, P, M, K, K);
    X_n      = numel(X_tensor);
    X_d      = size(X_tensor);

    X_vec = zeros(X_n, 1);

    parfor n = 1:X_n
        [n_idx, p, m, k, r] = ind2sub(X_d, n);

        % Causality: n - m + 1 >= 1
        if (n_idx >= m) && (k <= K - p + 1) && (r <= k)
            X_vec(n) = basis_f(n_idx, p, m, k, r, x1, x2);
        end
    end

    X = reshape(X_vec, L, []);
end

function y = basis_f(n, p, m, k, r, x1, x2)
% BASIS_F  Single generalized Volterra basis function for IMD product.
%
%   y = basis_f(n, p, m, k, r, x1, x2) evaluates the basis function
%   at sample index n for the intermodulation product of order (p+1, p)
%   with memory delay m and nonlinearity indices k, r.
%
%   Note: the factor conj(x2)^p is kept for generality. For P = 1 it
%   reduces to conj(x2), which matches the simplified form.

    a = x1(n - m + 1);
    b = x2(n - m + 1);

    y = a^(p + 1) * conj(b)^p * ...
        abs(a)^(2 * (k - r)) * abs(b)^(2 * (r - 1));
end