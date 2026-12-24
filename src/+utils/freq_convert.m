function rx_bb = freq_convert(waveform, fs, df, Hd)
    if nargin < 4
        flag_filt =0;
    else
        flag_filt =1;
    end
    N = numel(waveform);
    t = (0:N-1).';
    rot = exp(1j * (2*pi*df*t/fs));
    rx_bb = waveform .* rot;
    if flag_filt
      rx_bb = filtfilt(Hd.Numerator,1,rx_bb);
    end
end