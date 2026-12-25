clear all
clearvars
close all

%% ----------------------------------------------------------------------%%
number_file = 3;
table_file_num = [1,2,5,6,9,10];
table_bw= [5,5,10,10,20,20];
delay_table =[27,22,40,45,0,0];
%% ----------------------------------------------------------------------%%

key_table_bw = {5,10,20};
table_fc1 = [40,42.5,47.5];
table_fc2 = [110,107.5,102.5];
Fc1 = containers.Map(key_table_bw,table_fc1);
Fc2 = containers.Map(key_table_bw,table_fc2);
%% ----------------------------------------------------------------------%%
fs = 245.76*1e6;
Fpass = table_bw(number_file);
Apass = 0.01;           % неравномерность в полосе пропускания (LPF.mat)
Astop = 50;             % уровень подавления
Fstop = Fpass+1;        %полоса пропускания + переходная
Hd = utils.LPF(fs/1e6,Fpass,Fstop,Apass,Astop);

Fpass_i = 1.5*table_bw(number_file);
Apass_i = 0.01;         % нерановномерность в полосе пропускания (LPF.mat)
Astop_i = 50;           % уровень подавления
Fstop_i = Fpass_i+1;    %полоса пропускания + переходная
Hd_i = utils.LPF(fs/1e6,Fpass_i,Fstop_i,Apass_i,Astop_i);

%% ----------------------------------------------------------------------%%
base_path = "../data/";

file_num = table_file_num(number_file);
file_name = strcat('Data_',int2str(file_num),'__shift20M.mat');
load(base_path + file_name)

% power, INR
Pn = mean(abs(nfa).^2);         % мощность шума
Py = mean(abs(rxa).^2);         % полная мощность смеси
Ps = Py - Pn;                   % сигнал = смесь − шум (некоррелир.)
INR_dB = 10*log10(Ps / Pn);
disp("INR_dB: " + num2str(INR_dB))

sig1 = utils.freq_convert(txa.', fs/1e6, -Fc1(Fpass), Hd);
sig2 = utils.freq_convert(txa.', fs/1e6, -Fc2(Fpass), Hd);
sigi = utils.freq_convert(rxa.', fs/1e6, -(2*Fc1(Fpass)-1*Fc2(Fpass)), Hd_i);
noise = utils.freq_convert(nfa.', fs/1e6, -(2*Fc1(Fpass)-1*Fc2(Fpass)), Hd_i);
Pn = mean(abs(noise).^2);       % мощность шума
Py = mean(abs(sigi).^2);        % полная мощность смеси
Ps = Py - Pn;                   % сигнал = смесь − шум (некоррелир.)
INR1_dB = 10*log10(Ps / Pn);
disp("INR1_dB: " + num2str(INR1_dB))


%%

delay = delay_table(number_file);
sigi = sigi(delay+1:end);

figure(1)
[pxx, f] = pwelch(rxa, [], [], 8192, fs, 'centered');
plot(f/1e6, 10*log10(pxx));
hold on
[pxx, f] = pwelch(nfa, [], [], 8192, fs, 'centered');
plot(f/1e6, 10*log10(pxx));
[pxx, f] = pwelch(txa, [], [], 8192, fs, 'centered');
plot(f/1e6, 10*log10(pxx));
hold off


figure(2)
[pxx, f] = pwelch(sig1, [], [], 8192, fs, 'centered');
plot(f/1e6, 10*log10(pxx));
hold on
[pxx, f] = pwelch(sig2, [], [], 8192, fs, 'centered');
plot(f/1e6, 10*log10(pxx));
[pxx, f] = pwelch(sigi, [], [], 8192, fs, 'centered');
plot(f/1e6, 10*log10(pxx));
[pxx, f] = pwelch(noise, [], [], 8192, fs, 'centered');
plot(f/1e6, 10*log10(pxx));
hold off
%%
RX.x1 = sig1(1:length(sigi));
RX.x2 = sig2(1:length(sigi));
RX.y = sigi;
RX.noise = noise;
RX.fs = fs;
RX.Nfft = 8192;
RX.bw = table_bw(number_file);
% save Info_RX_6 RX;

save_path = "../data/";

save_name = sprintf("Info_RX_%d.mat", number_file);
save_file = fullfile(save_path, save_name);
save(save_file, 'RX', '-v7.3');

fprintf("Saved experiment %d: %s\n", number_file, save_file);