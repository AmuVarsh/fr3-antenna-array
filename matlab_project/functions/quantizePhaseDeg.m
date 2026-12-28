function q_rad = quantizePhaseDeg(phase_rad, bits)
%QUANTIZEPHASEDEG  Round a phase (radians) onto the nearest step of a
%   real N-bit digital phase shifter (e.g. 5-bit -> 32 steps -> 11.25 deg
%   resolution), returned in radians. Models the quantization error that
%   a real switched-line / digital phase-shifter TTD bank introduces.

    levels   = 2^bits;
    step_deg = 360/levels;
    deg      = rad2deg(phase_rad);
    q_deg    = round(deg/step_deg)*step_deg;
    q_rad    = deg2rad(q_deg);
end
