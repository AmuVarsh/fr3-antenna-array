%% main_beam_squint_ISAC.m
% FR3 Wideband Array with Beam-Squint Mitigation for Vehicular 6G ISAC
% ------------------------------------------------------------------
% Fully standalone, analytical MATLAB project -- no EM simulator
% required. Every number here is produced by closed-form antenna theory
% and array theory, computed and plotted by this script:
%
%   STAGE 1 - Element design:    standard microstrip patch synthesis
%                                 equations (transmission-line/cavity
%                                 model) solve for the patch geometry at
%                                 the design frequency, with a built-in
%                                 self-consistency check.
%   STAGE 2 - Element pattern:   the classic two-slot cavity-model E- and
%                                 H-plane radiation patterns of that
%                                 patch (closed form, frequency-dependent).
%   STAGE 3 - Array + squint:    an N-element linear array of these
%                                 patches is steered by (a) phase-shift
%                                 only, (b) ideal true-time-delay (TTD),
%                                 and (c) TTD through a realistic 5-bit
%                                 digital phase shifter, swept across the
%                                 operating band.
%   STAGE 4 - ISAC metrics:      beam-pointing error is converted into a
%                                 radar position error (sensing) and a
%                                 link gain loss (communication).
%
% Design point: Rogers RT/duroid 5880 (er = 2.2, h = 1.575 mm),
% fc = 7.5 GHz, operating band 7.0-8.5 GHz -- representative FR3-band
% parameters for a vehicular 6G ISAC array.
%
% Run this file directly (F5 or `run main_beam_squint_ISAC`). It will:
%   - print the patch design + a results table to the Command Window
%   - save results/patch_design.txt and results/results_table.csv
%   - save 6 figures into figures/
%
% Author: Karthik -- Antenna & Microwave Engineering course project
% ------------------------------------------------------------------

clear; clc; close all;
addpath('functions');

if ~exist('figures','dir');  mkdir figures;  end
if ~exist('results','dir');  mkdir results;  end

c = 299792458;                   % speed of light, m/s

%% ================= STAGE 1: Analytical patch design =================
fc = 7.5e9;                      % design / resonant frequency
er = 2.2;                        % Rogers RT/duroid 5880
h  = 1.575e-3;                   % substrate thickness, m

geom = designPatch(fc, er, h);

fprintf('=== STAGE 1: Patch synthesis (RT/duroid 5880, er=%.2f, h=%.3f mm, fc=%.2f GHz) ===\n', er, h*1e3, fc/1e9);
fprintf('  Width  W        = %.3f mm\n', geom.W*1e3);
fprintf('  Length L         = %.3f mm\n', geom.L*1e3);
fprintf('  Fringing dL      = %.3f mm (each end)\n', geom.dL*1e3);
fprintf('  Effective Le     = %.3f mm\n', geom.Le*1e3);
fprintf('  eps_eff          = %.4f\n', geom.eps_eff);
fprintf('  Self-check: resonant freq recomputed from L = %.4f GHz (target %.2f GHz)\n\n', geom.fr_check/1e9, fc/1e9);

fid = fopen('results/patch_design.txt','w');
fprintf(fid, 'Patch synthesis (two-slot/transmission-line model)\n');
fprintf(fid, 'Substrate: RT/duroid 5880, er=%.2f, h=%.3f mm\n', er, h*1e3);
fprintf(fid, 'Design frequency fc = %.2f GHz\n\n', fc/1e9);
fprintf(fid, 'W        = %.4f mm\n', geom.W*1e3);
fprintf(fid, 'L        = %.4f mm\n', geom.L*1e3);
fprintf(fid, 'dL       = %.4f mm\n', geom.dL*1e3);
fprintf(fid, 'Le       = %.4f mm\n', geom.Le*1e3);
fprintf(fid, 'eps_eff  = %.4f\n', geom.eps_eff);
fprintf(fid, 'fr_check = %.4f GHz\n', geom.fr_check/1e9);
fclose(fid);

W  = geom.W;
Le = geom.Le;

%% ================= STAGE 2: Standalone element pattern =================
theta_scan = deg2rad(linspace(-90, 90, 3601));

[FE, FH] = patchPatternEH(fc, W, Le, theta_scan);
FE_db = 20*log10(max(FE,1e-6));
FH_db = 20*log10(max(FH,1e-6));

figure('Color','w','Position',[100 100 760 520]);
plot(rad2deg(theta_scan), FE_db, 'LineWidth', 2, 'DisplayName','E-plane'); hold on;
plot(rad2deg(theta_scan), FH_db, 'LineWidth', 2, 'DisplayName','H-plane');
xlim([-90 90]); ylim([-30 0]); grid on;
xlabel('Angle from broadside (deg)'); ylabel('Normalized pattern (dB)');
title(sprintf('Single-element patch pattern @ %.2f GHz (two-slot cavity model)', fc/1e9));
legend('Location','south');
saveas(gcf, 'figures/fig0_element_pattern.png');

