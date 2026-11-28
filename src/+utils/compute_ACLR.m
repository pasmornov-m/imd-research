function aclr = compute_ACLR(data_in, main_bw, offsets, adj_bw, fs, nfft)
% Compute Adjacent Channel Leakage Ratio.
% Inputs:
%       data_in - input data;
%       main_bw - signal bandwidth, [MHz];
%       offsets - frequency shifts, [MHz];
%       adj_bw  - bandwidths of adjacent channels, [MHz];
%       fs      - sample rate, [Hz];
%       nfft    - number of points for FFT.
% Output:
%       aclr - vector of ACLR values.
arguments
    data_in  (1, :) {mustBeNumeric}
    main_bw  (1, 1) {mustBeNumeric, mustBePositive}
    offsets  (1, :) {mustBeNumeric}
    adj_bw   (1, :) {mustBeNumeric, mustBePositive}
    fs       (1, 1) {mustBeNumeric, mustBePositive}
    nfft     (1, 1) {mustBeInteger, mustBePositive} = 4096
end

% Arguments verification
if any(abs(offsets) > fs * 0.5e-6)
    error_id = 'ACLR:ArgsOffset';
    exception = MException(error_id, 'Offset argument is wrong.');
    throw(exception);
end

if length(offsets) ~= length(adj_bw)
    error_id = 'ACLR:ArgsAdjacentBandwidth';
    exception = MException(error_id, 'Offsets and adjacent bandwidths array sizes must be compatible.');
    throw(exception);
end

hACLR = comm.ACPR('SampleRate', fs, ...
                  'PowerUnits', 'dBW', ...
                  'MainChannelFrequency', 0, ...
                  'MainMeasurementBandwidth', main_bw, ...
                  'AdjacentChannelOffset', offsets * 1e6, ...
                  'AdjacentMeasurementBandwidth', adj_bw * 1e6, ...
                  'MainChannelPowerOutputPort', true, ...
                  'AdjacentChannelPowerOutputPort', true, ...
                  'SpectralEstimation', 'Specify window parameters', ...
                  'SegmentLength', nfft, ...
                  'OverlapPercentage', 60, ...
                  'Window', 'Blackman-Harris', ...
                  'FFTLength', 'Custom', ...
                  'CustomFFTLength', nfft);

[aclr, ~, ~] = hACLR(data_in.');

end