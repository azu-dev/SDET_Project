function th = run_theory(cfg, K, n_theta, n_r)
% RUN_THEORY Analytical (semi-analytic) predictions of E_min.
%   Computes, without any receiver Monte Carlo:
%     1. ML-LRT  : E_min(N, SNR) from the CLT condition
%                  mu(c)/sigma(c) >= Phi^{-1}(eta)/sqrt(N)
%     2. SPRT    : E_min(SNR) from Wald's approximation
%                  2*mu(c)/sigma(c)^2 >= ln(eta/(1-eta))/b   (no N!)
%                  and E[N_stop] ~ (eta*b - (1-eta)*b)/mu
%     3. GLRT/ALRT: large-N floor E_inf at 5 dB for the pure-Q symmetric
%                  attack (QPSK best fit must beat BPSK best fit)
%     4. Low SNR : per-sample advantage of the pure-Q attack at -5 dB
%   Here c = A + delta is the perturbed +A symbol (the -A symbol is moved to
%   -c), mu and sigma are the mean and standard deviation of the per-sample
%   log-likelihood ratio Z = log p_Q(c+W)/p_B(c+W), computed by averaging
%   over K noise samples. See the report appendix for the derivations.

    if nargin < 1 || isempty(cfg), cfg = default_config(); end
    if nargin < 2 || isempty(K), K = 30000; end
    if nargin < 3 || isempty(n_theta), n_theta = 25; end
    if nargin < 4 || isempty(n_r), n_r = 50; end

    A = cfg.A; alpha_c = cfg.alpha_c; eta = cfg.eta;
    z_eta = sqrt(2) * erfinv(2 * eta - 1);                  % Phi^{-1}(eta)
    b     = log((1 - cfg.sprt.beta_err) / cfg.sprt.alpha_err);  % SPRT threshold
    k_req = log(eta / (1 - eta)) / b;                        % Wald condition

    rng(7, 'twister');
    W1 = sas_rnd(alpha_c, 1, [1, K]) + 1j * sas_rnd(alpha_c, 1, [1, K]);  % unit-scale noise

    thetas = linspace(0, pi, n_theta);       % direction of delta (upper half-plane;
    rs     = linspace(0.02, 1.2, n_r);       % the lower half follows by symmetry)

    %% 1-2. ML-LRT and SPRT
    snr_list = cfg.exp2.snr_list;
    N_list   = cfg.exp1.N_list;
    th.ml_snr   = nan(1, numel(snr_list));   % ML-LRT, N = exp2.N
    th.sprt_snr = nan(1, numel(snr_list));
    th.sprt_nstop_snr = nan(1, numel(snr_list));
    th.ml_Einf_snr = nan(1, numel(snr_list));
    th.ml_N     = nan(1, numel(N_list));     % ML-LRT, SNR = exp1.snr_nom_db
    for is = 1:numel(snr_list)
        gamma_c = snr_to_gamma(snr_list(is), A);
        [MU, SG] = mu_sigma_table(A, thetas, rs, gamma_c, W1, alpha_c);
        th.ml_snr(is)     = min_energy(MU ./ SG, z_eta / sqrt(cfg.exp2.N), rs);
        th.ml_Einf_snr(is) = min_energy(MU, 0, rs);
        [th.sprt_snr(is), i_best, j_best] = min_energy(2 * MU ./ SG.^2, k_req, rs);
        if ~isnan(th.sprt_snr(is))
            th.sprt_nstop_snr(is) = (eta * b - (1 - eta) * b) / MU(i_best, j_best);
        end
        if snr_list(is) == cfg.exp1.snr_nom_db
            for iN = 1:numel(N_list)
                th.ml_N(iN) = min_energy(MU ./ SG, z_eta / sqrt(N_list(iN)), rs);
            end
            th.ml_Einf_N = th.ml_Einf_snr(is);
        end
        fprintf('SNR = %3d dB : ML-LRT %.4f | SPRT (Wald) %.4f, E[N_stop] ~ %.1f | ML E_inf %.4f\n', ...
            snr_list(is), th.ml_snr(is), th.sprt_snr(is), th.sprt_nstop_snr(is), th.ml_Einf_snr(is));
    end
    fprintf('ML-LRT at %g dB vs N: %s\n', cfg.exp1.snr_nom_db, sprintf('%.4f ', th.ml_N));

    %% 3. GLRT / ALRT large-N floor at the Experiment 1 SNR (pure-Q symmetric attack)
    gamma_c = snr_to_gamma(cfg.exp1.snr_nom_db, A);
    q_grid  = 0.40:0.02:0.70;
    th.glrt_floor = floor_energy(q_grid, A, gamma_c, W1, alpha_c, cfg.glrt.A_grid, cfg.glrt.n_phi);
    th.alrt_floor = floor_energy(q_grid, A, gamma_c, W1, alpha_c, cfg.alrt.A_grid, cfg.alrt.n_phi);
    fprintf('Large-N floor at %g dB: GLRT %.3f | ALRT %.3f\n', cfg.exp1.snr_nom_db, th.glrt_floor, th.alrt_floor);

    %% 4. Low SNR: per-sample advantage of the pure-Q attack at -5 dB
    gamma_c = snr_to_gamma(-5, A);
    th.lowsnr_q   = [0.6, 1.0, 1.4];
    th.lowsnr_gap = arrayfun(@(q) large_n_gap(q, A, gamma_c, W1, alpha_c, cfg.glrt.A_grid, cfg.glrt.n_phi), th.lowsnr_q);
    fprintf('Per-sample advantage at -5 dB (GLRT, pure-Q shift q = %s): %s\n', ...
        sprintf('%.1f ', th.lowsnr_q), sprintf('%+.3f ', th.lowsnr_gap));

    save(fullfile(cfg.results_dir, 'theory.mat'), 'th');
