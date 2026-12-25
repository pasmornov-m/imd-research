clear all
clearvars
close all

%% 1. Experiment configuration

experimentNumber = 6;

rawFileNumbers = [1, 2, 5, 6, 9, 10];
bandwidthTable = [5, 5, 10, 10, 20, 20];
delayTable = [27, 22, 40, 45, 0, 0];

bandwidthKeys = {5, 10, 20};
fc1Values = [40, 42.5, 47.5];
fc2Values = [110, 107.5, 102.5];

fc1Map = containers.Map(bandwidthKeys, fc1Values);
fc2Map = containers.Map(bandwidthKeys, fc2Values);

rawDataPath = "../data/";
processedDataPath = "../data/";

fs_Hz = 245.76e6;
fs_MHz = fs_Hz / 1e6;

bandwidth_MHz = bandwidthTable(experimentNumber);
rawFileNumber = rawFileNumbers(experimentNumber);
delaySamples = delayTable(experimentNumber);

fc1_MHz = fc1Map(bandwidth_MHz);
fc2_MHz = fc2Map(bandwidth_MHz);

rawFileName = sprintf("Data_%d__shift20M.mat", rawFileNumber);
rawFilePath = fullfile(rawDataPath, rawFileName);

fprintf("Experiment: %d\n", experimentNumber);
fprintf("Raw data file: %s\n", rawFileName);
fprintf("Bandwidth: %.1f MHz\n", bandwidth_MHz);

%% 2. Load raw signals

rawData = load(rawFilePath, "txa", "rxa", "nfa");

txa = rawData.txa;
rxa = rawData.rxa;
nfa = rawData.nfa;

%% 3. Raw signal filtering

passbandRaw_MHz = bandwidth_MHz;
stopbandRaw_MHz = passbandRaw_MHz + 1;

passbandRipple_dB = 0.01;
stopbandAttenuation_dB = 50;

rawFilter = utils.LPF( ...
    fs_MHz, ...
    passbandRaw_MHz, ...
    stopbandRaw_MHz, ...
    passbandRipple_dB, ...
    stopbandAttenuation_dB);

passbandIMD_MHz = 1.5 * bandwidth_MHz;
stopbandIMD_MHz = passbandIMD_MHz + 1;

imdFilter = utils.LPF( ...
    fs_MHz, ...
    passbandIMD_MHz, ...
    stopbandIMD_MHz, ...
    passbandRipple_dB, ...
    stopbandAttenuation_dB);

%% 4. INR estimation from raw signals

noisePower = mean(abs(nfa).^2);
receivedPower = mean(abs(rxa).^2);
signalPower = receivedPower - noisePower;

INR_raw_dB = 10 * log10(signalPower / noisePower);

fprintf("\nRaw signal INR: %.3f dB\n", INR_raw_dB);

%% 5. Frequency conversion and signal extraction

