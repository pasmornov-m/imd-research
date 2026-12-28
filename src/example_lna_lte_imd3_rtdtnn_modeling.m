%% RTDTNN behavioral modeling for dual-band LNA IMD3
% -------------------------------------------------------------------------
% Adaptation of:
% L. Silva et al., "Transformer Neural Network-Based Behavioral Modeling
% and Predistortion for Wideband Power Amplifiers," 2025.
%
% Original RTDTNN is a sequence-to-one model:
%   input  : M+1 consecutive time samples, ending at n
%   output : I/Q prediction for the final sample y(n)
%
% This implementation adapts the input features to the user's dual-band
% IMD3 problem and preserves the data processing/training conventions of
% the supplied Mamba experiment.
%
% Required project dependencies:
%   utils.load_data_from_file
%   utils.compute_PSD
%   utils.measure_inr                 (only if data.noise is available)
%   +models/RTDTNNEncoderLayer.m
%   +models/RTDTNNOutputHeadLayer.m
%
% The custom layers use dlarray operations and automatic differentiation.
% This is a MATLAB reference implementation, not a fused attention kernel.
% -------------------------------------------------------------------------

clear;
clearvars;
close all;
clc;

rng(42);
t = tic;

%% 1. Load dataset

% filename = "lna_lte_data_20_40";
% filename = "lna_lte_data_5_20";
% filename = "lna_lte_data_10_80_2level_m8";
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

%% 2. RTDTNN configuration

cfg.modelType = "rtdtnn";

% RTDTNN input window. The paper uses M=5 (six time positions).
% Start with M=60 as a larger-memory experiment. For a strict comparison
% with a specific TCN, set M = receptiveFieldTCN - 1. Also test M=5,
% 16, 32 and 60 to study the effect of the available history.
cfg.memoryDepth = 60;
cfg.sequenceLength = cfg.memoryDepth + 1;

% Transformer encoder
cfg.transformerModelDim = 2;
cfg.transformerNumHeads = 2;
cfg.transformerFFDim = 2;
cfg.transformerFCNeurons = 2;

% The original paper uses a direct two-neuron output layer.
% Use "direct" for the paper-faithful RTDTNN baseline.
% Use "dynamicPolynomial" for the Mamba-compatible extension.
% "dynamicPolynomial" : extension compatible with the supplied Mamba
%                        experiment; predicts 7 complex coefficients and
%                        combines them with the current polynomial basis.
cfg.outputHead = "direct";
cfg.numPolynomialTerms = 7;

% The original RTDTNN augments I/Q with envelope-dependent terms.
% For the dual-band adaptation, add |x1|^1...|x1|^4 and
% |x2|^1...|x2|^4. Set false for exactly the same 18-channel feature
% matrix as the supplied Mamba script (architecture-only comparison).
cfg.includeEnvelopePowers = true;

% Temporal train / validation / test split
cfg.trainRatio = 0.70;
cfg.valRatio = 0.15;
cfg.testRatio = 0.15;

% Training
cfg.batchSize = 128;
cfg.maxEpochs = 10;
cfg.learnRate = 1e-3;
cfg.gradientThreshold = 1.0;
cfg.validationFrequency = 1;
cfg.patience = 15;

% Reduce LR after this many epochs without validation improvement.
cfg.lrPatience = 10;
cfg.lrFactor = 0.5;
cfg.minLearnRate = 1e-6;

cfg.useGPU = canUseGPU;

% Data region
N = 1e5;
idx_data = 1:N;
assert(N <= numel(waveform_1) && N <= numel(waveform_2), ...
    "N exceeds the available input signal length.");
assert(N <= numel(pa_output), ...
    "N exceeds the available output signal length.");

df = 2 * f_1_offset - f_2_offset;

%% 3. Extract IMD3 target

