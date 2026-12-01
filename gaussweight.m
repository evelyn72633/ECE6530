
function W = gaussweight(fc, sigma, f)
% GAUSSWEIGHT Computes Gaussian weighting for musical frequencies.
%
% Inputs:
%   fc    - Center frequency in Hz
%   sigma - Width parameter of the Gaussian
%   f     - Vector of frequencies in Hz
%
% Output:
%   W     - Gaussian weighting at each frequency

W = exp(-((log2(f) - log2(fc)).^2) / (2*sigma^2));

end