x1 = utils.freq_convert( ...
    txa.', fs_MHz, -fc1_MHz, rawFilter);

x2 = utils.freq_convert( ...
    txa.', fs_MHz, -fc2_MHz, rawFilter);

yIMD = utils.freq_convert( ...
    rxa.', fs_MHz, -(2 * fc1_MHz - fc2_MHz), imdFilter);

noise = utils.freq_convert( ...
    nfa.', fs_MHz, -(2 * fc1_MHz - fc2_MHz), imdFilter);

%% 6. INR estimation in the IMD3 band

noisePower = mean(abs(noise).^2);
receivedPower = mean(abs(yIMD).^2);
signalPower = receivedPower - noisePower;

INR_IMD_dB = 10 * log10(signalPower / noisePower);

fprintf("IMD3 band INR: %.3f dB\n", INR_IMD_dB);

%% 7. Delay compensation

yIMD = yIMD(delaySamples + 1:end);

%% 8. Raw and processed signal spectra

Nfft = 8192;

figure(1);

[pxx, f] = pwelch(rxa, [], [], Nfft, fs_Hz, 'centered');
plot(f / 1e6, 10 * log10(pxx), DisplayName="Received signal");
hold on;

[pxx, f] = pwelch(nfa, [], [], Nfft, fs_Hz, 'centered');
plot(f / 1e6, 10 * log10(pxx), DisplayName="Noise");

[pxx, f] = pwelch(txa, [], [], Nfft, fs_Hz, 'centered');
plot(f / 1e6, 10 * log10(pxx), DisplayName="Transmitted signal");

hold off;
grid on;
xlabel("Frequency, MHz");
ylabel("PSD, dB");
legend();
title("Raw signal spectra");

figure(2);

[pxx, f] = pwelch(x1, [], [], Nfft, fs_Hz, 'centered');
plot(f / 1e6, 10 * log10(pxx));
hold on;

[pxx, f] = pwelch(x2, [], [], Nfft, fs_Hz, 'centered');
plot(f / 1e6, 10 * log10(pxx));

[pxx, f] = pwelch(yIMD, [], [], Nfft, fs_Hz, 'centered');
plot(f / 1e6, 10 * log10(pxx));

[pxx, f] = pwelch(noise, [], [], Nfft, fs_Hz, 'centered');
plot(f / 1e6, 10 * log10(pxx));

hold off;
grid on;
xlabel("Frequency, MHz");
ylabel("PSD, dB");
legend("x_1", "x_2", "IMD3", "Noise");
title("Processed signal spectra");

%% 9. Save processed experiment data

RX.x1 = x1(1:length(yIMD));
RX.x2 = x2(1:length(yIMD));
RX.y = yIMD;
RX.noise = noise;
RX.fs = fs_Hz;
RX.Nfft = Nfft;
RX.bw = bandwidth_MHz;

processedFileName = sprintf("Info_RX_%d.mat", experimentNumber);
processedFilePath = fullfile(processedDataPath, processedFileName);

save(processedFilePath, "RX", "-v7.3");

fprintf("\nProcessed data saved: %s\n", processedFilePath);

%% 10. Load processed experiment data

processedData = load(processedFilePath, "RX");
RX = processedData.RX;

%% 11. Signal preparation for model identification

frequencyOffset_MHz = 4 * RX.bw;

numSamples = 50000;

x1 = RX.x1(1:numSamples);
x2 = RX.x2(1:numSamples);
y = RX.y(1:numSamples);
noise = RX.noise(1:numSamples);

x1 = x1 / max(abs(x1));
x2 = x2 / max(abs(x2));

yMax = max(abs(y));

y = y / yMax;
noise = noise / yMax;

info.fs = RX.fs;

%% 12. Model filter configuration

modelPassband_MHz = frequencyOffset_MHz / 2;
modelStopband_MHz = modelPassband_MHz + 1;

modelPassbandRipple_dB = 0.01;
modelStopbandAttenuation_dB = 60;

modelFilter = utils.LPF( ...
    fs_MHz, ...
    modelPassband_MHz, ...
    modelStopband_MHz, ...
    modelPassbandRipple_dB, ...
    modelStopbandAttenuation_dB);

%% 13. Volterra model configuration

P = 5;
M = 7;
K = 4;
L = M;

sw = 1;

identificationEnd = 30000;

% The original script evaluates only result index 6.
maxResultIndex = 6;
resultIndices = 6:maxResultIndex;

numParameters = zeros(1, maxResultIndex);
ACEPR = zeros(1, maxResultIndex);
NMSE_IMD = zeros(1, maxResultIndex);

%% 14. Signal filtering for model identification

yFiltered = utils.freq_convert(y, fs_MHz, 0, modelFilter);

%% 15. Model identification and evaluation

for resultIndex = resultIndices

    % Volterra model identification
    A3 = models.Volterra_ident_IMD3( ...
        P, M, K, L, ...
        x1(1000:identificationEnd), ...
        x2(1000:identificationEnd), ...
        yFiltered(1000:identificationEnd-100), ...
        sw);

    numParameters(resultIndex) = size(A3, 1);

    fprintf("\nNumber of model parameters: %d\n", ...
        numParameters(resultIndex));

    % Model output calculation
    yModel = models.Volterra_varif_IMD3( ...
        P, M, K, L, x1, x2, A3, sw).';

    % Output signal filtering
    y_IMD = yFiltered;

    yModel_IMD = utils.freq_convert( ...
        yModel, fs_MHz, 0, modelFilter);

    %% 15.1. Model performance evaluation

    evaluationStart = 1000;
    evaluationEnd = numSamples - 100;

    currentACEPR = utils.compute_ACEPR( ...
        y_IMD(evaluationStart:evaluationEnd), ...
        yModel_IMD(evaluationStart:evaluationEnd), ...
        modelPassband_MHz, 0, modelPassband_MHz, fs_MHz);

    ACEPR(resultIndex) = currentACEPR;

    fprintf("ACEPR: %.4f dB\n", currentACEPR);

    currentNMSE = utils.compute_NMSE( ...
        y_IMD(evaluationStart:evaluationEnd), ...
        yModel_IMD(evaluationStart:evaluationEnd));

    NMSE_IMD(resultIndex) = currentNMSE;

    fprintf("NMSE: %.4f dB\n", currentNMSE);

end

%% 16. Model output visualization

figure(5);

utils.plot_waveform(y_IMD(1000:numSamples-100), info);
hold on;
utils.plot_waveform(yModel_IMD(1000:numSamples-100), info);

% legend("Measured IMD3", "Modeled IMD3");
title("IMD3 model output");

%% 17. Residual signal analysis

residual = y(1000:end-100) - yModel_IMD(1000:end);

figure(77);

utils.plot_waveform(y(1000:end-100), info);
hold on;
utils.plot_waveform(residual, info);
utils.plot_waveform(noise(1000:end-100), info);

% legend("Measured signal", "Residual", "Noise");
title("Residual signal analysis");

%% 18. Noise and residual power

noisePower_dB = 10 * log10( ...
    mean(abs(noise(1000:end-100)).^2));

residualPower_dB = 10 * log10( ...
    mean(abs(residual).^2));

fprintf("\nNoise power: %.3f dB\n", noisePower_dB);
fprintf("Residual power: %.3f dB\n", residualPower_dB);

fprintf("\nExperiment %d processing completed.\n", experimentNumber);
