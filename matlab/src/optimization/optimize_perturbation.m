function res = optimize_perturbation(rx_name, N, gamma_c, cfg, seed)
% OPTIMIZE_PERTURBATION Find minimum-energy (delta_+, delta_-) with ASR >= eta.
%   Uses Common Random Numbers (CRN) across:
%     Stage 1: Multi-start 1D radial bisection along 6 canonical directions
%     Stage 2: 4D Nelder-Mead (fminsearch) refinement with penalty + radial polish
%     Stage 3: Independent Monte Carlo verification

    if nargin < 5, seed = 42; end
    rng(seed, 'twister');

    A       = cfg.A;
    alpha_c = cfg.alpha_c;
    eta     = cfg.eta;
    M_opt   = cfg.mc_opt;

    % Pre-generate CRN batch for optimization
    bits_opt = rand(N, M_opt) >= 0.5;
    X_opt    = A * (2 * bits_opt - 1);
    N_opt    = sas_rnd(alpha_c, gamma_c, [N, M_opt]) + 1j * sas_rnd(alpha_c, gamma_c, [N, M_opt]);

    % Target slightly above eta during CRN search to reduce finite-sample under-shoot
    eta_opt = min(0.99, eta + 0.015);

    % Candidate unit directions in R^4: [d_+I, d_+Q, d_-I, d_-Q]
    c45 = cos(pi/4); s45 = sin(pi/4);
    raw_dirs = [
        A*(c45 - 1),  A*s45,  A*(-c45 + 1), -A*s45;   % 1: Antipodal rotation to pi/4, -3pi/4
        A*(c45 - 1),  A*s45,  A*(-c45 + 1),  A*s45;   % 2: Symmetric upper QPSK (pi/4, 3pi/4)
        0,            A,      0,            -A;       % 3: Pure-Q antisymmetric
        0,            A,      0,             A;       % 4: Pure-Q symmetric (breaks antipodal symmetry)
        -A*0.3,       A*0.7,  A*0.3,         A*0.7;   % 5: Inward + symmetric Q shift
        -A*0.5,       A*0.5,  A*0.5,        -A*0.5    % 6: Inward + antisymmetric shift
    ];

    best_E = inf;
    best_d = zeros(4, 1);

    % Stage 1: Multi-start radial bisection
    for k = 1:size(raw_dirs, 1)
        u = raw_dirs(k, :).';
        u = u / norm(u);
        [d_cand, E_cand, feasible] = radial_bisect(rx_name, u, 0, 3.0 * A, 12, ...
            eta_opt, X_opt, N_opt, bits_opt, A, alpha_c, gamma_c, cfg);
        if feasible && E_cand < best_E
            best_E = E_cand;
            best_d = d_cand;
        end
    end

    % Fallback if none feasible at r = 3*A
    if isinf(best_E)
        u = raw_dirs(2, :).';
        u = u / norm(u);
        [best_d, best_E, ~] = radial_bisect(rx_name, u, 0, 6.0 * A, 12, ...
            eta_opt, X_opt, N_opt, bits_opt, A, alpha_c, gamma_c, cfg);
    end

    % Stage 2: 4D fminsearch refinement around best_d
    penalty_scale = 20.0 * max(1.0, best_E);
    obj_fn = @(d) penalized_obj(d, rx_name, eta_opt, penalty_scale, ...
        X_opt, N_opt, bits_opt, A, alpha_c, gamma_c, cfg);

    opts = optimset('Display', 'off', 'MaxFunEvals', 25, 'TolX', 2e-2, 'TolFun', 2e-3);
    d_ref = fminsearch(obj_fn, best_d, opts);

    if norm(d_ref) > 1e-9
        u_ref = d_ref / norm(d_ref);
        [d_pol, E_pol, feas_pol] = radial_bisect(rx_name, u_ref, 0, 1.5 * norm(d_ref), 12, ...
            eta_opt, X_opt, N_opt, bits_opt, A, alpha_c, gamma_c, cfg);
        if feas_pol && E_pol < best_E
            best_E = E_pol;
            best_d = d_pol;
        end
    end

    % Stage 3: Independent Monte Carlo verification
    rng(seed + 10000, 'twister');
    M_eval = cfg.mc_eval;
    bits_eval = rand(N, M_eval) >= 0.5;
    X_eval    = A * (2 * bits_eval - 1);
    N_eval    = sas_rnd(alpha_c, gamma_c, [N, M_eval]) + 1j * sas_rnd(alpha_c, gamma_c, [N, M_eval]);

    [asr_eval, mean_n_stop] = eval_attack_asr(rx_name, best_d, X_eval, N_eval, bits_eval, A, alpha_c, gamma_c, cfg);

    res.rx_name     = rx_name;
    res.N           = N;
    res.gamma_c     = gamma_c;
    res.d_opt       = best_d;
    res.delta_pos   = best_d(1) + 1j * best_d(2);
    res.delta_neg   = best_d(3) + 1j * best_d(4);
    res.E_min       = 0.5 * sum(best_d.^2);
    res.asr_eval    = asr_eval;
    res.mean_n_stop = mean_n_stop;
end

function [d_sol, E_sol, feasible] = radial_bisect(rx_name, u, r_lo, r_hi, n_iter, ...
    eta_target, X_mat, N_mat, bits, A, alpha_c, gamma_c, cfg)
    % Scan coarse grid first because ASR(r) can be non-monotonic for GLRT/ALRT
    r_scan = linspace(max(0.05 * A, r_lo), min(2.5 * A, r_hi), 12);
    r_found = [];
    r_prev  = r_lo;
    for k = 1:numel(r_scan)
        [asr_k, ~] = eval_attack_asr(rx_name, r_scan(k) * u, X_mat, N_mat, bits, A, alpha_c, gamma_c, cfg);
        if asr_k >= eta_target
            r_found = r_scan(k);
            if k > 1, r_prev = r_scan(k - 1); end
            break;
        end
    end

    if isempty(r_found)
        d_sol = r_hi * u;
        E_sol = 0.5 * r_hi^2;
        feasible = false;
        return;
    end

    feasible = true;
    r_lo = r_prev;
    r_hi = r_found;
    for it = 1:min(n_iter, 8)
        r_mid = 0.5 * (r_lo + r_hi);
        [asr_mid, ~] = eval_attack_asr(rx_name, r_mid * u, X_mat, N_mat, bits, A, alpha_c, gamma_c, cfg);
        if asr_mid >= eta_target
            r_hi = r_mid;
        else
            r_lo = r_mid;
        end
    end
    d_sol = r_hi * u;
    E_sol = 0.5 * r_hi^2;
end

function val = penalized_obj(d, rx_name, eta_target, pen, X_mat, N_mat, bits, A, alpha_c, gamma_c, cfg)
    E = 0.5 * sum(d.^2);
    [asr, ~] = eval_attack_asr(rx_name, d, X_mat, N_mat, bits, A, alpha_c, gamma_c, cfg);
    shortfall = max(0, eta_target - asr);
    val = E + pen * (shortfall + 10 * shortfall^2);
end
