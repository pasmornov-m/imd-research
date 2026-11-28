clear all %#ok<CLALL>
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

idx_train = 1: N;                 % Train idx
% idx_test  = N + 1: 2 * N;         % Test idx
idx_test  = idx_train;            % Test idx

filename = "lna_lte_data_20_40";  % Dataset filename

df = 2 * f_1_offset - f_2_offset;

% FIR filter generation
lpf = dsp.LowpassFilter(FilterType = 'FIR', PassbandFrequency = f_pass, StopbandFrequency = f_stop, SampleRate = fs, PassbandRipple = 0.1);
dt  = round(outputDelay(lpf) * fs);

% Data loading
load("../data/" + filename + ".mat", 'pa_input', 'pa_output', 'waveform_1', 'waveform_2');

% Shifting and filtering
waveform_imd3   = pa_output.' .* exp(-1j * 2 * pi * (1: length(pa_output)) * df / fs);
waveform_imd3_f = lpf(waveform_imd3.');
waveform_imd3_f = waveform_imd3_f(dt + 1: end);

% IMD3 modeling
x_1 = waveform_1(idx_train) / max(abs(waveform_1(idx_train)));
x_2 = waveform_2(idx_train) / max(abs(waveform_2(idx_train)));
basis_f = @(n, p, m, k, r) x_1(n - m + 1) ^ (p + 1) * conj(x_2(n - m + 1)) ^ p * ...
                       abs(x_1(n - m + 1)) ^ (2 * (k - r)) * abs(x_2(n - m + 1)) ^ (2 * (r - 1));

X   = zeros(length(idx_train), P, M, K, K);
X_n = numel(X);
X_d = size(X);

X_vec = zeros(X_n, 1);

parfor n = 1: X_n
    idx_args = cell(1, ndims(X));
    [idx_args{:}] = ind2sub(X_d, n);
    idx_args_list = cell2mat(idx_args);

    if (idx_args_list(1) >= idx_args_list(3))
        if K ~= 1
            if (idx_args_list(4) <= K - idx_args_list(2) + 1) && (idx_args_list(5) <= idx_args_list(4))
                X_vec(n) = basis_f(idx_args{:});
            end
        else
            idx_args_ = cat(2, idx_args, {1, 1});
            X_vec(n) = basis_f(idx_args_{:});
        end
    end
end

X = reshape(X_vec, length(idx_train), []);

P_lna = lsqminnorm(X, waveform_imd3_f(idx_train, 1), RegularizationFactor = 0.0);

% IMD3 model test
X   = zeros(length(idx_test), P, M, K, K);
X_n = numel(X);
X_d = size(X);

X_vec = zeros(X_n, 1);

x_1 = waveform_1(idx_test) / max(abs(waveform_1(idx_test)));
x_2 = waveform_2(idx_test) / max(abs(waveform_2(idx_test)));
basis_f = @(n, p, m, k, r) x_1(n - m + 1) ^ (p + 1) * conj(x_2(n - m + 1)) ^ p * ...
                       abs(x_1(n - m + 1)) ^ (2 * (k - r)) * abs(x_2(n - m + 1)) ^ (2 * (r - 1));

parfor n = 1: X_n
    idx_args = cell(1, ndims(X));
    [idx_args{:}] = ind2sub(X_d, n);
    idx_args_list = cell2mat(idx_args);

    if (idx_args_list(1) >= idx_args_list(3))
        if K ~= 1
            if (idx_args_list(4) <= K - idx_args_list(2) + 1) && (idx_args_list(5) <= idx_args_list(4))
                X_vec(n) = basis_f(idx_args{:});
            end
        else
            idx_args_ = cat(2, idx_args, {1, 1});
            X_vec(n) = basis_f(idx_args_{:});
        end
    end
end

X = reshape(X_vec, length(idx_test), []);

waveform_imd3_f_out = X * P_lna;

% Final metrics
nmse  = utils.compute_NMSE(waveform_imd3_f_out, waveform_imd3_f(idx_test, 1));
acepr = utils.compute_ACEPR(waveform_imd3_f_out, waveform_imd3_f(idx_test, 1), f_pass * 2e-6, 0, f_pass * 2e-6, fs * 1e-6);

disp("NMSE:  " + num2str(nmse, '%.2f') + " dB");
disp("ACEPR: " + num2str(acepr, '%.2f') + " dB");

% PSD plotting
[psd_in, f]  = utils.compute_PSD(waveform_imd3_f_out, fs);
[psd_out, ~] = utils.compute_PSD(waveform_imd3_f(idx_test, 1), fs);

figure
hold on
plot(f / 1e6, pow2db(psd_in / max(abs(psd_in))), Color = [0.0 0.0 0.0], LineWidth = 0.8, LineStyle = "-");
plot(f / 1e6, pow2db(psd_out / max(abs(psd_out))), Color = [1.0 0.0 0.0], LineWidth = 0.8, LineStyle = "-");

xlim([-fs / 1e6 / 2 fs / 1e6 / 2]);
xlabel("f, MHz");
ylim([-60.0 0.0]);
ylabel("PSD, dBW");

grid on
grid minor
title('PSD by Welch');
fontsize(14, "points");