%% ================= STAGE 3: Array of these elements + squint study =================
fmin = 7.0e9;  fmax = 8.5e9;
freqs = linspace(fmin, fmax, 7);     % 7 pts: 7.00:0.25:8.50 GHz

N  = 8;                              % elements in the linear array
d  = c/(2*fmax);                     % lambda/2 spacing at the HIGHEST
                                      % sweep frequency (avoids grating
                                      % lobes across the whole band)
assert(d > W, 'Element spacing must exceed patch width W for a physically realizable array.');

theta0_deg = 25;                     % target steering angle
theta0     = deg2rad(theta0_deg);

bits = 5;                            % realistic digital phase-shifter resolution
R_radar = 50;                        % m, example automotive radar range (ISAC sensing metric)

fprintf('=== STAGE 3: Array (N=%d, d=%.3f mm > W=%.3f mm -> no element overlap) ===\n', N, d*1e3, W*1e3);
fprintf('Target steering angle theta0 = %.1f deg, sweep %.2f-%.2f GHz\n\n', theta0_deg, fmin/1e9, fmax/1e9);

n_idx = (0:N-1);

% Case A: phase-shift-only (phase computed once at fc, reused unchanged)
k0 = 2*pi*fc/c;
phase_fixed = -k0*d*n_idx*sin(theta0);

% Case B: ideal TTD (one fixed physical delay, re-expressed as phase at
% each swept frequency -- this is what keeps the phase/frequency ratio,
% and therefore the beam angle, constant)
delta_t = d*sin(theta0)/c;
ttdPhase = @(f) -2*pi*f*n_idx*delta_t;

% Case C: TTD through a realistic 5-bit phase-shifter bank
nF = numel(freqs);
angA = zeros(1,nF); angB = zeros(1,nF); angC = zeros(1,nF);
errA = zeros(1,nF); errB = zeros(1,nF); errC = zeros(1,nF);
posA = zeros(1,nF); posB = zeros(1,nF); posC = zeros(1,nF);
gA   = zeros(1,nF); gB   = zeros(1,nF); gC   = zeros(1,nF);

for i = 1:nF
    f = freqs(i);

    pA = phase_fixed;
    pB = ttdPhase(f);
    pC = arrayfun(@(p) quantizePhaseDeg(p, bits), pB);

    angA(i) = findPeakAngle(f, d, pA, theta_scan, W, Le);
    angB(i) = findPeakAngle(f, d, pB, theta_scan, W, Le);
    angC(i) = findPeakAngle(f, d, pC, theta_scan, W, Le);

    errA(i) = angA(i) - theta0_deg;
    errB(i) = angB(i) - theta0_deg;
    errC(i) = angC(i) - theta0_deg;

    posA(i) = R_radar*tand(errA(i));
    posB(i) = R_radar*tand(errB(i));
    posC(i) = R_radar*tand(errC(i));

    gA(i) = gainAtAngleDB(f, d, pA, theta0, theta_scan, W, Le);
    gB(i) = gainAtAngleDB(f, d, pB, theta0, theta_scan, W, Le);
    gC(i) = gainAtAngleDB(f, d, pC, theta0, theta_scan, W, Le);
end

%% ---------------- Print + save results table ----------------
fprintf('%8s | %-28s | %-28s | %-28s\n', 'Freq', 'Phase-shift only', 'TTD (ideal)', 'TTD (5-bit quantized)');
fprintf('%8s | %6s %7s %8s | %6s %7s %8s | %6s %7s %8s\n', ...
    '(GHz)','ang','err','gainLoss','ang','err','gainLoss','ang','err','gainLoss');
for i = 1:nF
    fprintf('%8.2f | %+6.2f %+7.2f %8.2f | %+6.2f %+7.2f %8.2f | %+6.2f %+7.2f %8.2f\n', ...
        freqs(i)/1e9, angA(i), errA(i), -gA(i), angB(i), errB(i), -gB(i), angC(i), errC(i), -gC(i));
end

T = table(freqs.'/1e9, angA.', errA.', posA.', -gA.', angB.', errB.', posB.', -gB.', angC.', errC.', posC.', -gC.', ...
    'VariableNames', {'Freq_GHz','PhaseShift_Angle_deg','PhaseShift_Err_deg','PhaseShift_PosErr_m','PhaseShift_GainLoss_dB', ...
                      'TTD_Angle_deg','TTD_Err_deg','TTD_PosErr_m','TTD_GainLoss_dB', ...
                      'TTD5bit_Angle_deg','TTD5bit_Err_deg','TTD5bit_PosErr_m','TTD5bit_GainLoss_dB'});
writetable(T, 'results/results_table.csv');
fprintf('\nSaved results/results_table.csv and results/patch_design.txt\n\n');

