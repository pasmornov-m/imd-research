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
K = 3;                            % Nonlinearity order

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
                        PassbandRipple = 0.1);
dt  = round(outputDelay(lpf) * fs);

% Data loading
load("../data/" + filename + ".mat", 'pa_input', 'pa_output', 'waveform_1', 'waveform_2');

% Shifting and filtering
waveform_imd3   = pa_output.' .* exp(-1j * 2 * pi * (1:length(pa_output)) * df / fs);
waveform_imd3_f = lpf(waveform_imd3.');
waveform_imd3_f = waveform_imd3_f(dt + 1:end);

% IMD3 modeling (train)
x1_train = waveform_1(idx_train) / max(abs(waveform_1(idx_train)));
x2_train = waveform_2(idx_train) / max(abs(waveform_2(idx_train)));

X_train = build_regressor(x1_train, x2_train, P, M, K);

P_lna = lsqminnorm(X_train, waveform_imd3_f(idx_train), RegularizationFactor = 0.0);
num_params = numel(P_lna);

if num_params > 700
    error("P_lna has too many complex coefficients: %d (max 700)", num_params);
else
    disp("P_lna has complex coefficients: " + num2str(num_params, '%d'));
end

% IMD3 model test
x1_test = waveform_1(idx_test) / max(abs(waveform_1(idx_test)));
x2_test = waveform_2(idx_test) / max(abs(waveform_2(idx_test)));

X_test = build_regressor(x1_test, x2_test, P, M, K);

waveform_imd3_f_out = X_test * P_lna;

% Final metrics
nmse  = utils.compute_NMSE(waveform_imd3_f_out, waveform_imd3_f(idx_test));
acepr = utils.compute_ACEPR(waveform_imd3_f_out, waveform_imd3_f(idx_test), f_pass * 2e-6, 0, f_pass * 2e-6, fs * 1e-6);

disp("NMSE:  " + num2str(nmse,  '%.2f') + " dB");
disp("ACEPR: " + num2str(acepr, '%.2f') + " dB");

% PSD plotting
[psd_in, f]  = utils.compute_PSD(waveform_imd3_f_out, fs);
[psd_out, ~] = utils.compute_PSD(waveform_imd3_f(idx_test), fs);

figure
hold on
plot(f/1e6, pow2db(psd_in/max(abs(psd_in))), ...
    Color = [0 0 0], LineWidth = 0.8, LineStyle = "-", ...
    DisplayName = "Model (predicted IMD3)");
plot(f/1e6, pow2db(psd_out/max(abs(psd_out))), ...
    Color = [1 0 0], LineWidth = 0.8, LineStyle = "-", ...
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