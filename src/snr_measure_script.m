clear;clc;close all;
%% ----------------------------------------------------------------------%%
number_file = 6;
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
Apass = 0.01; % нерановномерность в полосе пропускания (LPF.mat)
Astop = 50;  % уровень подавления
Fstop = Fpass+1; %полоса пропускания + переходная
% Hd = LPF(fs/1e6,Fpass,Fstop,Apass,Astop);
Hd = designfilt('lowpassfir', ...
    'PassbandFrequency', Fpass, ...
    'StopbandFrequency', Fstop, ...
    'PassbandRipple', Apass, ...
    'StopbandAttenuation', Astop, ...
    'SampleRate', fs/1e6);

Fpass_i = 1.5*table_bw(number_file);
Apass_i = 0.01; % нерановномерность в полосе пропускания (LPF.mat)
Astop_i = 50;  % уровень подавления
Fstop_i = Fpass_i+1; %полоса пропускания + переходная
% Hd_i = LPF(fs/1e6,Fpass_i,Fstop_i,Apass_i,Astop_i);
Hd_i = designfilt('lowpassfir', ...
    'PassbandFrequency', Fpass_i, ...
    'StopbandFrequency', Fstop_i, ...
    'PassbandRipple', Apass_i, ...
    'StopbandAttenuation', Astop_i, ...
    'SampleRate', fs/1e6);

%% ----------------------------------------------------------------------%%
base_path = "../data/";

file_num = table_file_num(number_file);
file_name = strcat('Data_',int2str(file_num),'__shift20M.mat');
load(base_path + file_name)
% power, INR
Pn = mean(abs(nfa).^2);      % мощность шума
Py = mean(abs(rxa).^2);               % полная мощность смеси
Ps = Py - Pn;                   % сигнал = смесь − шум (некоррелир.)
INR_dB = 10*log10(Ps / Pn);
disp("INR_dB: " + num2str(INR_dB))

sig1 = utils.freq_convert(txa.', fs/1e6, -Fc1(Fpass), Hd);
sig2 = utils.freq_convert(txa.', fs/1e6, -Fc2(Fpass), Hd);
sigi = utils.freq_convert(rxa.', fs/1e6, -(2*Fc1(Fpass)-1*Fc2(Fpass)), Hd_i);
noise = utils.freq_convert(nfa.', fs/1e6, -(2*Fc1(Fpass)-1*Fc2(Fpass)), Hd_i);
Pn = mean(abs(noise).^2);      % мощность шума
Py = mean(abs(sigi).^2);               % полная мощность смеси
Ps = Py - Pn;                   % сигнал = смесь − шум (некоррелир.)
INR1_dB = 10*log10(Ps / Pn);
disp("INR1_dB: " + num2str(INR1_dB))


%%
% %% 5. Ступень 1: сеточный скан (m1, m2) + c-only МНК
% res = zeros(numel(0:4:80)*numel(0:2:40), 3);  k = 0;
% fit  = 1:10000; val  = 10001:length(sig1);
% for m1 = 0:4:80
%     u1c = shifted(sig1, m1);
%     for m2 = 0:2:40
%         u2c  = shifted(sig2, m2);
%         base = conj(u2c).*u1c.^2;
%         X    = base;%[base, abs(u1c).^2.*base, abs(u2c).^2.*base];
%         c    = (X(fit,:)'*X(fit,:)) \ (X(fit,:)'*sigi(fit));
%         k = k + 1;
%         res(k,:) = [mean(abs(sigi(val) - X(val,:)*c).^2)/mean(abs(sigi(val)).^2), m1, m2];
%     end
% end
% [~, ord] = sort(res(:,1));  res = res(ord,:);
% fprintf('Ступень 1, топ-5 (грубый шаг 4/2 отвода):\n');
% for i = 1:5
%     fprintf('  m1=%2d m2=%2d  2m1+m2=%3d  NMSE_val=%+.2f дБ\n', ...
%         res(i,2), res(i,3), 2*res(i,2)+res(i,3), 10*log10(res(i,1)));
% end
% % fprintf('  истина: tau1=%d, tau2=%d, 2tau1+tau2=%d\n', tau1, tau2, 2*tau1+tau2);
% % fprintf('  (минимум лежит на дне гейдж-долины по 2*m1+m2;\n');
% % fprintf('   абсолютное разделение m1/m2 требует внешних данных)\n');
% [~, ib] = min(res(:,1));  m1b = res(ib,2);  m2b = res(ib,3);
% % локальное уточнение с шагом 1 отвод
% resf = zeros(49, 3);  k = 0;
% for m1 = (m1b-3):(m1b+3)
%     u1c = shifted(sig1, m1);
%     for m2 = (m2b-3):(m2b+3)
%         u2c  = shifted(sig2, m2);
%         base = conj(u2c).*u1c.^2;
%         X    = base;%[base, abs(u1c).^2.*base, abs(u2c).^2.*base];
%         c    = (X(fit,:)'*X(fit,:)) \ (X(fit,:)'*sigi(fit));
%         k = k + 1;
%         resf(k,:) = [mean(abs(sigi(val) - X(val,:)*c).^2)/mean(abs(sigi(val)).^2), m1, m2];
%     end
% end
% [~, i2] = min(resf(:,1));  m1b = resf(i2,2);  m2b = resf(i2,3);
% fprintf('Ступень 1 (шаг 1 отвод): m1=%d, m2=%d, NMSE_val=%+.2f дБ\n\n', ...
%     m1b, m2b, 10*log10(resf(i2,1)));
%
% function y = shifted(x, m)
%     y = [zeros(m,1); x(1:end-m)];
% end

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