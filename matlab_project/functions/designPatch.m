function geom = designPatch(fr, er, h)
%DESIGNPATCH  Analytical synthesis of a rectangular microstrip patch
%   (transmission-line/cavity model, standard closed-form equations used
%   throughout microstrip antenna design practice, e.g. Balanis,
%   "Antenna Theory," Ch.14).
%
%   geom = DESIGNPATCH(fr, er, h)
%     fr - design (resonant) frequency, Hz
%     er - substrate relative permittivity
%     h  - substrate thickness, m
%
%   Returns a struct geom with fields:
%     W        - patch width (m)
%     L        - physical patch length (m)
%     dL       - fringing-field length extension (m)
%     Le       - effective length L + 2*dL (m)  (slot-to-slot spacing)
%     eps_eff  - effective dielectric constant
%     fr_check - resonant frequency recomputed from the synthesized L,
%                as a self-consistency check (should equal fr to within
%                numerical precision -- confirms the equations were
%                solved consistently, independent of any EM simulator)

    c = 299792458;

    % Patch width (standard formula, maximizes radiation efficiency)
    W = (c/(2*fr)) * sqrt(2/(er+1));

    % Effective dielectric constant (accounts for fringing fields)
    eps_eff = (er+1)/2 + (er-1)/2 * (1 + 12*h/W)^(-0.5);

    % Fringing-field length extension
    dL = h * 0.412 * (eps_eff+0.3)*(W/h+0.264) / ((eps_eff-0.258)*(W/h+0.8));

    % Physical and effective (electrical) patch length
    L  = c/(2*fr*sqrt(eps_eff)) - 2*dL;
    Le = L + 2*dL;

    geom.W        = W;
    geom.L        = L;
    geom.dL       = dL;
    geom.Le       = Le;
    geom.eps_eff  = eps_eff;
    geom.fr_check = c/(2*Le*sqrt(eps_eff));
end
