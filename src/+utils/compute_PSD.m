function [psd, f] = compute_PSD(data_in, fs, win_size, nfft)
% Compute Welch estimation of Power Spectrum Density.
% Inputs:
%       data_in  - input data;
%       fs       - sample rate, [Hz];
%       win_size - window length;
%       nfft     - number of points for FFT.
% Outputs:
%       psd - vector of PSD coefficients;
%       f   - vector of frequencies.
arguments
    data_in  (1, :) {mustBeNumeric}
    fs       (1, 1) {mustBeNumeric, mustBePositive}
    win_size (1, 1) {mustBeInteger, mustBePositive} = 1024
    nfft     (1, 1) {mustBeInteger, mustBePositive} = 4096
end

window   = blackman(win_size);
[psd, f] = pwelch(data_in, window, round(win_size * 0.6), nfft, fs, 'centered', 'power');

end