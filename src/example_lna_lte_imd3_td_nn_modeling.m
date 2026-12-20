clear all
clearvars
close all

rng(42);

t = tic;

base_path = "../data/";
% base_path = "./data/";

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

%%

max_params = 1000;

cfg.hiddenChannels = 4;
cfg.kernelSize = 4;
cfg.dilations = [1 2 4 8 16];

% KP-3 configuration
cfg.useKP = true;
% Number of complex features produced by each KP branch.
cfg.kpBranchDim = 2;
% Temporal history used by each KP branch.
cfg.kpHistoryLength = 10;
% Number of real channels after KP compression.
cfg.kpTCNFeatures = 4;

cfg.trainRatio = 0.70;
cfg.valRatio = 0.15;
cfg.testRatio = 0.15;

cfg.sequenceLength = 512;
cfg.batchSize = 64;
cfg.maxEpochs = 20;

cfg.learnRate = 1e-3;
cfg.gradientThreshold = 1.0;

% ReduceLROnPlateau
cfg.lrFactor = 0.5;
cfg.lrPatience = inf;
cfg.minLearnRate = 1e-6;
cfg.lrMinDelta = 1e-6;

cfg.validationFrequency = 1;
cfg.patience = 15;

cfg.useGPU = canUseGPU;

% Receptive field:
cfg.receptiveField = 1 + (cfg.kernelSize - 1) * sum(cfg.dilations);

if cfg.useKP
    cfg.contextLength = cfg.receptiveField + cfg.kpHistoryLength - 2;
else
    cfg.contextLength = cfg.receptiveField - 1;
end

N = 1e5;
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

x1 = waveform_1(idx_train);
x2 = waveform_2(idx_train);
y  = waveform_imd3_f(idx_train);

x1 = x1(:);
x2 = x2(:);
y  = y(:);

assert(numel(x1) == N && numel(x2) == N, ...
    "x1, x2 and y must have equal lengths.");

assert(all(isfinite(x1)) && ...
       all(isfinite(x2)) && ...
       all(isfinite(y)), ...
       "Signals contain NaN or Inf.");

assert(N > 10 * cfg.sequenceLength, ...
    "Dataset is too short for the selected sequence length.");

%% 3. Generate physics-informed features

% Main IMD3 nonlinear interaction:
%
% z3(n) = x1(n)^2 * conj(x2(n))

z3 = x1.^2 .* conj(x2);

p1 = abs(x1).^2;
p2 = abs(x2).^2;

zp12 = x1 .* p2;
zp21 = x2 .* p1;

z5_p1 = z3 .* p1;
z5_p2 = z3 .* p2;

p1_2 = p1.^2;
p2_2 = p2.^2;
p12 = p1 .* p2;

% Feature matrix:

U = [
    real(x1).';
    imag(x1).';
    real(x2).';
    imag(x2).'
];

% U = [
%     real(x1).';
%     imag(x1).';
%     real(x2).';
%     imag(x2).';
%     real(z3).';
%     imag(z3).';
% 
%     real(zp12).';
%     imag(zp12).';
%     real(zp21).';
%     imag(zp21).';
%     real(z5_p1).';
%     imag(z5_p1).';
%     real(z5_p2).';
%     imag(z5_p2).';
%     p1_2.';
%     p2_2.';
%     p12.'
% 
%     p1.';
%     p2.';
% ];



% Target:

Y = [
    real(y).';
    imag(y).'
];

U = single(U);
Y = single(Y);


%% 4. Temporal train / validation / test split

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


% Check that training data is long enough to create windows.

numTrainStarts = ...
    nTrain - cfg.contextLength - cfg.sequenceLength + 1;

assert(numTrainStarts > 0, ...
    "Training dataset is too short for the selected context and sequence length.");

assert(nVal > cfg.contextLength, ...
    "Validation dataset is too short.");

assert(nTest > cfg.contextLength, ...
    "Test dataset is too short.");


%% 5. Normalize features using TRAIN data only

% Do not subtract means:
% zero input should remain zero.
%
% I/Q components of the same complex signal use
% a common scale.
%
% Re/Im components of z3 also use a common scale.

x1Scale = sqrt(mean(abs(x1(trainIdx)).^2));
x2Scale = sqrt(mean(abs(x2(trainIdx)).^2));

