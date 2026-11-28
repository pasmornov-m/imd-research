function acepr = compute_ACEPR(feature, target, main_bw, offsets, adj_bw, fs, win_size, nfft)
% Compute Adjacent Channel Error Power Ratio.
% Inputs:
%       feature  - feature data;
%       target   - target data;
%       main_bw  - signal bandwidth, [MHz];
%       offsets  - frequency shifts, [MHz];
%       adj_bw   - bandwidths of adjacent channels, [MHz];
%       fs       - sample rate, [Hz];
%       win_size - window length;
%       nfft     - number of points for FFT.
% Output:
%       acepr - vector of ACEPR values.
arguments
    feature  (1, :) {mustBeNumeric}
    target   (1, :) {mustBeNumeric}
    main_bw  (1, 1) {mustBeNumeric, mustBePositive}
    offsets  (1, :) {mustBeNumeric}
    adj_bw   (1, :) {mustBeNumeric, mustBePositive}
    fs       (1, 1) {mustBeNumeric, mustBePositive}
    win_size (1, 1) {mustBeInteger, mustBePositive} = 1024
    nfft     (1, 1) {mustBeInteger, mustBePositive} = 4096
end

% Arguments verification
if any(abs(offsets) > fs * 0.5e-6)
    error_id = 'ACEPR:ArgsOffset';
    exception = MException(error_id, 'Offset argument is wrong.');
    throw(exception);
end

if length(offsets) ~= length(adj_bw)
    error_id = 'ACEPR:ArgsAdjacentBandwidth';
    exception = MException(error_id, 'Offsets and adjacent bandwidths array sizes must be compatible.');
    throw(exception);
end

[psd_error, f]  = utils.compute_PSD(target - feature, fs, win_size, nfft);
[psd_target, ~] = utils.compute_PSD(target, fs, win_size, nfft);

f = f / 1e6;
f_main_ch = (f >= -main_bw * 0.5) & (f <= main_bw * 0.5);

psd_target_mask = sum(psd_target .* f_main_ch);
acepr = zeros(1, length(offsets));
for i = 1: length(offsets)
    f_IM_min = offsets(i) - adj_bw(i) * 0.5;
    f_IM_max = offsets(i) + adj_bw(i) * 0.5;
    f_IM_ch  = (f >= f_IM_min) & (f <= f_IM_max);

    psd_error_mask = sum(psd_error .* f_IM_ch);

    acepr(i) = 10 * log10(psd_error_mask / psd_target_mask);
end

end