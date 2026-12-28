function g_db = gainAtAngleDB(f, d, phase_n, angle_rad, theta_scan, W, Le)
%GAINATANGLEDB  Relative gain (dB, 0 dB = this configuration's own peak)
%   delivered AT a specific angle (angle_rad), e.g. the true target
%   direction theta0. This quantifies how much comm-link gain you lose
%   at the client's actual bearing because the beam drifted elsewhere.

    AF_target = arrayFactor(f, d, phase_n, angle_rad);
    EF_target = elementFactor(f, W, Le, angle_rad);
    P_target  = (abs(AF_target)*EF_target)^2;

    AF_scan = arrayFactor(f, d, phase_n, theta_scan);
    EF_scan = elementFactor(f, W, Le, theta_scan);
    P_scan  = (abs(AF_scan).*EF_scan).^2;
    P_peak  = max(P_scan);

    g_db = 10*log10(max(P_target/P_peak, 1e-12));
end
