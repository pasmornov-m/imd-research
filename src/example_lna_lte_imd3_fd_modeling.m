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

X_b     = zeros(length(idx_train), P, K, K);
basis_f = @(p, k, r) x_1 .^ (p + 1) .* conj(x_2) .^ p .* abs(x_1) .^ (2 * (k - r)) .* abs(x_2) .^ (2 * r);

for p = 1: P
    for k = 0: K - p
        for r = 0: k
            X_b(:, p, k + 1, r + 1) = fftshift(fft(basis_f(p, k, r)));
        end
    end
end

X_b = reshape(X_b, length(idx_train), []);
X   = zeros(length(idx_train), M, P * K * K);

for m = 0: M - 1
    for k = 1: size(X, 3)
        X(:, m + 1, k) = X_b(:, k).' .* exp(-1j * 2 * pi * m * (1: length(idx_train)) / length(idx_train));
    end
end

X = reshape(X, length(idx_train), []);

P_lna = lsqminnorm(X, fftshift(fft(waveform_imd3_f(idx_train, 1))), RegularizationFactor = 0.0);

waveform_imd3_fd_out = X * P_lna;

% Final metrics
nmse  = utils.compute_NMSE(ifft(ifftshift(waveform_imd3_fd_out)), waveform_imd3_f(idx_train, 1));
acepr = utils.compute_ACEPR(ifft(ifftshift(waveform_imd3_fd_out)), waveform_imd3_f(idx_train, 1), f_pass * 2e-6, 0, f_pass * 2e-6, fs * 1e-6);

disp("NMSE:  " + num2str(nmse, '%.2f') + " dB");
disp("ACEPR: " + num2str(acepr, '%.2f') + " dB");