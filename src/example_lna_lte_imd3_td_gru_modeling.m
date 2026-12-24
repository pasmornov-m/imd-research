clear;
clearvars;
close all;

rng(42);
t = tic;

%% 1. Dataset configuration

base_path = "../data/";

% filename = "lna_lte_data_20_40";  % Dataset filename
% filename = "lna_lte_data_5_20";  % Dataset filename
% filename = "lna_lte_data_10_80_2level_m8";  % Dataset filename
% filename = "lna_lte_data_12_77_2level_m8";
% filename = "lna_lte_data_17_72_2level_m8";
% filename = "lna_huawei_data_40_110_5bw";
filename = "Info_RX_1";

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
    case "Info_RX_1"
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
        load(base_path + filename + ".mat", values{:});
        % pa_output = RX.noise(:);
        pa_output = RX.y(:);
        waveform_1 = RX.x1(:);
        waveform_2 = RX.x2(:);
    otherwise
        error("Unknown filename");
end

%% 2. Model and training configuration

max_params = 700;


cfg.kpBranchDim = 2;
cfg.kpHistoryLength = 8;
cfg.kpFeatures = 4;
cfg.polyFeatures = 1;

% GRU replaces the complete TCN stack.
cfg.gruHiddenUnits = 8;

cfg.trainRatio = 0.70;
cfg.valRatio = 0.15;
cfg.testRatio = 0.15;

cfg.sequenceLength = 512;
% GRU is reset at the beginning of each training window. This prefix is
% processed to warm up its hidden state; loss is calculated after it.
cfg.contextLength = 128;

cfg.batchSize = 64;
cfg.maxEpochs = 50;
cfg.learnRate = 1e-3;
cfg.gradientThreshold = 1.0;
cfg.validationFrequency = 1;
cfg.patience = 10;
cfg.useGPU = canUseGPU;

%% 3. Extract the IMD3 target

N = 1e5;
df = 2*f_1_offset - f_2_offset;

pa_output = pa_output(:);
waveform_1 = waveform_1(:);
waveform_2 = waveform_2(:);