end

function [MU, SG] = mu_sigma_table(A, thetas, rs, gamma_c, W1, alpha_c)
    MU = zeros(numel(thetas), numel(rs));
    SG = zeros(size(MU));
    for i = 1:numel(thetas)
        for j = 1:numel(rs)
            c = A + rs(j) * exp(1j * thetas(i));
            [lpB, lpQ] = log_likelihood_hypotheses(c + gamma_c * W1, A, 0, alpha_c, gamma_c);
            z = lpQ - lpB;
            MU(i, j) = mean(z);
            SG(i, j) = std(z);
        end
    end
end

function [E, i_best, j_best] = min_energy(R, thr, rs)
    % Smallest |delta|^2 over directions such that R >= thr, using the first
    % crossing along each direction (linear interpolation in r).
    E = NaN; i_best = NaN; j_best = NaN; best = inf;
    for i = 1:size(R, 1)
        j = find(R(i, :) >= thr, 1, 'first');
        if isempty(j), continue; end
        if j == 1
            r = rs(1);
        else
            r = rs(j - 1) + (thr - R(i, j - 1)) * (rs(j) - rs(j - 1)) / (R(i, j) - R(i, j - 1));
        end
        if r^2 < best
            best = r^2; E = r^2; i_best = i; j_best = j;
        end
    end
end

function gap = large_n_gap(q, A, gamma_c, W1, alpha_c, A_grid, n_phi)
    % (1/N) of the GLRT statistic as N -> infinity, for both symbols shifted
    % by +jq (half the samples from +A, half from -A).
    K2 = floor(numel(W1) / 2);
    Y  = [A + 1j * q + gamma_c * W1(1:K2), -A + 1j * q + gamma_c * W1(K2 + 1:2 * K2)];
    phi_B = linspace(0, pi, n_phi + 1);              phi_B(end) = [];
    phi_Q = linspace(0, pi/2, max(8, round(n_phi / 2)) + 1); phi_Q(end) = [];
    LB = -inf; LQ = -inf;
    for a = A_grid
        for p = phi_B
            [lpB, ~] = log_likelihood_hypotheses(Y, a, p, alpha_c, gamma_c, 'B');
            LB = max(LB, mean(lpB));
        end
        for p = phi_Q
            [~, lpQ] = log_likelihood_hypotheses(Y, a, p, alpha_c, gamma_c, 'Q');
            LQ = max(LQ, mean(lpQ));
        end
    end
    gap = LQ - LB;
end

function E = floor_energy(q_grid, A, gamma_c, W1, alpha_c, A_grid, n_phi)
    % Smallest pure-Q shift q with a positive large-N gap; energy = q^2.
    E = NaN; g_prev = NaN;
    for k = 1:numel(q_grid)
        g = large_n_gap(q_grid(k), A, gamma_c, W1, alpha_c, A_grid, n_phi);
        if g > 0
            if k == 1
                q0 = q_grid(1);
            else
                q0 = q_grid(k - 1) + (0 - g_prev) * (q_grid(k) - q_grid(k - 1)) / (g - g_prev);
            end
            E = q0^2;
            return;
        end
        g_prev = g;
    end
end