z3Scale = sqrt(mean(abs(z3(trainIdx)).^2));

p1Scale = sqrt(mean(p1(trainIdx).^2));
p2Scale = sqrt(mean(p2(trainIdx).^2));

zp12Scale = sqrt(mean(abs(zp12(trainIdx)).^2));
zp21Scale = sqrt(mean(abs(zp21(trainIdx)).^2));
z5_p1Scale = sqrt(mean(abs(z5_p1(trainIdx)).^2));
z5_p2Scale = sqrt(mean(abs(z5_p2(trainIdx)).^2));
p1_2Scale = sqrt(mean(p1_2(trainIdx).^2));
p2_2Scale = sqrt(mean(p2_2(trainIdx).^2));
p12Scale = sqrt(mean(p12(trainIdx).^2));

yScale = sqrt(mean(abs(y(trainIdx)).^2));

scales = [
    x1Scale;
    x1Scale;
    x2Scale;
    x2Scale;
    % z3Scale;
    % z3Scale;
    % zp12Scale;
    % zp12Scale;
    % 
    % zp21Scale;
    % zp21Scale;
    % z5_p1Scale;
    % z5_p1Scale;
    % z5_p2Scale;
    % z5_p2Scale;
    % p1_2Scale;
    % p2_2Scale;
    % p12Scale;
    % 
    % p1Scale;
    % p2Scale;
];

scales = max(scales, eps("single"));
yScale = max(yScale, eps("single"));

% Apply the same scales to all partitions.

Un = U ./ scales;
Yn = Y ./ yScale;

% fprintf("\nNormalization scales:\n");
% disp(scales);
%
% fprintf("Output scale: %.6e\n", yScale);


%% 6. Initialize TCN model

net = createKP3TCN(size(U, 1), cfg);

% net = createTCN8( ...
%     size(Un, 1), ...
%     cfg.hiddenChannels, ...
%     cfg.kernelSize, ...
%     cfg.dilations);

numParams = 0;
for i = 1:height(net.Learnables)
    numParams = numParams + numel(net.Learnables.Value{i});
end
fprintf("Trainable parameters: %d\n", numParams);

fprintf("\nNetwork initialized.\n");

disp(net);


%% 7. Configure training

numIterationsPerEpoch = ceil( ...
    numTrainStarts / cfg.batchSize);

totalIterations = cfg.maxEpochs * numIterationsPerEpoch;

trailingAvg = [];
trailingAvgSq = [];

iteration = 0;

bestValLoss = inf;
bestEpoch = 0;
bestNet = net;

epochsWithoutImprovement = 0;

% Learning rate scheduler state.
lrBestValLoss = inf;
epochsWithoutLrImprovement = 0;

history.trainLoss = nan(cfg.maxEpochs, 1);
history.valLoss = nan(cfg.maxEpochs, 1);


%% 8. Training loop

fprintf("\nStarting training...\n");

