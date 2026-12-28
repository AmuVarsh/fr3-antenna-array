function Pdb = totalPatternDB(f, d, phase_n, theta, W, Le)
%TOTALPATTERNDB  Normalized array pattern in dB = |AF|^2 * elementFactor^2,
%   normalized to its own peak (0 dB at the strongest direction of THIS
%   configuration). theta in radians. W, Le are the patch element's
%   width and effective length (from designPatch.m), used to evaluate
%   its own H-plane pattern as the element factor (elementFactor.m).

    AF = arrayFactor(f, d, phase_n, theta);
    EF = elementFactor(f, W, Le, theta);
    P  = (abs(AF).*EF).^2;
    P  = P / max(P);
    Pdb = 10*log10(max(P, 1e-12));
end
