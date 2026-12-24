function plot_waveform(waveform, info)
subplot(2,1,1);
scale    =  1; %30.72e6 / info.fs ;
[pxx, f] = pwelch(waveform, [], [], 4096, info.fs*scale, 'centered');
plot(f/1e6, 10*log10(pxx));
grid on; xlabel('Частота, МГц'); ylabel('PSD, дБ/Гц)');
title('Спектр');
% Спектрограмма
subplot(2,1,2);
spectrogram(waveform, hann(256), 128, 256, info.fs*scale, 'centered', 'yaxis');
title('Спектрограмма');
end