for epoch = 1:cfg.maxEpochs

    epochLoss = zeros(numIterationsPerEpoch, 1);

    % Randomize target window positions within TRAIN only.
    %
    % Every input window includes the preceding context.
    % Loss is calculated only over the target sequence.

    for batch = 1:numIterationsPerEpoch

        iteration = iteration + 1;

        % Random target starting positions.
        targetStarts = randi( ...
            [cfg.contextLength + 1, ...
             nTrain - cfg.sequenceLength + 1], ...
            cfg.batchSize, 1);

        [XBatch, YBatch] = makeBatch( ...
            Un, Yn, ...
            targetStarts, ...
            cfg.contextLength, ...
            cfg.sequenceLength);

        dlX = dlarray(permute(XBatch, [1 3 2]), "CBT");
        dlY = dlarray(permute(YBatch, [1 3 2]), "CBT");

        if cfg.useGPU
            dlX = gpuArray(dlX);
            dlY = gpuArray(dlY);
        end

        % Calculate gradients.
        [loss, gradients] = dlfeval( ...
            @modelGradients, ...
            net, dlX, dlY, cfg.contextLength);

        % Gradient clipping.
        gradients = dlupdate( ...
            @(g) max(min(g, cfg.gradientThreshold), ...
                -cfg.gradientThreshold), ...
            gradients);

        % Adam update.
        [net, trailingAvg, trailingAvgSq] = adamupdate( ...
            net, gradients, ...
            trailingAvg, trailingAvgSq, ...
            iteration, cfg.learnRate);

        epochLoss(batch) = double(gather(extractdata(loss)));

    end

    history.trainLoss(epoch) = mean(epochLoss);


    %% Validation

    if mod(epoch, cfg.validationFrequency) == 0

        contextLength = cfg.contextLength;

        valStart = valIdx(1);
        valEnd   = valIdx(end);

        % Include preceding context.
        contextIdx = (valStart - contextLength):valEnd;

        assert(contextIdx(1) >= 1, ...
            "Not enough preceding samples for validation context.");

        % Input: [C, T]
        XValSequence = Un(:, contextIdx);

        % Target: [2, T]
        YValTrue = Yn(:, valIdx);

        % Convert to [C, B, T], where B = 1.
        XValSequence = reshape( ...
            XValSequence, ...
            size(XValSequence, 1), ...
            1, ...
            size(XValSequence, 2));

        YValTrue = reshape( ...
            YValTrue, ...
            size(YValTrue, 1), ...
            1, ...
            size(YValTrue, 2));

        % Create dlarray using CBT format.
        dlXVal = dlarray(single(XValSequence), "CBT");
        dlYVal = dlarray(single(YValTrue), "CBT");

        if cfg.useGPU
            dlXVal = gpuArray(dlXVal);
            dlYVal = gpuArray(dlYVal);
        end

        % Forward pass.
        dlYPred = forward(net, dlXVal);

        % Remove context.
        dlYPred = dlYPred(:, :, contextLength + 1:end);

        % Check dimensions.
        assert(isequal(size(dlYPred), size(dlYVal)), ...
            "Validation dimension mismatch: Pred=%s, True=%s", ...
            mat2str(size(dlYPred)), mat2str(size(dlYVal)));

        % Calculate validation loss.
        valLoss = mean((dlYPred - dlYVal).^2, "all");

        valLoss = double(gather(extractdata(valLoss)));

        history.valLoss(epoch) = valLoss;


        % Save the best model

        if valLoss < bestValLoss

            bestValLoss = valLoss;
            bestEpoch = epoch;
            bestNet = net;

            epochsWithoutImprovement = 0;

        else

            epochsWithoutImprovement = epochsWithoutImprovement + 1;

        end


        % ReduceLROnPlateau Scheduler

        if valLoss < lrBestValLoss - cfg.lrMinDelta

            % Significant improvement.
            lrBestValLoss = valLoss;

            epochsWithoutLrImprovement = 0;

        else

            % No significant improvement.
            epochsWithoutLrImprovement = ...
                epochsWithoutLrImprovement + 1;

        end

        % Reduce learning rate if necessary.
        if epochsWithoutLrImprovement >= cfg.lrPatience

            oldLearnRate = cfg.learnRate;

            cfg.learnRate = max( ...
                cfg.learnRate * cfg.lrFactor, ...
                cfg.minLearnRate);

            if cfg.learnRate < oldLearnRate

                fprintf("\nLearning rate reduced: %.3e -> %.3e\n", oldLearnRate, cfg.learnRate);

            end

            % Reset scheduler counter.
            epochsWithoutLrImprovement = 0;

        end


        % Early stopping

        if epochsWithoutImprovement >= cfg.patience

            fprintf("\nEarly stopping at epoch %d.\n", epoch);

            stopTraining = true;

        else

            stopTraining = false;

        end

    else

        stopTraining = false;

    end


    % Save current learning rate.
    history.learnRate(epoch) = cfg.learnRate;

    % Print training information.
    if ~isnan(history.valLoss(epoch))

        fprintf( ...
            "Epoch %3d/%3d | Train loss: %.6e | Val loss: %.6e | LR: %.3e\n", ...
            epoch, cfg.maxEpochs, ...
            history.trainLoss(epoch), ...
            history.valLoss(epoch), ...
            cfg.learnRate);

    else

        fprintf( ...
            "Epoch %3d/%3d | Train loss: %.6e | LR: %.3e\n", ...
            epoch, cfg.maxEpochs, ...
            history.trainLoss(epoch), ...
            cfg.learnRate);

    end

    % Early stopping.
    if stopTraining
        break;
    end

end


%% 9. Restore best model

net = bestNet;

