function nmse = compute_NMSE(feature, target)
% Compute Normalized Mean Squared Error.
% Inputs:
%       feature - feature data;
%       target  - target data.
% Output:
%       nmse - NMSE value.
arguments
    feature (1, :) {mustBeNumeric}
    target  (1, :) {mustBeNumeric}
end

error = feature - target;
norm  = sum(target .* conj(target));

nmse = 10 * log10(sum(error .* conj(error)) / norm);

end