if use_shift_and_filter
    % Shift the measured output to baseband at the IMD3 frequency.
    waveform_imd3 = pa_output(:) .* ...
        exp(-1j * 2 * pi * (0:numel(pa_output)-1).' * df / fs);

    lpf = dsp.LowpassFilter( ...
        FilterType="FIR", ...
        PassbandFrequency=f_pass, ...
        StopbandFrequency=f_stop, ...
        SampleRate=fs, ...
        PassbandRipple=0.1, ...
        StopbandAttenuation=stopband_attenuation);

    dt = round(outputDelay(lpf) * fs);
    waveform_imd3_f_unaligned = lpf(waveform_imd3);
    waveform_imd3_f = waveform_imd3_f_unaligned(dt + 1:end);
else
    waveform_imd3 = pa_output(:);
    waveform_imd3_f = pa_output(:);
    waveform_imd3_f_unaligned = pa_output(:);
end

% Align all signals to the same usable length after filtering.
N = min([N, numel(waveform_1), numel(waveform_2), ...
    numel(waveform_imd3_f)]);
idx_data = 1:N;

if ~isnan(noise)
    [INR_IMD_dB, ~, ~] = ...
        utils.measure_inr(waveform_imd3_f_unaligned, noise);
    fprintf("\nIMD3 band INR: %.3f dB\n", INR_IMD_dB);
end

%% 4. Prepare complex input and target

x1 = waveform_1(idx_data);
x2 = waveform_2(idx_data);
y = waveform_imd3_f(idx_data);

x1 = x1(:);
x2 = x2(:);
y = y(:);

assert(numel(x1) == N && numel(x2) == N && numel(y) == N, ...
    "x1, x2 and y must have equal lengths.");
assert(all(isfinite(x1)) && all(isfinite(x2)) && all(isfinite(y)), ...
    "Signals contain NaN or Inf.");
assert(N > 1000, "Dataset is too short.");

%% 5. Generate dual-band physics-informed features

% Main third-order interaction.
z3 = x1.^2 .* conj(x2);

% Instantaneous powers.
p1 = abs(x1).^2;
p2 = abs(x2).^2;

% Seven complex polynomial basis terms, same ordering as the Mamba script.
z5_1 = z3 .* p1;
z5_2 = z3 .* p2;
z7_1 = z3 .* p1.^2;
z7_2 = z3 .* p1 .* p2;
z9_1 = z3 .* p1.^3;
z9_2 = z3 .* p2.^3;

polyBasis = [z3.'; z5_1.'; z5_2.'; z7_1.'; ...
    z7_2.'; z9_1.'; z9_2.'];

% Feature rows are arranged in pairs [real(phi_k); imag(phi_k)].
Uparts = {
    real(x1).'
    imag(x1).'
    real(x2).'
    imag(x2).'
    };

if cfg.includeEnvelopePowers
    % RTDTNN-style envelope augmentation for both input bands.
    a1 = abs(x1);
    a2 = abs(x2);
    for p = 1:4
        Uparts{end+1,1} = a1.'.^p; %#ok<SAGROW>
    end
    for p = 1:4
        Uparts{end+1,1} = a2.'.^p; %#ok<SAGROW>
    end
end

for k = 1:size(polyBasis, 1)
    Uparts{end+1,1} = real(polyBasis(k,:)); %#ok<SAGROW>
    Uparts{end+1,1} = imag(polyBasis(k,:)); %#ok<SAGROW>
end

U = vertcat(Uparts{:});
Y = [real(y).'; imag(y).'];

U = single(U);
Y = single(Y);

numInputFeatures = size(U, 1);
basisStartChannel = 5 + 8 * double(cfg.includeEnvelopePowers);

if cfg.outputHead == "dynamicPolynomial"
    expectedNumFeatures = basisStartChannel + 2 * cfg.numPolynomialTerms - 1;
    assert(numInputFeatures == expectedNumFeatures, ...
        "Unexpected feature count for dynamicPolynomial head.");
    assert(cfg.numPolynomialTerms == 7, ...
        "The current dynamic polynomial head expects seven complex terms.");
end

fprintf("\nRTDTNN input features: %d\n", numInputFeatures);
fprintf("RTDTNN input window: %d samples (memoryDepth=%d)\n", ...
    cfg.memoryDepth + 1, cfg.memoryDepth);

%% 6. Temporal train / validation / test split

nTrain = floor(N * cfg.trainRatio);
nVal = floor(N * cfg.valRatio);
nTest = N - nTrain - nVal;

trainIdx = 1:nTrain;
valIdx = (nTrain + 1):(nTrain + nVal);
testIdx = (nTrain + nVal + 1):N;

fprintf("\nDataset split:\n");
fprintf("Train:      %d samples\n", numel(trainIdx));
fprintf("Validation: %d samples\n", numel(valIdx));
fprintf("Test:       %d samples\n", numel(testIdx));

assert(nTrain > cfg.memoryDepth + cfg.batchSize, ...
    "Training region is too short for the selected memory depth.");
assert(nVal > cfg.memoryDepth && nTest > cfg.memoryDepth, ...
    "Validation and test regions must exceed memoryDepth.");

%% 7. Normalize features using TRAIN data only

% Do not subtract means: preserve the zero reference of I/Q and complex
% polynomial features. I/Q pairs share one scale; each complex basis pair
% also shares one scale.

x1Scale = sqrt(mean(abs(x1(trainIdx)).^2));
x2Scale = sqrt(mean(abs(x2(trainIdx)).^2));

polyScales = zeros(1, size(polyBasis, 1));
for k = 1:size(polyBasis, 1)
    polyScales(k) = sqrt(mean(abs(polyBasis(k, trainIdx)).^2));
end

scales = [x1Scale; x1Scale; x2Scale; x2Scale];

if cfg.includeEnvelopePowers
    a1 = abs(x1);
    a2 = abs(x2);
    for p = 1:4
        v = a1.^p;
        scales(end+1,1) = sqrt(mean(v(trainIdx).^2)); %#ok<SAGROW>
    end
    for p = 1:4
        v = a2.^p;
        scales(end+1,1) = sqrt(mean(v(trainIdx).^2)); %#ok<SAGROW>
    end
end

for k = 1:numel(polyScales)
    scales(end+1,1) = polyScales(k); %#ok<SAGROW>
    scales(end+1,1) = polyScales(k); %#ok<SAGROW>
end

scales = max(single(scales), eps("single"));
yScale = max(single(sqrt(mean(abs(y(trainIdx)).^2))), eps("single"));

Un = U ./ scales;
Yn = Y ./ yScale;

%% 8. Initialize RTDTNN

net = createRTDTNNSequenceModel( ...
    numInputFeatures, basisStartChannel, cfg);

% Small forward-pass smoke test before the training loop.
smokeInput = dlarray(zeros(numInputFeatures, 2, cfg.memoryDepth + 1, ...
    "single"), "CBT");
smokeOutput = forward(net, smokeInput);
assert(size(smokeOutput,1) == 2 && size(smokeOutput,2) == 2 && ...
       size(smokeOutput,3) == 1, ...
    "RTDTNN smoke test failed: unexpected output dimensions %s.", ...
    mat2str(size(smokeOutput)));
clear smokeInput smokeOutput;

numParams = 0;
for i = 1:height(net.Learnables)
    numParams = numParams + numel(net.Learnables.Value{i});
end
fprintf("\nTrainable parameters: %d\n", numParams);
fprintf("Network initialized.\n");
disp(net);

%% 9. Configure training

trainTargetIdx = (cfg.memoryDepth + 1):nTrain;
numIterationsPerEpoch = ceil(numel(trainTargetIdx) / cfg.batchSize);

trailingAvg = [];
trailingAvgSq = [];
iteration = 0;

bestValLoss = inf;
bestEpoch = 0;
bestNet = net;
epochsWithoutImprovement = 0;
epochsWithoutLrImprovement = 0;
lrBestValLoss = inf;

history.trainLoss = nan(cfg.maxEpochs, 1);
history.valLoss = nan(cfg.maxEpochs, 1);
history.learnRate = nan(cfg.maxEpochs, 1);

%% 10. RTDTNN training loop

fprintf("\nStarting RTDTNN training...\n");

for epoch = 1:cfg.maxEpochs
    epochTimer = tic;
    epochLoss = zeros(numIterationsPerEpoch, 1);

    % Shuffle target positions. Every target n is paired with the window
    % U(:, n-memoryDepth:n). All samples in the window are <= n.
    shuffledTargets = trainTargetIdx(randperm(numel(trainTargetIdx)));

    for batch = 1:numIterationsPerEpoch
        iteration = iteration + 1;

        first = (batch - 1) * cfg.batchSize + 1;
        last = min(batch * cfg.batchSize, numel(shuffledTargets));
        targetBatch = shuffledTargets(first:last);

        [XBatch, YBatch] = makeWindowBatch( ...
            Un, Yn, targetBatch, cfg.memoryDepth);

        % XBatch: [features, time, batch] -> CBT = [features,batch,time].
        dlX = dlarray(permute(XBatch, [1 3 2]), "CBT");
        dlY = dlarray(YBatch, "CBT");

        if cfg.useGPU
            dlX = gpuArray(dlX);
            dlY = gpuArray(dlY);
        end

        [loss, gradients] = dlfeval(@modelGradients, net, dlX, dlY);

        % Global-norm gradient clipping.
        gradNormSquared = dlarray(single(0));
        for k = 1:numel(gradients.Value)
            gradNormSquared = gradNormSquared + ...
                sum(gradients.Value{k}.^2, "all");
        end
        gradNorm = sqrt(gradNormSquared);
        clipScale = min(1, cfg.gradientThreshold / (gradNorm + 1e-8));
        gradients = dlupdate(@(g) g .* clipScale, gradients);

        [net, trailingAvg, trailingAvgSq] = adamupdate( ...
            net, gradients, trailingAvg, trailingAvgSq, ...
            iteration, cfg.learnRate);

        epochLoss(batch) = double(gather(extractdata(loss)));
    end

    history.trainLoss(epoch) = mean(epochLoss);

    %% Validation
    if mod(epoch, cfg.validationFrequency) == 0
        [YValPredNorm, YValTrueNorm] = predictWindowRegion( ...
            net, Un, Yn, valIdx, cfg.memoryDepth, ...
            cfg.batchSize, cfg.useGPU);

        valLoss = mean((YValPredNorm - YValTrueNorm).^2, "all");
        history.valLoss(epoch) = valLoss;

        if valLoss < bestValLoss
            bestValLoss = valLoss;
            bestEpoch = epoch;
            bestNet = net;
            epochsWithoutImprovement = 0;
        else
            epochsWithoutImprovement = epochsWithoutImprovement + 1;
        end

        % Learning-rate scheduler, following the paper's plateau strategy.
        if valLoss < lrBestValLoss
            lrBestValLoss = valLoss;
            epochsWithoutLrImprovement = 0;
        else
            epochsWithoutLrImprovement = epochsWithoutLrImprovement + 1;
        end

        if epochsWithoutLrImprovement >= cfg.lrPatience
            newLearnRate = max(cfg.minLearnRate, ...
                cfg.learnRate * cfg.lrFactor);
            if newLearnRate < cfg.learnRate
                cfg.learnRate = newLearnRate;
                fprintf("Learning rate reduced to %.3e\n", cfg.learnRate);
            end
            epochsWithoutLrImprovement = 0;
        end

        stopTraining = epochsWithoutImprovement >= cfg.patience;
    else
        valLoss = nan;
        stopTraining = false;
    end

    history.learnRate(epoch) = cfg.learnRate;
    elapsedEpoch = toc(epochTimer);

    if ~isnan(valLoss)
        fprintf("Epoch %3d/%3d | Train loss: %.6e | Val loss: %.6e | LR: %.3e | time: %.2fs\n", ...
            epoch, cfg.maxEpochs, history.trainLoss(epoch), ...
            valLoss, cfg.learnRate, elapsedEpoch);
    else
        fprintf("Epoch %3d/%3d | Train loss: %.6e | LR: %.3e | time: %.2fs\n", ...
            epoch, cfg.maxEpochs, history.trainLoss(epoch), ...
            cfg.learnRate, elapsedEpoch);
    end

    if stopTraining
        fprintf("Early stopping at epoch %d.\n", epoch);
        break;
    end
end

%% 11. Restore best model

net = bestNet;
fprintf("\nTraining completed.\n");
fprintf("Best epoch: %d\n", bestEpoch);
fprintf("Best validation loss: %.6e\n", bestValLoss);

%% 12. Test inference

[YTestPredNorm, YTestTrueNorm] = predictWindowRegion( ...
    net, Un, Yn, testIdx, cfg.memoryDepth, ...
    cfg.batchSize, cfg.useGPU);

YTestPred = YTestPredNorm * double(yScale);
YTestTrue = YTestTrueNorm * double(yScale);

yTestPred = complex(YTestPred(1,:), YTestPred(2,:));
yTestTrue = complex(YTestTrue(1,:), YTestTrue(2,:));

%% 13. Test metrics

residual_signal = yTestTrue - yTestPred;
metrics = calculateMetrics(yTestTrue, yTestPred);

fprintf("\n========== TEST METRICS ==========\n");
fprintf("NMSE:         %.4f dB\n", metrics.NMSE_dB);
fprintf("EVM:          %.4f %%\n", metrics.EVM_percent);
fprintf("Complex RMSE: %.6e\n", metrics.RMSE);
fprintf("Magnitude RMSE: %.6e\n", metrics.MagnitudeRMSE);
fprintf("Correlation:  %.6f\n", metrics.Correlation);

if ~isnan(noise)
    [residual_inr_db, residualPower_db, noisePower_db] = ...
        utils.measure_inr(residual_signal, noise); %#ok<ASGLU>
    fprintf("Noise power: %.3f dB\n", noisePower_db);
    fprintf("Residual power: %.3f dB\n", residualPower_db);
    fprintf("Residual power - Noise power: %.3f dB\n", ...
        residualPower_db - noisePower_db);
end
fprintf("==================================\n");

%% 14. Training history

figure("Name", "RTDTNN Training History");
semilogy(history.trainLoss, "LineWidth", 1.5);
hold on;
semilogy(history.valLoss, "LineWidth", 1.5);
grid on;
xlabel("Epoch");
ylabel("Normalized MSE");
legend("Train", "Validation");
title("RTDTNN Training History");

%% 15. Time-domain comparison

figure("Name", "RTDTNN IMD3 Time Domain");
numPlot = min(1000, numel(yTestTrue));

subplot(2,1,1);
plot(real(yTestTrue(1:numPlot)), "LineWidth", 1);
hold on;
plot(real(yTestPred(1:numPlot)), "--", "LineWidth", 1);
grid on;
xlabel("Sample");
ylabel("Amplitude");
legend("Reference", "Prediction");
title("Real component");

subplot(2,1,2);
plot(imag(yTestTrue(1:numPlot)), "LineWidth", 1);
hold on;
plot(imag(yTestPred(1:numPlot)), "--", "LineWidth", 1);
grid on;
xlabel("Sample");
ylabel("Amplitude");
legend("Reference", "Prediction");
title("Imaginary component");

%% 16. Error signal

figure("Name", "RTDTNN Test Error");
subplot(2,1,1);
plot(abs(yTestTrue));
hold on;
plot(abs(yTestPred), "--");
grid on;
xlabel("Test sample");
ylabel("Magnitude");
legend("Reference", "Prediction");

subplot(2,1,2);
plot(abs(residual_signal));
grid on;
xlabel("Test sample");
ylabel("|Error|");

%% 17. PSD comparison

numPsd = min(10000, numel(yTestTrue));
[psdMeasured, fPsd] = utils.compute_PSD( ...
    waveform_imd3(testIdx(1:numPsd)), fs, numPsd);
[psdTarget, ~] = utils.compute_PSD(yTestTrue(1:numPsd), fs, numPsd);
[psdPredicted, ~] = utils.compute_PSD(yTestPred(1:numPsd), fs, numPsd);
[psdInput1, ~] = utils.compute_PSD(waveform_1(testIdx(1:numPsd)), fs, numPsd);
[psdInput2, ~] = utils.compute_PSD(waveform_2(testIdx(1:numPsd)), fs, numPsd);

figure("Name", "RTDTNN PSD Comparison");
hold on;
plot(fPsd/1e6, pow2db(psdMeasured/max(abs(psdMeasured))), ...
    "DisplayName", "Measured IMD3");
plot(fPsd/1e6, pow2db(psdPredicted/max(abs(psdPredicted))), ...
    "DisplayName", "Predicted IMD3");
plot(fPsd/1e6, pow2db(psdTarget/max(abs(psdTarget))), ...
    "DisplayName", "Target signal");
plot(fPsd/1e6, pow2db(psdInput1/max(abs(psdInput1))), ...
    "DisplayName", "Input signal 1");
plot(fPsd/1e6, pow2db(psdInput2/max(abs(psdInput2))), ...
    "DisplayName", "Input signal 2");
xlim([-fs/2 fs/2]/1e6);
ylim([-80 0]);
xlabel("Frequency, MHz");
ylabel("Normalized PSD, dB");
grid on;
grid minor;
title("PSD: " + filename, "Interpreter", "none");
legend("Location", "southwest");

%% 18. Save model and experiment metadata

experiment.net = net;
experiment.cfg = cfg;
experiment.modelType = "RTDTNN_DualBand_SequenceToOne";
experiment.outputHead = cfg.outputHead;
experiment.scales = scales;
experiment.yScale = yScale;
experiment.basisStartChannel = basisStartChannel;
experiment.history = history;
experiment.metrics = metrics;
experiment.bestEpoch = bestEpoch;
experiment.numParams = numParams;
experiment.memoryDepth = cfg.memoryDepth;
experiment.featureCount = numInputFeatures;

modelFile = "rtdtnn_imd3_experiment_" + cfg.outputHead + ".mat";
save(modelFile, "experiment", "-v7.3");
fprintf("\nModel saved to %s\n", modelFile);

fprintf("Total execution time: %.2f seconds\n", toc(t));

%% ========================================================================
% LOCAL FUNCTIONS
% ========================================================================

function net = createRTDTNNSequenceModel(numInputFeatures, basisStartChannel, cfg)

    assert(mod(cfg.transformerModelDim, cfg.transformerNumHeads) == 0, ...
        "transformerModelDim must be divisible by transformerNumHeads.");
    assert(cfg.memoryDepth >= 1, "memoryDepth must be positive.");

    inputLayer = sequenceInputLayer(numInputFeatures, ...
        Normalization="none", Name="input");

    encoderLayer = models.RTDTNNEncoderLayer( ...
        numInputFeatures, ...
        cfg.transformerModelDim, ...
        cfg.transformerNumHeads, ...
        cfg.memoryDepth + 1, ...
        cfg.transformerFFDim, ...
        "rtdtnn_encoder");

    outputHead = models.RTDTNNOutputHeadLayer( ...
        cfg.transformerModelDim, ...
        cfg.memoryDepth + 1, ...
        cfg.transformerFCNeurons, ...
        cfg.outputHead, ...
        cfg.numPolynomialTerms, ...
        basisStartChannel, ...
        "rtdtnn_output_head");

    lgraph = layerGraph(inputLayer);
    lgraph = addLayers(lgraph, encoderLayer);
    lgraph = addLayers(lgraph, outputHead);

    lgraph = connectLayers(lgraph, "input", "rtdtnn_encoder");
    lgraph = connectLayers(lgraph, ...
        "rtdtnn_encoder", "rtdtnn_output_head/in1");
    lgraph = connectLayers(lgraph, ...
        "input", "rtdtnn_output_head/in2");

    % Создаём сеть без автоматической инициализации
    net = dlnetwork(lgraph, Initialize=false);

    % Инициализируем на входе с реальной длиной последовательности
    dlXInit = dlarray( ...
        zeros(numInputFeatures, 1, cfg.sequenceLength, 'single'), ...
        "CBT");

    net = initialize(net, dlXInit);

end


function [XBatch, YBatch] = makeWindowBatch(X, Y, targetIndices, memoryDepth)

    batchSize = numel(targetIndices);
    sequenceLength = memoryDepth + 1;
    numFeatures = size(X, 1);

    XBatch = zeros(numFeatures, sequenceLength, batchSize, "single");
    YBatch = zeros(size(Y, 1), batchSize, 1, "single");

    for b = 1:batchSize
        n = targetIndices(b);
        inputIdx = (n - memoryDepth):n;
        XBatch(:,:,b) = X(:, inputIdx);
        YBatch(:,b,1) = Y(:,n);
    end
end


function [loss, gradients] = modelGradients(net, dlX, dlY)

    dlYPred = forward(net, dlX);
    assert(isequal(size(dlYPred), size(dlY)), ...
        "Output/target size mismatch: prediction=%s, target=%s", ...
        mat2str(size(dlYPred)), mat2str(size(dlY)));

    loss = mean((dlYPred - dlY).^2, "all");
    gradients = dlgradient(loss, net.Learnables);
end


function [YPred, YTrue] = predictWindowRegion( ...
    net, X, Y, targetIndices, memoryDepth, batchSize, useGPU)

    numSamples = numel(targetIndices);
    YPred = zeros(size(Y,1), numSamples, "double");
    YTrue = double(Y(:, targetIndices));

    first = 1;
    while first <= numSamples
        last = min(first + batchSize - 1, numSamples);
        batchTargets = targetIndices(first:last);

        [XBatch, ~] = makeWindowBatch( ...
            X, Y, batchTargets, memoryDepth);

        dlX = dlarray(permute(XBatch, [1 3 2]), "CBT");
        if useGPU
            dlX = gpuArray(dlX);
        end

        dlYPred = predict(net, dlX);
        pred = double(gather(extractdata(dlYPred)));
        pred = reshape(pred, [2, numel(batchTargets)]);
        YPred(:, first:last) = pred;

        first = last + 1;
    end
end


function metrics = calculateMetrics(yTrue, yPred)

    yTrue = double(yTrue(:));
    yPred = double(yPred(:));
    assert(numel(yTrue) == numel(yPred), ...
        "Dimension mismatch between reference and prediction.");

    errorSignal = yTrue - yPred;
    signalPower = sum(abs(yTrue).^2);
    errorPower = sum(abs(errorSignal).^2);

    metrics.NMSE_dB = 10 * log10(errorPower / max(signalPower, eps));
    metrics.EVM_percent = 100 * sqrt(errorPower / max(signalPower, eps));
    metrics.RMSE = sqrt(mean(abs(errorSignal).^2));
    metrics.MagnitudeRMSE = sqrt(mean((abs(yTrue) - abs(yPred)).^2));

    denominator = sqrt(sum(abs(yTrue).^2) * sum(abs(yPred).^2));
    metrics.Correlation = ...
        abs(sum(conj(yTrue) .* yPred)) / max(denominator, eps);
end