fprintf("\nTraining completed.\n");
fprintf("Best epoch: %d\n", bestEpoch);
fprintf("Best validation loss: %.6e\n", bestValLoss);


%% 10. Test inference

% Test input uses the preceding validation samples
% as causal context.
%
% No test targets are used as input.

YTestPredNorm = predictRegion( ...
    net, Un, ...
    nTrain + nVal + 1, ...
    N, ...
    cfg.contextLength, ...
    cfg.useGPU);

% Restore original output scale.

YTestPred = YTestPredNorm * yScale;

% Reconstruct complex output.

yTestPred = complex( ...
    double(YTestPred(1, :)), ...
    double(YTestPred(2, :)));

yTestTrue = y(testIdx).';


%% 11. Calculate test metrics

metrics = calculateMetrics(yTestTrue, yTestPred);

fprintf("\n========== TEST METRICS ==========\n");

fprintf("NMSE:        %.4f dB\n", metrics.NMSE_dB);
% fprintf("EVM:         %.4f %%\n", metrics.EVM_percent);
% fprintf("Complex RMSE: %.6e\n", metrics.RMSE);
% fprintf("Magnitude RMSE: %.6e\n", metrics.MagnitudeRMSE);
% fprintf("Correlation: %.6f\n", metrics.Correlation);

fprintf("==================================\n");

%%
elapsed_time = toc(t);
fprintf("Execution time: %.4f seconds\n", elapsed_time);
%% 12. Training history

figure("Name", "TCN Training History");

semilogy(history.trainLoss, "LineWidth", 1.5);
hold on;
semilogy(history.valLoss, "LineWidth", 1.5);

grid on;
xlabel("Epoch");
ylabel("MSE");
legend("Train", "Validation");
title("TCN-8 Training History");


%% 13. Time-domain comparison

figure("Name", "IMD3 Time Domain");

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


%% 14. Error signal

errorTest = yTestTrue - yTestPred;

figure("Name", "TCN Test Error");

subplot(2,1,1);
plot(abs(yTestTrue));
hold on;
plot(abs(yTestPred), "--");
grid on;
xlabel("Sample");
ylabel("Magnitude");
legend("Reference", "Prediction");

subplot(2,1,2);
plot(abs(errorTest));
grid on;
xlabel("Sample");
ylabel("|Error|");

%%
% PSD plotting
numPlot = min(1000, numel(yTestTrue));
[psd_in, f]  = utils.compute_PSD(waveform_imd3(1:numPlot), fs, numPlot);
[psd_target, ~]  = utils.compute_PSD(yTestTrue(1:numPlot), fs, numPlot);
[psd_predicted, ~] = utils.compute_PSD(yTestPred(1:numPlot), fs, numPlot);
[psd_waveform_1, ~]  = utils.compute_PSD(waveform_1(1:numPlot), fs, numPlot);
[psd_waveform_2, ~]  = utils.compute_PSD(waveform_2(1:numPlot), fs, numPlot);

figure
hold on
plot(f/1e6, pow2db(psd_in/max(abs(psd_in))), ...
    Color = "magenta", LineStyle = "-", ...
    DisplayName = "Measured IMD3");
plot(f/1e6, pow2db(psd_predicted/max(abs(psd_predicted))), ...
    Color = "blue", LineStyle = "-", ...
    DisplayName = "predicted IMD3");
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


%% 15. Save model and experiment metadata

experiment.net = net;
experiment.cfg = cfg;
experiment.scales = scales;
experiment.yScale = yScale;
experiment.history = history;
experiment.metrics = metrics;
experiment.bestEpoch = bestEpoch;

save("tcn_imd3_experiment.mat", ...
    "experiment", "-v7.3");

fprintf("\nModel saved to tcn_imd3_experiment.mat\n");


%% ========================================================================
% LOCAL FUNCTIONS
% ========================================================================

