function res = optimize_perturbation(rx_name, N, gamma_c, cfg, seed, warm_d)
% OPTIMIZE_PERTURBATION Find minimum-energy (delta_+, delta_-) with ASR >= eta.
%   Uses Common Random Numbers (CRN) across:
%     Stage 1: Multi-start radial scan + bisection along 6 canonical
%              directions, plus optional warm-start directions
%     Stage 2: 4D Nelder-Mead (fminsearch) refinement with penalty + radial polish
%     Stage 3: Independent Monte Carlo verification
%     Stage 4: If verification falls below eta, increase the radius on the
%              verification batch and re-verify on a second fresh batch
%
%   warm_d (optional) : 4 x K matrix of perturbations [d+I; d+Q; d-I; d-Q]
%                       found at neighbouring settings, used as extra
%                       starting directions.
%
%   If no feasible perturbation is found within the search range,
%   res.feasible = false and res.E_min = NaN (instead of a placeholder).

    if nargin < 5 || isempty(seed), seed = 42; end
    if nargin < 6, warm_d = zeros(4, 0); end
    rng(seed, 'twister');

    A       = cfg.A;
    alpha_c = cfg.alpha_c;
    eta     = cfg.eta;
    M_opt   = cfg.mc_opt;
    r_max   = 6.0 * A;   % outer search radius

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
    % Warm-start directions from neighbouring solutions
    for k = 1:size(warm_d, 2)
        if all(isfinite(warm_d(:, k))) && norm(warm_d(:, k)) > 1e-9
            raw_dirs(end + 1, :) = warm_d(:, k).'; %#ok<AGROW>
        end
    end

    best_E = inf;
    best_d = zeros(4, 1);
    asr_max_found = 0;

    % Stage 1: Multi-start radial scan + bisection over the full radius range
    for k = 1:size(raw_dirs, 1)
        u = raw_dirs(k, :).';
        u = u / norm(u);
        [d_cand, E_cand, feasible, asr_pk] = radial_bisect(rx_name, u, 0, r_max, ...
            eta_opt, X_opt, N_opt, bits_opt, A, alpha_c, gamma_c, cfg);
        asr_max_found = max(asr_max_found, asr_pk);
        if feasible && E_cand < best_E
            best_E = E_cand;
            best_d = d_cand;
        end
    end

    if isinf(best_E)
        % No direction reached eta_opt anywhere in [0, r_max]: report infeasible
        res = pack_result(rx_name, N, gamma_c, nan(4, 1), NaN, NaN, false, asr_max_found, false);
        return;
    end

    % Stage 2: 4D fminsearch refinement around best_d
    penalty_scale = 20.0 * max(1.0, best_E);
    obj_fn = @(d) penalized_obj(d, rx_name, eta_opt, penalty_scale, ...
        X_opt, N_opt, bits_opt, A, alpha_c, gamma_c, cfg);

    opts = optimset('Display', 'off', 'MaxFunEvals', 25, 'TolX', 2e-2, 'TolFun', 2e-3);
    d_ref = fminsearch(obj_fn, best_d, opts);

    if norm(d_ref) > 1e-9
        u_ref = d_ref / norm(d_ref);
        [d_pol, E_pol, feas_pol] = radial_bisect(rx_name, u_ref, 0, 1.5 * norm(d_ref), ...
            eta_opt, X_opt, N_opt, bits_opt, A, alpha_c, gamma_c, cfg);
        if feas_pol && E_pol < best_E
            best_E = E_pol;
            best_d = d_pol;
        end
    end

    % Stage 3: Independent Monte Carlo verification
    [X_eval, N_eval, bits_eval] = fresh_batch(seed + 10000, N, cfg.mc_eval, A, alpha_c, gamma_c);
    [asr_eval, mean_n_stop] = eval_attack_asr(rx_name, best_d, X_eval, N_eval, bits_eval, A, alpha_c, gamma_c, cfg);

    % Stage 4: Repair if the independent check falls short of eta.
    % Grow the radius along the same direction until the verification batch
    % reaches eta + 0.02 (about 2.5 standard errors at M = 1500), then
    % re-check on a second fresh batch so the reported ASR is still an
    % independent estimate.
    repaired = false;
    if asr_eval < eta
        u = best_d / norm(best_d);
        r0 = norm(best_d);
        [d_rep, ~, feas_rep] = radial_bisect(rx_name, u, r0, min(r_max, 2 * r0), ...
            min(0.99, eta + 0.02), X_eval, N_eval, bits_eval, A, alpha_c, gamma_c, cfg);
        if feas_rep
            best_d = d_rep;
            repaired = true;
            [X_v2, N_v2, bits_v2] = fresh_batch(seed + 20000, N, cfg.mc_eval, A, alpha_c, gamma_c);
            [asr_eval, mean_n_stop] = eval_attack_asr(rx_name, best_d, X_v2, N_v2, bits_v2, A, alpha_c, gamma_c, cfg);
        end
    end

    res = pack_result(rx_name, N, gamma_c, best_d, asr_eval, mean_n_stop, true, asr_max_found, repaired);
end

function res = pack_result(rx_name, N, gamma_c, d, asr_eval, mean_n_stop, feasible, asr_max_found, repaired)
    res.rx_name       = rx_name;
    res.N             = N;
    res.gamma_c       = gamma_c;
    res.d_opt         = d;
    res.delta_pos     = d(1) + 1j * d(2);
    res.delta_neg     = d(3) + 1j * d(4);
    res.E_min         = 0.5 * sum(d.^2);   % NaN when infeasible
    res.asr_eval      = asr_eval;
    res.mean_n_stop   = mean_n_stop;
    res.feasible      = feasible;
    res.asr_max_found = asr_max_found;    % best CRN ASR seen during the search
    res.repaired      = repaired;
end

function [X, Nz, bits] = fresh_batch(seed, N, M, A, alpha_c, gamma_c)
    rng(seed, 'twister');
    bits = rand(N, M) >= 0.5;
    X    = A * (2 * bits - 1);
    Nz   = sas_rnd(alpha_c, gamma_c, [N, M]) + 1j * sas_rnd(alpha_c, gamma_c, [N, M]);
end

function [d_sol, E_sol, feasible, asr_peak] = radial_bisect(rx_name, u, r_lo, r_hi, ...
    eta_target, X_mat, N_mat, bits, A, alpha_c, gamma_c, cfg)
    % Coarse scan over the WHOLE interval [r_lo, r_hi] (ASR(r) can be
    % non-monotonic for GLRT/ALRT), then bisect inside the first bracket.
    r_scan = linspace(max(0.05 * A, r_lo), r_hi, 24);
    r_found = [];
    r_prev  = r_lo;
    asr_peak = 0;
    for k = 1:numel(r_scan)
        [asr_k, ~] = eval_attack_asr(rx_name, r_scan(k) * u, X_mat, N_mat, bits, A, alpha_c, gamma_c, cfg);
        asr_peak = max(asr_peak, asr_k);
        if asr_k >= eta_target
            r_found = r_scan(k);
            if k > 1, r_prev = r_scan(k - 1); end
            break;
        end
    end

    if isempty(r_found)
        d_sol = nan(4, 1);
        E_sol = inf;
        feasible = false;
        return;
    end

    feasible = true;
    r_lo = r_prev;
    r_hi = r_found;
    for it = 1:8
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
