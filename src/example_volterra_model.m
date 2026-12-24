clc; clear all; close all;
% addpath(genpath('signal_LTE'));

base_path = "../data/";
load(base_path + "Info_RX_4" + ".mat", "RX");
% load Info_RX_4.mat RX;

bw1_MHz     = RX.bw;    % Полоса 1го
bw2_MHz     = RX.bw;   % Полоса 2го
dF = 4*bw1_MHz;% F2_MHz - F1_MHz+20;
NN = 100000;
x1 = RX.x1(1:NN); x1 = x1/max(abs(x1));
x2 = RX.x2(1:NN); x2 = x2/max(abs(x2));
y = RX.y(1:NN); noise = RX.noise(1:NN);
noise = noise/max(abs(y));
y = y/max(abs(y));

fs = RX.fs/1e6;
Nfft = RX.Nfft;
info.fs = RX.fs;
number_of_symbols = fix(length(x1)/Nfft);
%
% figure(1)
% plot_waveform(waveform, info);
% figure(2)
% plot_waveform(y, info);
%% model IMD
Fpass = dF/2;
Apass = 0.01; % нерановномерность в полосе пропускания (LPF.mat)
Astop = 50;  % уровень подавления
Fstop = Fpass+1; %полоса пропускания + переходная
% Hdf = LPF(fs,Fpass,Fstop,Apass,Astop);
Hdf = designfilt('lowpassfir', ...
    'PassbandFrequency', Fpass, ...
    'StopbandFrequency', Fstop, ...
    'PassbandRipple', Apass, ...
    'StopbandAttenuation', Astop, ...
    'SampleRate', fs);
P = 5; M =7; K =4; L = 7;
NNN = 30000;
y_3  = utils.freq_convert(y,fs, 0,Hdf);
for ii = 6:6
A3 = models.Volterra_ident_IMD3(P,M,K,L,x1(1000:NNN),x2(1000:NNN),y_3(1000:NNN-100),ii);
Num_Par(ii) = size(A3,1)
y_mod_3 = models.Volterra_varif_IMD3(P,M,K,L,x1,x2,A3,ii).';
y_mod_IMD = y_mod_3;
%% Параметры фильтра
Fpass = dF/2; % полоса пропускания
Apass = 0.01; % нерановномерность в полосе пропускания (LPF.mat)
Astop = 60;  % уровень подавления
Fstop = Fpass+1; %полоса пропускания + переходная
% Hd = LPF(fs,Fpass,Fstop,Apass,Astop);
Hd = designfilt('lowpassfir', ...
    'PassbandFrequency', Fpass, ...
    'StopbandFrequency', Fstop, ...
    'PassbandRipple', Apass, ...
    'StopbandAttenuation', Astop, ...
    'SampleRate', fs);
y_IMD = utils.freq_convert(y,fs, 0, Hd);
y_mod_IMD = utils.freq_convert(y_mod_IMD,fs, 0, Hd);
%y_IMD  = y;
%%
% ACEPR(ii) = ACEPR_test(y_IMD(1000:NN-100),y_mod_IMD(1000:NN-100),Fpass,fs)
ACEPR(ii) = utils.compute_ACEPR(y_IMD(1000:NN-100), y_mod_IMD(1000:NN-100), Fpass, 0, Fpass, fs)
% NMSE_IMD(ii) = NMSE(y_IMD(1000:NN-100),y_mod_IMD(1000:NN-100))
NMSE_IMD(ii) = utils.compute_NMSE(y_IMD(1000:NN-100),y_mod_IMD(1000:NN-100))

end
%%
info.fs = fs*1e6;

figure(5)
utils.plot_waveform(y_IMD(1000:NN-100), info);
hold on;
utils.plot_waveform(y_mod_IMD(1000:NN-100), info);

Y_new = y(1000:end-100) - y_mod_IMD(1000:end);

figure(77)
utils.plot_waveform(y(1000:end-100), info);
hold on;
utils.plot_waveform(Y_new, info);
utils.plot_waveform(noise(1000:end-100), info);
% legend('Y','Y_new','Noise');


Pn = 10*log10( mean(abs(noise(1000:end-100)).^2))      % мощность шума
Pe = 10*log10(mean(abs(Y_new).^2))
%%
% NN1 = 10000; NN2 = 30000;
% figure(6)
% plot(real(y_IMD),'k'); grid on; hold on; plot(real(y_mod_IMD),'r');
% xlim([NN1 NN2]);
% figure(7)
% plot(imag(y_IMD),'k'); grid on; hold on; plot(imag(y_mod_IMD),'r');
% xlim([NN1 NN2]);