function tinf = run_theory_ninf(cfg)
% RUN_THEORY_NINF Minimum attack energy as N -> infinity, for all four
% receivers under Laplacian noise, as a function of SNR.
%
%   ML-LRT : minimize |c - A|^2  s.t.  mu_L(c) >= 0
%   SPRT   : minimize |c - A|^2  s.t.  2*mu_L(c)/V_L(c) >= log(eta/(1-eta))/log(99)
%            (Wald's approximation for the SPRT with no cut-off)
%   GLRT   : minimize E  s.t.  D_B* - D_Q* >= 0  on the GLRT grid
%   ALRT   : same problem on the ALRT grid (the prior weights drop out)
%
%   ML-LRT and SPRT use the attack +A -> c, -A -> -c and the per-sample LLR
%     Z = -log 2 + g_I(y_I) + g_Q(y_Q),
%     g_I(x) = log S_a(x) - log S_A(x),  g_Q(x) = log S_a(x) + |x|/b,
%     S_d(x) = exp(-|x-d|/b) + exp(-|x+d|/b),  a = A/sqrt(2),
%   whose mean mu_L and variance V_L are 1D integrals against the Laplacian
%   density. GLRT/ALRT take the cheaper of two attack families: up+inward
%   (+-A -> +-a + j*nu) and antipodal rotation (see glrt_laplace_floor.m).
%   Results are saved to results/theory_ninf.mat.

    if nargin < 1 || isempty(cfg), cfg = default_config(); end
    A   = cfg.A;
    eta = cfg.eta;
    b_s = log((1 - cfg.sprt.beta_err) / cfg.sprt.alpha_err);
    k_sprt = log(eta / (1 - eta)) / b_s;
    snr_list = cfg.exp2.snr_list;

    tinf.snr_list = snr_list;
    tinf.E_ml   = nan(size(snr_list));
    tinf.E_sprt = nan(size(snr_list));
    fprintf('=== N -> infinity theory: ML-LRT and SPRT ===\n');
    for is = 1:numel(snr_list)
        b = snr_to_gamma(snr_list(is), A);
        stats = llr_moments_fn(A, b);
        tinf.E_ml(is)   = min_energy(@(mu, V) mu,            0,      stats, A);
        tinf.E_sprt(is) = min_energy(@(mu, V) 2 * mu ./ V,   k_sprt, stats, A);
        fprintf('  SNR = %3d dB : ML-LRT %.4f | SPRT %.4f\n', snr_list(is), tinf.E_ml(is), tinf.E_sprt(is));
    end

    fprintf('=== N -> infinity theory: GLRT ===\n');
    g = glrt_laplace_floor(cfg, 400, 31, {'gen', 'rot'}, cfg.glrt);
    fprintf('=== N -> infinity theory: ALRT ===\n');
    a = glrt_laplace_floor(cfg, 400, 31, {'gen', 'rot'}, cfg.alrt);
    tinf.E_glrt = g.E_floor;   tinf.glrt = g;
    tinf.E_alrt = a.E_floor;   tinf.alrt = a;

    save(fullfile(cfg.results_dir, 'theory_ninf.mat'), 'tinf');
end

function stats = llr_moments_fn(A, b)
    a = A / sqrt(2);
    w = linspace(-40 * b, 40 * b, 40001);
    f = exp(-abs(w) / b) / (2 * b);
    logS = @(x, d) lse(-abs(x - d) / b, -abs(x + d) / b);
    gI = @(x) logS(x, a) - logS(x, A);
    gQ = @(x) logS(x, a) + abs(x) / b;
    stats = @(c) moments(gI(real(c) + w), gQ(imag(c) + w), f, w);
end

function v = lse(p, q)
    m = max(p, q);
    v = m + log(exp(p - m) + exp(q - m));
end

function [mu, V] = moments(zI, zQ, f, w)
    muI = trapz(w, f .* zI);   muQ = trapz(w, f .* zQ);
    mu = -log(2) + muI + muQ;
    V  = trapz(w, f .* (zI - muI).^2) + trapz(w, f .* (zQ - muQ).^2);
end

function E = min_energy(crit, k, stats, A)
    % Smallest |c - A|^2 with crit(mu, V) >= k, over push directions
    % c = A + r*exp(j*theta): scan r, then bisection.
    E = inf;
    for t = linspace(pi/2, pi, 91)
        u = exp(1j * t);
        ok = @(r) feasible(crit, k, stats, A + r * u);
        r_grid = 0.01:0.01:1.2;
        for kk = 1:numel(r_grid)
            if r_grid(kk)^2 >= E, break; end
            if ok(r_grid(kk))
                lo = r_grid(max(kk - 1, 1)) * (kk > 1);  hi = r_grid(kk);
                for it = 1:20
                    m = 0.5 * (lo + hi);
                    if ok(m), hi = m; else, lo = m; end
                end
                E = min(E, hi^2);
                break;
            end
        end
    end
end

function tf = feasible(crit, k, stats, c)
    [mu, V] = stats(c);
    tf = crit(mu, V) >= k;
end