%% ---------------- FIGURE 1: Beam angle vs frequency (the squint plot) ----------------
figure('Color','w','Position',[100 100 760 520]);
plot(freqs/1e9, angA, '-o', 'LineWidth', 2, 'DisplayName','Phase-shift only (squints)'); hold on;
plot(freqs/1e9, angB, '-s', 'LineWidth', 2, 'DisplayName','TTD (ideal, squint-free)');
plot(freqs/1e9, angC, '-^', 'LineWidth', 1.5, 'DisplayName','TTD (5-bit quantized)');
yline(theta0_deg, 'k--', 'Target angle', 'LineWidth', 1.2);
xlabel('Frequency (GHz)'); ylabel('Measured beam angle (deg)');
title(sprintf('Beam squint vs. TTD correction (N=%d, d=%.1f mm, target=%.0f^\\circ)', N, d*1e3, theta0_deg));
legend('Location','best'); grid on;
saveas(gcf, 'figures/fig1_beam_angle_vs_freq.png');

%% ---------------- FIGURE 2: Pointing error vs frequency ----------------
figure('Color','w','Position',[100 100 760 520]);
plot(freqs/1e9, errA, '-o', 'LineWidth', 2, 'DisplayName','Phase-shift only'); hold on;
plot(freqs/1e9, errB, '-s', 'LineWidth', 2, 'DisplayName','TTD (ideal)');
plot(freqs/1e9, errC, '-^', 'LineWidth', 1.5, 'DisplayName','TTD (5-bit quantized)');
yline(0,'k:');
xlabel('Frequency (GHz)'); ylabel('Pointing error (deg)');
title('Pointing error across the sweep band');
legend('Location','best'); grid on;
saveas(gcf, 'figures/fig2_pointing_error_vs_freq.png');

%% ---------------- FIGURE 3: ISAC sensing cost -- position error vs frequency ----------------
figure('Color','w','Position',[100 100 760 520]);
plot(freqs/1e9, posA, '-o', 'LineWidth', 2, 'DisplayName','Phase-shift only'); hold on;
plot(freqs/1e9, posB, '-s', 'LineWidth', 2, 'DisplayName','TTD (ideal)');
plot(freqs/1e9, posC, '-^', 'LineWidth', 1.5, 'DisplayName','TTD (5-bit quantized)');
yline(0,'k:');
xlabel('Frequency (GHz)'); ylabel(sprintf('Radar position error at R=%d m (meters)', R_radar));
title('ISAC sensing-side cost of beam squint');
legend('Location','best'); grid on;
saveas(gcf, 'figures/fig3_ISAC_position_error.png');

%% ---------------- FIGURE 4: ISAC comm cost -- gain loss vs frequency ----------------
figure('Color','w','Position',[100 100 760 520]);
plot(freqs/1e9, -gA, '-o', 'LineWidth', 2, 'DisplayName','Phase-shift only'); hold on;
plot(freqs/1e9, -gB, '-s', 'LineWidth', 2, 'DisplayName','TTD (ideal)');
plot(freqs/1e9, -gC, '-^', 'LineWidth', 1.5, 'DisplayName','TTD (5-bit quantized)');
yline(0,'k:');
xlabel('Frequency (GHz)'); ylabel('Gain loss at target angle (dB)');
title('ISAC comm-side cost of beam squint (link budget penalty)');
legend('Location','best'); grid on;
saveas(gcf, 'figures/fig4_ISAC_gain_loss.png');

%% ---------------- FIGURE 5: Full array patterns at band edges + center ----------------
figure('Color','w','Position',[100 100 900 560]);
f_show = [fmin, fc, fmax];
labels = {'7.0 GHz (low edge)','7.5 GHz (fc)','8.5 GHz (high edge)'};
tiledlayout(1,2);

nexttile;
hold on;
for i = 1:numel(f_show)
    Pdb = totalPatternDB(f_show(i), d, phase_fixed, theta_scan, W, Le);
    plot(rad2deg(theta_scan), Pdb, 'LineWidth', 1.6, 'DisplayName', labels{i});
end
xline(theta0_deg,'k--','HandleVisibility','off');
xlim([-90 90]); ylim([-40 0]); grid on;
xlabel('Angle (deg)'); ylabel('Normalized pattern (dB)');
title('Phase-shift-only: pattern squints with frequency');
legend('Location','southoutside');

nexttile;
hold on;
for i = 1:numel(f_show)
    pB_i = ttdPhase(f_show(i));
    Pdb = totalPatternDB(f_show(i), d, pB_i, theta_scan, W, Le);
    plot(rad2deg(theta_scan), Pdb, 'LineWidth', 1.6, 'DisplayName', labels{i});
end
xline(theta0_deg,'k--','HandleVisibility','off');
xlim([-90 90]); ylim([-40 0]); grid on;
xlabel('Angle (deg)'); ylabel('Normalized pattern (dB)');
title('TTD: pattern stays locked on target across frequency');
legend('Location','southoutside');

saveas(gcf, 'figures/fig5_radiation_patterns.png');

fprintf('All figures saved to figures/. Done.\n');