function net = createTCN8(numFeatures, hiddenChannels, kernelSize, dilations)

    layers = [
        sequenceInputLayer(numFeatures, ...
            Normalization="none", ...
            Name="input")

        convolution1dLayer(1, hiddenChannels, ...
            Padding="causal", ...
            WeightsInitializer="glorot", ...
            BiasInitializer="zeros", ...
            Name="input_projection")

        tanhLayer(Name="activation_0")
    ];

    for i = 1:numel(dilations)

        layers = [
            layers

            convolution1dLayer(kernelSize, hiddenChannels, ...
                DilationFactor=dilations(i), ...
                Padding="causal", ...
                WeightsInitializer="glorot", ...
                BiasInitializer="zeros", ...
                Name="dilated_conv_" + i)

            tanhLayer(Name="activation_" + i)
        ];

    end

    layers = [
        layers

        convolution1dLayer(1, 2, ...
            Padding="causal", ...
            WeightsInitializer="glorot", ...
            BiasInitializer="zeros", ...
            Name="output_projection")
    ];

    net = dlnetwork(layers);

end



function net = createKP3TCN(numInputFeatures, cfg)

    % -------------------------------------------------------------
    % TCN layers
    % -------------------------------------------------------------

    tcnLayers = createTCNLayers( ...
        cfg.hiddenChannels, ...
        cfg.kernelSize, ...
        cfg.dilations);

    % -------------------------------------------------------------
    % Standard TCN without KP
    % -------------------------------------------------------------

    if ~cfg.useKP

        layers = [
            sequenceInputLayer(numInputFeatures, ...
                Normalization="none", ...
                Name="input")

            tcnLayers
        ];

        net = dlnetwork(layers);

        return;
    end

    % -------------------------------------------------------------
    % KP-3 configuration
    % -------------------------------------------------------------

    d = cfg.kpBranchDim;
    L = cfg.kpHistoryLength;

    assert(numInputFeatures >= 4, ...
        "KP-3 requires at least four input channels.");

    assert(d >= 1 && L >= 1, ...
        "Invalid KP-3 configuration.");

    % -------------------------------------------------------------
    % Input layer
    % -------------------------------------------------------------

    inputLayer = sequenceInputLayer(numInputFeatures, ...
        Normalization="none", ...
        Name="input");

    lgraph = layerGraph(inputLayer);

    % -------------------------------------------------------------
    % Branch 1: x1 history
    % -------------------------------------------------------------

    branch1 = [
        functionLayer(@kp3ExtractX1, ...
            Formattable=true, ...
            Name="kp3_branch1_input")

        convolution1dLayer(L, 2*d, ...
            Padding="causal", ...
            WeightsInitializer="glorot", ...
            BiasInitializer="zeros", ...
            Name="kp3_branch1_conv")

        tanhLayer(Name="kp3_branch1_activation")
    ];

    % -------------------------------------------------------------
    % Branch 2: independent x1 history
    % -------------------------------------------------------------

    branch2 = [
        functionLayer(@kp3ExtractX1, ...
            Formattable=true, ...
            Name="kp3_branch2_input")

        convolution1dLayer(L, 2*d, ...
            Padding="causal", ...
            WeightsInitializer="glorot", ...
            BiasInitializer="zeros", ...
            Name="kp3_branch2_conv")

        tanhLayer(Name="kp3_branch2_activation")
    ];

    % -------------------------------------------------------------
    % Branch 3: conjugated x2 history
    % -------------------------------------------------------------

    branch3 = [
        functionLayer(@kp3ExtractX2Conj, ...
            Formattable=true, ...
            Name="kp3_branch3_input")

        convolution1dLayer(L, 2*d, ...
            Padding="causal", ...
            WeightsInitializer="glorot", ...
            BiasInitializer="zeros", ...
            Name="kp3_branch3_conv")

        tanhLayer(Name="kp3_branch3_activation")
    ];

    % -------------------------------------------------------------
    % Kronecker product
    % -------------------------------------------------------------

    concatLayer = concatenationLayer(1, 3, ...
        Name="kp3_concat");

    kpLayer = functionLayer(@kp3Kronecker, ...
        Formattable=true, ...
        Name="kp3_product");

    % -------------------------------------------------------------
    % Feature compression
    % -------------------------------------------------------------

    compressionLayers = [
        convolution1dLayer(1, cfg.kpTCNFeatures, ...
            Padding="causal", ...
            WeightsInitializer="glorot", ...
            BiasInitializer="zeros", ...
            Name="kp3_compression")

        tanhLayer(Name="kp3_compression_activation")
    ];

    % -------------------------------------------------------------
    % Add layers
    % -------------------------------------------------------------

    lgraph = addLayers(lgraph, branch1);
    lgraph = addLayers(lgraph, branch2);
    lgraph = addLayers(lgraph, branch3);

    lgraph = addLayers(lgraph, concatLayer);
    lgraph = addLayers(lgraph, kpLayer);

    lgraph = addLayers(lgraph, compressionLayers);
    lgraph = addLayers(lgraph, tcnLayers);

    % -------------------------------------------------------------
    % Connect branches
    % -------------------------------------------------------------

    lgraph = connectLayers(lgraph, ...
        "input", "kp3_branch1_input");

    lgraph = connectLayers(lgraph, ...
        "input", "kp3_branch2_input");

    lgraph = connectLayers(lgraph, ...
        "input", "kp3_branch3_input");

    lgraph = connectLayers(lgraph, ...
        "kp3_branch1_activation", "kp3_concat/in1");

    lgraph = connectLayers(lgraph, ...
        "kp3_branch2_activation", "kp3_concat/in2");

    lgraph = connectLayers(lgraph, ...
        "kp3_branch3_activation", "kp3_concat/in3");

    % -------------------------------------------------------------
    % KP -> compression -> TCN
    % -------------------------------------------------------------

    lgraph = connectLayers(lgraph, ...
        "kp3_concat", "kp3_product");

    lgraph = connectLayers(lgraph, ...
        "kp3_product", "kp3_compression");

    lgraph = connectLayers(lgraph, ...
        "kp3_compression_activation", "input_projection");

    % -------------------------------------------------------------
    % Create dlnetwork
    % -------------------------------------------------------------

    net = dlnetwork(lgraph);

