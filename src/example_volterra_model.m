
clc;
close all;

%% 1. Load experiment data

basePath = "../data/";
experimentNumber = 4;

load(fullfile(basePath, sprintf("Info_RX_%d.mat", experimentNumber)), "RX");

%% 2. Signal preparation

bw1_MHz = RX.bw;
bw2_MHz = RX.bw;

frequencyOffset_MHz = 4 * bw1_MHz;

numSamples = 100000;

x1 = RX.x1(1:numSamples);
x2 = RX.x2(1:numSamples);
y = RX.y(1:numSamples);
noise = RX.noise(1:numSamples);

x1 = x1 / max(abs(x1));
x2 = x2 / max(abs(x2));

yMax = max(abs(y));
y = y / yMax;
noise = noise / yMax;

fs_MHz = RX.fs / 1e6;
Nfft = RX.Nfft;

info.fs = RX.fs;
numSymbols = fix(length(x1) / Nfft);

% figure(1)
% utils.plot_waveform(waveform, info);
% figure(2)
% utils.plot_waveform(y, info);

%% 3. IMD model configuration

passband_MHz = frequencyOffset_MHz / 2;
stopband_MHz = passband_MHz + 1;

passbandRipple_dB = 0.01;
stopbandAttenuation_dB = 60;

Hdf = utils.LPF(fs_MHz, passband_MHz, stopband_MHz, passbandRipple_dB, stopbandAttenuation_dB);

%% 4. Volterra model identification

P = 5;
M = 7;
K = 4;
L = M;
sw = 1;

identificationEnd = 30000;
max_type_number = 6;

yFiltered = utils.freq_convert(y, fs_MHz, 0, Hdf);

numParameters = zeros(max_type_number);
ACEPR = zeros(max_type_number);
NMSE_IMD = zeros(max_type_number);

for modelType = 6:max_type_number

    A3 = models.Volterra_ident_IMD3( ...
        P, M, K, L, ...
        x1(1000:identificationEnd), ...
        x2(1000:identificationEnd), ...
        yFiltered(1000:identificationEnd-100), ...
        sw);

    num_params = size(A3, 1);
    numParameters(modelType) = num_params;
    disp("num params: " + num2str(num_params))

    yModel = models.Volterra_varif_IMD3(P, M, K, L, x1, x2, A3, sw).';

    yModel_IMD = yModel;

    %% 5. Output signal filtering

    passband_MHz = frequencyOffset_MHz / 2;
    stopband_MHz = passband_MHz + 1;

    passbandRipple_dB = 0.01;
    stopbandAttenuation_dB = 60;

    Hd = utils.LPF(fs_MHz, passband_MHz, stopband_MHz, passbandRipple_dB, stopbandAttenuation_dB);

    y_IMD = utils.freq_convert(y, fs_MHz, 0, Hd);
    yModel_IMD = utils.freq_convert(yModel_IMD, fs_MHz, 0, Hd);

    %% 6. Model performance evaluation

    evaluationStart = 1000;
    evaluationEnd = numSamples - 100;

    current_acepr = utils.compute_ACEPR( ...
        y_IMD(evaluationStart:evaluationEnd), ...
        yModel_IMD(evaluationStart:evaluationEnd), ...
        passband_MHz, 0, passband_MHz, fs_MHz);

    ACEPR(modelType) = current_acepr;
    disp("ACEPR: " + num2str(current_acepr))

    current_nmse = utils.compute_NMSE( ...
        y_IMD(evaluationStart:evaluationEnd), ...
        yModel_IMD(evaluationStart:evaluationEnd));

    NMSE_IMD(modelType) = current_nmse;
    disp("NMSE: " + num2str(current_nmse))

end

%% 7. Signal visualization

info.fs = fs_MHz * 1e6;

figure(5);

utils.plot_waveform(y_IMD(1000:numSamples-100), info);
hold on;
utils.plot_waveform(yModel_IMD(1000:numSamples-100), info);

%% 8. Residual signal analysis

residual = y(1000:end-100) - yModel_IMD(1000:end);

figure(77);

utils.plot_waveform(y(1000:end-100), info);
hold on;
utils.plot_waveform(residual, info);
utils.plot_waveform(noise(1000:end-100), info);

% legend('Y', 'Residual', 'Noise');

%% 9. Noise and residual power

noisePower_dB = 10 * log10(mean(abs(noise(1000:end-100)).^2));
residualPower_dB = 10 * log10(mean(abs(residual).^2));

% NN1 = 10000;
% NN2 = 30000;
%
% figure(6);
% plot(real(y_IMD), 'k');
% grid on;
% hold on;
% plot(real(yModel_IMD), 'r');
% xlim([NN1 NN2]);
%
% figure(7);
% plot(imag(y_IMD), 'k');
% grid on;
% hold on;
% plot(imag(yModel_IMD), 'r');
% xlim([NN1 NN2]);
