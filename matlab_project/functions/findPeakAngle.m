function [angle_deg, Pdb] = findPeakAngle(f, d, phase_n, theta_scan, W, Le)
%FINDPEAKANGLE  Locate the main-beam direction (deg) of the array pattern
%   at frequency f, over the supplied scan grid theta_scan (radians).

    Pdb = totalPatternDB(f, d, phase_n, theta_scan, W, Le);
    [~, idx] = max(Pdb);
    angle_deg = rad2deg(theta_scan(idx));
end