end


function layers = createTCNLayers( ...
    hiddenChannels, kernelSize, dilations)

    layers = [
        convolution1dLayer(1, hiddenChannels, ...
            Padding="causal", ...
            WeightsInitializer="glorot", ...
            BiasInitializer="zeros", ...
            Name="input_projection")

        tanhLayer(Name="activation_0")
    ];

    for i = 1:numel(dilations)

        layers = [
            layers

            convolution1dLayer(kernelSize, hiddenChannels, ...
                DilationFactor=dilations(i), ...
                Padding="causal", ...
                WeightsInitializer="glorot", ...
                BiasInitializer="zeros", ...
                Name="dilated_conv_" + i)

            tanhLayer(Name="activation_" + i)
        ];

    end

    layers = [
        layers

        convolution1dLayer(1, 2, ...
            Padding="causal", ...
            WeightsInitializer="glorot", ...
            BiasInitializer="zeros", ...
            Name="output_projection")
    ];

end


function S = kp3Kronecker(X)

    numChannels = size(X, 1);
    d = numChannels / 6;

    A = X(1:2*d, :, :);
    B = X(2*d+1:4*d, :, :);
    C = X(4*d+1:6*d, :, :);

    Ar = A(1:d, :, :);
    Ai = A(d+1:2*d, :, :);

    Br = B(1:d, :, :);
    Bi = B(d+1:2*d, :, :);

    Cr = C(1:d, :, :);
    Ci = C(d+1:2*d, :, :);

    % ---------------------------------------------------------
    % A x B
    % ---------------------------------------------------------

    Ar = reshape(Ar, [d 1 1 size(X,2) size(X,3)]);
    Ai = reshape(Ai, [d 1 1 size(X,2) size(X,3)]);

    Br = reshape(Br, [1 d 1 size(X,2) size(X,3)]);
    Bi = reshape(Bi, [1 d 1 size(X,2) size(X,3)]);

    Pr = Ar .* Br - Ai .* Bi;
    Pi = Ar .* Bi + Ai .* Br;

    % ---------------------------------------------------------
    % (A x B) x C
    % ---------------------------------------------------------

    Pr = reshape(Pr, [d*d 1 size(X,2) size(X,3)]);
    Pi = reshape(Pi, [d*d 1 size(X,2) size(X,3)]);

    Cr = reshape(Cr, [1 d size(X,2) size(X,3)]);
    Ci = reshape(Ci, [1 d size(X,2) size(X,3)]);

    Sr = Pr .* Cr - Pi .* Ci;
    Si = Pr .* Ci + Pi .* Cr;

    % ---------------------------------------------------------
    % Output: [2*d^3, B, T]
    % ---------------------------------------------------------

    Sr = reshape(Sr, [d^3 size(X,2) size(X,3)]);
    Si = reshape(Si, [d^3 size(X,2) size(X,3)]);

    S = cat(1, Sr, Si);

    % Explicitly preserve input dimension format.
    S = dlarray(S, dims(X));