if use_shift_and_filter
    waveform_imd3 = pa_output .* ...
        exp(-1j*2*pi*(0:numel(pa_output)-1).' * df/fs);

    lpf = dsp.LowpassFilter( ...
        FilterType="FIR", ...
        PassbandFrequency=f_pass, ...
        StopbandFrequency=f_stop, ...
        SampleRate=fs, ...
        PassbandRipple=0.1, ...
        StopbandAttenuation=stopband_attenuation);

    delaySamples = round(outputDelay(lpf)*fs);
    waveform_imd3_f = lpf(waveform_imd3);
    waveform_imd3_f = waveform_imd3_f(delaySamples+1:end);
else
    waveform_imd3 = pa_output;
    waveform_imd3_f = pa_output;
end

% Align all signals to a common valid length. The target has been shortened
% by FIR delay compensation, so use the corresponding leading input samples.
N = min([N, numel(waveform_1), numel(waveform_2), ...
    numel(waveform_imd3_f)]);

x1 = waveform_1(1:N);
x2 = waveform_2(1:N);
y  = waveform_imd3_f(1:N);

assert(all(isfinite(x1)) && all(isfinite(x2)) && all(isfinite(y)), ...
    "Signals contain NaN or Inf.");
assert(N > 10*cfg.sequenceLength, "Dataset is too short.");

%% 4. Physics-informed input features

% Complex IMD3 interaction and higher-order envelope-weighted terms.
z3 = x1.^2 .* conj(x2);

p1 = abs(x1).^2;
p2 = abs(x2).^2;

z5_1 = z3 .* p1;
z5_2 = z3 .* p2;

z7_1 = z3 .* p1.^2;
z7_2 = z3 .* p1 .* p2;

z3p13 = z3 .* p1.^3;
z3p23 = z3 .* p2.^3;

% 4 raw I/Q channels
% 14 polynomial channels
% 2 amplitude-conditioning channels

U = [
    real(x1).';
    imag(x1).';
    real(x2).';
    imag(x2).';

    real(z3).';
    imag(z3).';

    real(z5_1).';
    imag(z5_1).';

    real(z5_2).';
    imag(z5_2).';

    real(z7_1).';
    imag(z7_1).';

    real(z7_2).';
    imag(z7_2).';

    real(z3p13).';
    imag(z3p13).';

    real(z3p23).';
    imag(z3p23).';

    % AC-GRU conditioning features
    p1.';
    p2.'
];

Y = [
    real(y).';
    imag(y).'
];

U = single(U);
Y = single(Y);

%% 5. Chronological train / validation / test split

nTrain = floor(N*cfg.trainRatio);
nVal = floor(N*cfg.valRatio);
nTest = N - nTrain - nVal;

trainIdx = 1:nTrain;
valIdx = nTrain + (1:nVal);
testIdx = nTrain + nVal + (1:nTest);

fprintf("\nDataset split:\n");
fprintf("Train:      %d samples\n", nTrain);
fprintf("Validation: %d samples\n", nVal);
fprintf("Test:       %d samples\n", nTest);

assert(nTrain > cfg.contextLength + cfg.sequenceLength);
assert(nVal > cfg.contextLength);
assert(nTest > cfg.contextLength);

numTrainStarts = nTrain - cfg.contextLength - cfg.sequenceLength + 1;
numIterationsPerEpoch = ceil(numTrainStarts/cfg.batchSize);

%% 6. Normalize using training data only

% Shared I/Q scale for each complex signal/feature.
scales = zeros(size(U,1),1,"single");

scales(1:2) = sqrt(mean(abs(x1(trainIdx)).^2));
scales(3:4) = sqrt(mean(abs(x2(trainIdx)).^2));

complexFeatures = {z3, z5_1, z5_2, z7_1, z7_2, z3p13, z3p23};
for k = 1:numel(complexFeatures)
    s = sqrt(mean(abs(complexFeatures{k}(trainIdx)).^2));
    rows = 2*k+3 : 2*k+4;
    scales(rows) = single(s);
end

scales(19) = single(mean(p1(trainIdx)));
scales(20) = single(mean(p2(trainIdx)));

scales = max(scales, eps("single"));

yScale = single(sqrt(mean(abs(y(trainIdx)).^2)));
yScale = max(yScale, eps("single"));

Un = U ./ scales;
Yn = Y ./ yScale;

%% 7. Create KP-3 + GRU network

net = createKP3ACGRU(size(Un,1),cfg);

numParams = sum(cellfun(@numel, net.Learnables.Value));
fprintf("\nTrainable parameters: %d\n", numParams);
if numParams > max_params
    error("Model has too many complex coefficients: %d (max %d)", numParams, max_params);
else
    disp("Model has complex coefficients: " + num2str(numParams, '%d'));
end

disp(net);

%% 8. Training setup

trailingAvg = [];
trailingAvgSq = [];

iteration = 0;
bestValLoss = inf;
bestEpoch = 0;
bestNet = net;
epochsWithoutImprovement = 0;

history.trainLoss = nan(cfg.maxEpochs,1);
history.valLoss = nan(cfg.maxEpochs,1);
history.learnRate = nan(cfg.maxEpochs,1);

fprintf("\nStarting KP-3 + GRU training...\n");

%% 9. Training loop

for epoch = 1:cfg.maxEpochs
    epochLoss = zeros(numIterationsPerEpoch,1);
    t_epoch = tic;

    for batch = 1:numIterationsPerEpoch
        iteration = iteration + 1;

        % Random target intervals from the training partition only.
        targetStarts = randi( ...
            [cfg.contextLength+1, nTrain-cfg.sequenceLength+1], ...
            cfg.batchSize,1);

        [XBatch,YBatch] = makeBatch( ...
            Un,Yn,targetStarts,cfg.contextLength,cfg.sequenceLength);

        % XBatch: [features,time,batch] -> dlarray CBT.
        % YBatch: [2,targetTime,batch] -> dlarray CBT.
        dlX = dlarray(permute(XBatch,[1 3 2]),"CBT");
        dlY = dlarray(permute(YBatch,[1 3 2]),"CBT");

        if cfg.useGPU
            dlX = gpuArray(dlX);
            dlY = gpuArray(dlY);
        end

        [loss,gradients] = dlfeval( ...
            @modelGradients,net,dlX,dlY,cfg.contextLength);

        gradients = dlupdate( ...
            @(g) max(min(g,cfg.gradientThreshold),-cfg.gradientThreshold), ...
            gradients);

        [net,trailingAvg,trailingAvgSq] = adamupdate( ...
            net,gradients,trailingAvg,trailingAvgSq, ...
            iteration,cfg.learnRate);

        epochLoss(batch) = double(gather(extractdata(loss)));
    end

    history.trainLoss(epoch) = mean(epochLoss);

    %% Validation: one chronological pass with preceding context
    valStart = valIdx(1);
    valEnd = valIdx(end);
    contextIdx = (valStart-cfg.contextLength):valEnd;

    XVal = reshape(Un(:,contextIdx),size(Un,1),1,[]);
    YVal = reshape(Yn(:,valIdx),2,1,[]);

    dlXVal = dlarray(single(XVal),"CBT");
    dlYVal = dlarray(single(YVal),"CBT");

    if cfg.useGPU
        dlXVal = gpuArray(dlXVal);
        dlYVal = gpuArray(dlYVal);
    end

    dlYPred = predict(net,dlXVal);
    dlYPred = dlYPred(:,:,cfg.contextLength+1:end);

    assert(isequal(size(dlYPred),size(dlYVal)), ...
        "Validation dimensions differ: prediction %s, target %s.", ...
        mat2str(size(dlYPred)),mat2str(size(dlYVal)));

    valLoss = mean((dlYPred-dlYVal).^2,"all");
    valLoss = double(gather(extractdata(valLoss)));
    history.valLoss(epoch) = valLoss;
    history.learnRate(epoch) = cfg.learnRate;

    if valLoss < bestValLoss
        bestValLoss = valLoss;
        bestEpoch = epoch;
        bestNet = net;
        epochsWithoutImprovement = 0;
    else
        epochsWithoutImprovement = epochsWithoutImprovement+1;
    end

    fprintf("Epoch %3d/%3d | Train loss %.6e | Val loss %.6e | LR %.2e | epoch duration: %.2f\n", ...
        epoch,cfg.maxEpochs,history.trainLoss(epoch),valLoss,cfg.learnRate, toc(t_epoch));

    if epochsWithoutImprovement >= cfg.patience
        fprintf("Early stopping at epoch %d.\n",epoch);
        break;
    end
end

%% 10. Restore best network and evaluate test partition

net = bestNet;

fprintf("\nTraining completed.\n");
fprintf("Best epoch: %d\n",bestEpoch);
fprintf("Best validation MSE: %.6e\n",bestValLoss);

YTestPredNorm = predictRegion( ...
    net,Un,testIdx(1),testIdx(end),cfg.contextLength,cfg.useGPU);

YTestPred = YTestPredNorm*yScale;

yTestPred = complex(double(YTestPred(1,:)),double(YTestPred(2,:)));
yTestTrue = y(testIdx).';

metrics = calculateMetrics(yTestTrue,yTestPred);

fprintf("\n========== TEST METRICS ==========\n");
fprintf("NMSE: %.4f dB\n",metrics.NMSE_dB);
fprintf("EVM:  %.4f %%\n",metrics.EVM_percent);
fprintf("==================================\n");

%% 11. Training history

figure("Name","KP-3 GRU Training History");
semilogy(history.trainLoss,"LineWidth",1.5);
hold on;
semilogy(history.valLoss,"LineWidth",1.5);
grid on;
xlabel("Epoch");
ylabel("MSE");
legend("Train","Validation");
title("KP-3 + GRU Training History");

%% 12. Time-domain comparison

numPlot = min(1000,numel(yTestTrue));

figure("Name","IMD3 Time Domain");
subplot(2,1,1);
plot(real(yTestTrue(1:numPlot)),"LineWidth",1);
hold on;
plot(real(yTestPred(1:numPlot)),"--","LineWidth",1);
grid on;
xlabel("Sample"); ylabel("Amplitude");
legend("Reference","Prediction");
title("Real component");

subplot(2,1,2);
plot(imag(yTestTrue(1:numPlot)),"LineWidth",1);
hold on;
plot(imag(yTestPred(1:numPlot)),"--","LineWidth",1);
grid on;
xlabel("Sample"); ylabel("Amplitude");
legend("Reference","Prediction");
title("Imaginary component");

%% 13. Error signal

errorTest = yTestTrue-yTestPred;

figure("Name","KP-3 GRU Test Error");
subplot(2,1,1);
plot(abs(yTestTrue)); hold on;
plot(abs(yTestPred),"--");
grid on;
xlabel("Sample"); ylabel("Magnitude");
legend("Reference","Prediction");

subplot(2,1,2);
plot(abs(errorTest));
grid on;
xlabel("Sample"); ylabel("|Error|");

%% 14. PSD comparison

numPsd = min(4096,numel(yTestTrue));
[psdTarget,f] = utils.compute_PSD(yTestTrue(1:numPsd),fs,numPsd);
[psdPred,~] = utils.compute_PSD(yTestPred(1:numPsd),fs,numPsd);

figure("Name","IMD3 PSD");
plot(f/1e6,pow2db(psdTarget/max(psdTarget)),"DisplayName","Target");
hold on;
plot(f/1e6,pow2db(psdPred/max(psdPred)),"DisplayName","KP-3 + GRU");
grid on; grid minor;
xlabel("Frequency, MHz"); ylabel("Normalized PSD, dB");
title("IMD3 PSD: " + filename,"Interpreter","none");
legend("Location","best");

%% 15. Save experiment

experiment.net = net;
experiment.cfg = cfg;
experiment.scales = scales;
experiment.yScale = yScale;
experiment.history = history;
experiment.metrics = metrics;
experiment.bestEpoch = bestEpoch;
experiment.numParams = numParams;
experiment.filename = filename;

save("kp3_gru_imd3_experiment.mat","experiment","-v7.3");
fprintf("\nModel saved to kp3_gru_imd3_experiment.mat\n");

elapsedTime = toc(t);
fprintf("Execution time: %.2f seconds\n",elapsedTime);

%% ========================================================================
% Local functions
% ========================================================================

function net = createKP3ACGRU(numInputFeatures,cfg)
% KP-3 + Polynomial + Amplitude-Conditioned GRU
%
% Input:
%   1:2    - x1 (I/Q)
%   3:4    - x2 (I/Q)
%   5:18   - polynomial features (Re/Im)
%   19:20  - amplitude-conditioning features (p1,p2)
%
% All data have layout [C,B,T].

    d = cfg.kpBranchDim;
    L = cfg.kpHistoryLength;

    assert(numInputFeatures == 20, ...
        "Expected 20 input channels.");

    assert(cfg.polyFeatures >= 1);

    %% Input

    inputLayer = sequenceInputLayer( ...
        numInputFeatures, ...
        Normalization="none", ...
        Name="input");

    lgraph = layerGraph(inputLayer);

    %% KP-3 branch 1

    branch1 = [
        functionLayer( ...
            @kp3ExtractX1, ...
            Formattable=true, ...
            Name="kp3_branch1_input")

        convolution1dLayer( ...
            L,2*d, ...
            Padding="causal", ...
            WeightsInitializer="glorot", ...
            BiasInitializer="zeros", ...
            Name="kp3_branch1_conv")

        tanhLayer(Name="kp3_branch1_activation")
    ];

    %% KP-3 branch 2

    branch2 = [
        functionLayer( ...
            @kp3ExtractX1, ...
            Formattable=true, ...
            Name="kp3_branch2_input")

        convolution1dLayer( ...
            L,2*d, ...
            Padding="causal", ...
            WeightsInitializer="glorot", ...
            BiasInitializer="zeros", ...
            Name="kp3_branch2_conv")

        tanhLayer(Name="kp3_branch2_activation")
    ];

    %% KP-3 branch 3

    branch3 = [
        functionLayer( ...
            @kp3ExtractX2Conj, ...
            Formattable=true, ...
            Name="kp3_branch3_input")

        convolution1dLayer( ...
            L,2*d, ...
            Padding="causal", ...
            WeightsInitializer="glorot", ...
            BiasInitializer="zeros", ...
            Name="kp3_branch3_conv")

        tanhLayer(Name="kp3_branch3_activation")
    ];

    lgraph = addLayers(lgraph,branch1);
    lgraph = addLayers(lgraph,branch2);
    lgraph = addLayers(lgraph,branch3);

    %% KP-3 complex Kronecker product

    lgraph = addLayers( ...
        lgraph, ...
        concatenationLayer(1,3,Name="kp3_concat"));

    lgraph = addLayers( ...
        lgraph, ...
        functionLayer( ...
            @kp3Kronecker, ...
            Formattable=true, ...
            Name="kp3_product"));

    kpCompression = [
        convolution1dLayer( ...
            1,cfg.kpFeatures, ...
            Padding="causal", ...
            WeightsInitializer="glorot", ...
            BiasInitializer="zeros", ...
            Name="kp3_compression")

        tanhLayer(Name="kp3_compression_activation")
    ];

    lgraph = addLayers(lgraph,kpCompression);

    %% Polynomial branch

    polyBranch = [
        functionLayer( ...
            @kp3ExtractPolynomial, ...
            Formattable=true, ...
            Name="poly_input")

        convolution1dLayer( ...
            1,cfg.polyFeatures, ...
            Padding="causal", ...
            WeightsInitializer="glorot", ...
            BiasInitializer="zeros", ...
            Name="poly_projection")

        tanhLayer(Name="poly_activation")
    ];

    lgraph = addLayers(lgraph,polyBranch);

    %% Amplitude-conditioning branch

    % Directly passes normalized p1 and p2 to the GRU.
    % No trainable parameters are introduced in this branch.

    ampBranch = functionLayer( ...
        @kp3ExtractAmplitude, ...
        Formattable=true, ...
        Name="amp_condition");

    lgraph = addLayers(lgraph,ampBranch);

    %% Feature fusion

    % KP-3:               cfg.kpFeatures
    % Polynomial:         cfg.polyFeatures
    % Amplitude features: 2

    fusionLayer = concatenationLayer( ...
        1,3,Name="feature_fusion");

    lgraph = addLayers(lgraph,fusionLayer);

    %% Amplitude-Conditioned GRU

    gruHead = [
        gruLayer( ...
            cfg.gruHiddenUnits, ...
            OutputMode="sequence", ...
            Name="ac_gru")

        fullyConnectedLayer( ...
            2, ...
            Name="output_projection")
    ];

    lgraph = addLayers(lgraph,gruHead);

    %% Connections

    % Three KP-3 branches
    lgraph = connectLayers( ...
        lgraph,"input","kp3_branch1_input");

    lgraph = connectLayers( ...
        lgraph,"input","kp3_branch2_input");

    lgraph = connectLayers( ...
        lgraph,"input","kp3_branch3_input");

    % KP-3 concatenation
    lgraph = connectLayers( ...
        lgraph,"kp3_branch1_activation","kp3_concat/in1");

    lgraph = connectLayers( ...
        lgraph,"kp3_branch2_activation","kp3_concat/in2");

    lgraph = connectLayers( ...
        lgraph,"kp3_branch3_activation","kp3_concat/in3");

    % KP-3 product and compression
    lgraph = connectLayers( ...
        lgraph,"kp3_concat","kp3_product");

    lgraph = connectLayers( ...
        lgraph,"kp3_product","kp3_compression");

    % Polynomial branch
    lgraph = connectLayers( ...
        lgraph,"input","poly_input");

    % Amplitude-conditioning branch
    lgraph = connectLayers( ...
        lgraph,"input","amp_condition");

    % Three-way feature fusion
    lgraph = connectLayers( ...
        lgraph,"kp3_compression_activation","feature_fusion/in1");

    lgraph = connectLayers( ...
        lgraph,"poly_activation","feature_fusion/in2");

    lgraph = connectLayers( ...
        lgraph,"amp_condition","feature_fusion/in3");

    % AC-GRU
    lgraph = connectLayers( ...
        lgraph,"feature_fusion","ac_gru");

    net = dlnetwork(lgraph);

end


function X = kp3ExtractX1(U)
    X = U(1:2,:,:);
end


function X = kp3ExtractX2Conj(U)
    X = cat(1,U(3,:,:),-U(4,:,:));
end


function X = kp3ExtractPolynomial(U)
    % Channels 5:18: z3, z3*p1, z3*p2, z3*p1^2, z3*p1*p2,
    % z3*p1^3, z3*p2^3 (real/imaginary pairs).
    X = U(5:18,:,:);
end

function X = kp3ExtractAmplitude(U)

    % Channels:
    % 19 - normalized power of x1
    % 20 - normalized power of x2

    X = U(19:20,:,:);

end

function S = kp3Kronecker(X)
% Complex triple product of the three learned branch representations.
    numChannels = size(X,1);
    d = numChannels/6;

    assert(mod(numChannels,6)==0,"KP input channel count must be divisible by 6.");

    A = X(1:2*d,:,:);
    B = X(2*d+1:4*d,:,:);
    C = X(4*d+1:6*d,:,:);

    Ar = reshape(A(1:d,:,:),[d,1,1,size(X,2),size(X,3)]);
    Ai = reshape(A(d+1:2*d,:,:),[d,1,1,size(X,2),size(X,3)]);
    Br = reshape(B(1:d,:,:),[1,d,1,size(X,2),size(X,3)]);
    Bi = reshape(B(d+1:2*d,:,:),[1,d,1,size(X,2),size(X,3)]);

    Pr = Ar.*Br-Ai.*Bi;
    Pi = Ar.*Bi+Ai.*Br;

    Pr = reshape(Pr,[d*d,1,size(X,2),size(X,3)]);
    Pi = reshape(Pi,[d*d,1,size(X,2),size(X,3)]);

    Cr = reshape(C(1:d,:,:),[1,d,size(X,2),size(X,3)]);
    Ci = reshape(C(d+1:2*d,:,:),[1,d,size(X,2),size(X,3)]);

    Sr = Pr.*Cr-Pi.*Ci;
    Si = Pr.*Ci+Pi.*Cr;

    Sr = reshape(Sr,[d^3,size(X,2),size(X,3)]);
    Si = reshape(Si,[d^3,size(X,2),size(X,3)]);

    S = dlarray(cat(1,Sr,Si),dims(X));
end


function [XBatch,YBatch] = makeBatch(X,Y,targetStarts,contextLength,sequenceLength)
    batchSize = numel(targetStarts);
    inputLength = contextLength+sequenceLength;

    XBatch = zeros(size(X,1),inputLength,batchSize,"single");
    YBatch = zeros(size(Y,1),sequenceLength,batchSize,"single");

    for b = 1:batchSize
        s = targetStarts(b);
        inputIdx = (s-contextLength):(s+sequenceLength-1);
        targetIdx = s:(s+sequenceLength-1);
        XBatch(:,:,b) = X(:,inputIdx);
        YBatch(:,:,b) = Y(:,targetIdx);
    end
end


function [loss,gradients] = modelGradients(net,dlX,dlY,contextLength)
    dlYPred = forward(net,dlX);
    dlYPred = dlYPred(:,:,contextLength+1:end);

    assert(isequal(size(dlYPred),size(dlY)), ...
        "Training dimensions differ: prediction %s, target %s.", ...
        mat2str(size(dlYPred)),mat2str(size(dlY)));

    loss = mean((dlYPred-dlY).^2,"all");
    gradients = dlgradient(loss,net.Learnables);
end


function YPred = predictRegion(net,X,startIdx,endIdx,contextLength,useGPU)
    inputStart = startIdx-contextLength;
    assert(inputStart>=1,"Insufficient causal context before prediction region.");

    XInput = reshape(X(:,inputStart:endIdx),size(X,1),1,[]);
    dlX = dlarray(single(XInput),"CBT");

    if useGPU
        dlX = gpuArray(dlX);
    end

    dlYPred = predict(net,dlX);
    YPred = double(gather(extractdata(dlYPred)));
    YPred = YPred(:,:,contextLength+1:end);
    YPred = reshape(YPred,2,[]);
end


function metrics = calculateMetrics(yTrue,yPred)
    yTrue = double(yTrue(:));
    yPred = double(yPred(:));

    assert(numel(yTrue)==numel(yPred),"Prediction and target lengths differ.");

    errorSignal = yTrue-yPred;
    signalPower = sum(abs(yTrue).^2);
    errorPower = sum(abs(errorSignal).^2);

    metrics.NMSE_dB = 10*log10(errorPower/max(signalPower,eps));
    metrics.EVM_percent = 100*sqrt(errorPower/max(signalPower,eps));
    metrics.RMSE = sqrt(mean(abs(errorSignal).^2));
    metrics.MagnitudeRMSE = sqrt(mean((abs(yTrue)-abs(yPred)).^2));

    denominator = sqrt(sum(abs(yTrue).^2)*sum(abs(yPred).^2));
    metrics.Correlation = abs(sum(conj(yTrue).*yPred))/max(denominator,eps);
end
