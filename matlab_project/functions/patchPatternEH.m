function [FE, FH] = patchPatternEH(f, W, Le, theta)
%PATCHPATTERNEH  Normalized E-plane and H-plane radiation patterns of a
%   rectangular microstrip patch, from the classic two-slot cavity model
%   (the patch is modeled as two radiating slots of width W separated by
%   the effective length Le; see Balanis, "Antenna Theory," Sec. 14.2).
%   Closed-form, no EM simulator required -- this is the standard
%   analytical approximation used throughout the microstrip antenna
%   literature for first-pass pattern prediction.
%
%   [FE, FH] = PATCHPATTERNEH(f, W, Le, theta)
%     f     - frequency, Hz
%     W     - patch width, m
%     Le    - effective patch length (slot separation), m
%     theta - observation angle(s) from broadside, radians
%
%   FE - E-plane pattern (plane containing the two slots / resonant
%        length): two-element in-phase array factor of the slots.
%   FH - H-plane pattern (plane containing the slot width): aperture
%        (sinc) pattern of a single slot times the cos(theta) obliquity
%        factor. This is the pattern used as the ARRAY ELEMENT FACTOR
%        when patches are placed side-by-side to form a steerable linear
%        array (array axis along the H-plane direction).

    c  = 299792458;
    k0 = 2*pi*f/c;

    % --- E-plane: two-slot array factor ---
    FE = abs(cos((k0*Le/2) .* sin(theta)));

    % --- H-plane: single-slot aperture (sinc) pattern x obliquity ---
    X = (k0*W/2) .* sin(theta);
    sinc_term = ones(size(X));
    nz = (X ~= 0);
    sinc_term(nz) = sin(X(nz)) ./ X(nz);
    FH = abs(cos(theta) .* sinc_term);
end