end


function X = kp3ExtractX1(U)

    % x1 = Re(x1) + j*Im(x1)

    X = U(1:2, :, :);

end


function X = kp3ExtractX2Conj(U)

    % conj(x2) = Re(x2) - j*Im(x2)

    X = cat(1, ...
        U(3, :, :), ...
       -U(4, :, :));

end


%%


function [XBatch, YBatch] = makeBatch( ...
    X, Y, targetStarts, contextLength, sequenceLength)

    batchSize = numel(targetStarts);

    inputLength = contextLength + sequenceLength;

    numFeatures = size(X, 1);

    XBatch = zeros( ...
        numFeatures, inputLength, batchSize, "single");

    YBatch = zeros( ...
        size(Y, 1), sequenceLength, batchSize, "single");

    for b = 1:batchSize

        s = targetStarts(b);

        % Input includes context and target interval.

        inputIdx = (s - contextLength):(s + sequenceLength - 1);

        % Target includes only the interval to be predicted.

        targetIdx = s:(s + sequenceLength - 1);

        XBatch(:, :, b) = X(:, inputIdx);

        YBatch(:, :, b) = Y(:, targetIdx);

    end

end


function [loss, gradients] = modelGradients( ...
    net, dlX, dlY, contextLength)

    % Forward pass.

    dlYPred = forward(net, dlX);

    % Exclude the context part from the loss.

    dlYPred = dlYPred(:, :, contextLength + 1:end);

    % Real-valued MSE over I/Q channels.

    loss = mean((dlYPred - dlY).^2, "all");

    gradients = dlgradient(loss, net.Learnables);

end


function YPred = predictRegion( ...
    net, X, startIdx, endIdx, contextLength, useGPU)

    % Index of the first input sample, including causal context.
    inputStart = startIdx - contextLength;

    assert(inputStart >= 1, ...
        "Insufficient context before prediction region.");

    % Input: [C, T].
    XInput = X(:, inputStart:endIdx);

    % Convert to [C, B, T], where B = 1.
    XInput = reshape( ...
        XInput, ...
        size(XInput, 1), ...
        1, ...
        size(XInput, 2));

    dlX = dlarray(single(XInput), "CBT");

    if useGPU
        dlX = gpuArray(dlX);
    end

    % Inference.
    dlYPred = predict(net, dlX);

    % Convert to numeric array.
    YPred = double(gather(extractdata(dlYPred)));

    % Expected output: [2, 1, contextLength + predictionLength].
    assert(size(YPred, 1) == 2 && size(YPred, 2) == 1, ...
        "Unexpected prediction size: %s", mat2str(size(YPred)));

    % Remove context along the time dimension.
    YPred = YPred(:, :, contextLength + 1:end);

    % Convert [2, 1, N] -> [2, N].
    YPred = reshape(YPred, size(YPred, 1), []);

end


function metrics = calculateMetrics(yTrue, yPred)

    % Convert to column vectors.
    yTrue = double(yTrue(:));
    yPred = double(yPred(:));

    assert(numel(yTrue) == numel(yPred), ...
        "Dimension mismatch: yTrue=%d, yPred=%d", ...
        numel(yTrue), numel(yPred));

    % Complex error signal.
    errorSignal = yTrue - yPred;

    signalPower = sum(abs(yTrue).^2);
    errorPower = sum(abs(errorSignal).^2);

    % NMSE.
    metrics.NMSE_dB = ...
        10 * log10(errorPower / max(signalPower, eps));

    % EVM.
    metrics.EVM_percent = ...
        100 * sqrt(errorPower / max(signalPower, eps));

    % Complex RMSE.
    metrics.RMSE = ...
        sqrt(mean(abs(errorSignal).^2));

    % Magnitude RMSE.
    metrics.MagnitudeRMSE = ...
        sqrt(mean((abs(yTrue) - abs(yPred)).^2));

    % Normalized complex correlation magnitude.
    denominator = sqrt( ...
        sum(abs(yTrue).^2) * sum(abs(yPred).^2));

    metrics.Correlation = ...
        abs(sum(conj(yTrue) .* yPred)) / max(denominator, eps);

end