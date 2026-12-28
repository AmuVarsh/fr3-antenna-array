function AF = arrayFactor(f, d, phase_n, theta)
%ARRAYFACTOR  Complex array factor of a uniform linear array.
%   AF = ARRAYFACTOR(f, d, phase_n, theta)
%
%   f        - frequency (Hz), scalar
%   d        - element spacing (m), scalar
%   phase_n  - 1xN vector of per-element EXCITATION phase (radians)
%              (this is the phase you command the feed network to apply)
%   theta    - vector of observation angles (radians), broadside = 0
%
%   Returns AF, same size as theta.
%
%   Model: N isotropic-like radiators spaced d apart along x, each fed
%   with phase_n(n). The free-space wavenumber k = 2*pi*f/c sets how much
%   *spatial* phase one element picks up relative to its neighbour for a
%   wave arriving/leaving at angle theta. Beam squint shows up here
%   because k depends on f but phase_n (if phase-shift-only) does not.

    c = 299792458;
    k = 2*pi*f/c;
    N = numel(phase_n);
    n = (0:N-1).';

    % theta as row, n as column -> N x length(theta) matrix, sum over N
    spatial = k*d*(n*sin(theta(:).'));        % N x Ntheta
    total   = spatial + phase_n(:);           % broadcast add phase_n (Nx1)
    AF      = sum(exp(1j*total), 1);          % 1 x Ntheta
end
