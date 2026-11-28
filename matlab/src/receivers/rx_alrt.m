function [dec, L_alrt] = rx_alrt(Y, alpha_c, gamma_c, alrt_cfg)
% RX_ALRT Bayesian / Average Likelihood Ratio Test over unknown (A, phi).
%   Integrates joint likelihood over discrete prior on A and uniform prior
%   on carrier phase phi using log-sum-exp for numerical stability.

    M = size(Y, 2);
    A_grid    = alrt_cfg.A_grid;
    A_weights = alrt_cfg.A_weights / sum(alrt_cfg.A_weights);
    n_phi     = alrt_cfg.n_phi;

    phi_B_grid = linspace(0, pi, n_phi + 1);
    phi_B_grid(end) = [];
    nB = numel(A_grid) * numel(phi_B_grid);

    phi_Q_grid = linspace(0, pi/2, max(8, round(n_phi / 2)) + 1);
    phi_Q_grid(end) = [];
    nQ = numel(A_grid) * numel(phi_Q_grid);

    log_terms_B = zeros(nB, M);
    idx = 0;
    for ia = 1:numel(A_grid)
        wA = log(A_weights(ia));
        for ip = 1:numel(phi_B_grid)
            idx = idx + 1;
            [log_pB, ~] = log_likelihood_hypotheses(Y, A_grid(ia), phi_B_grid(ip), alpha_c, gamma_c, 'B');
            log_terms_B(idx, :) = sum(log_pB, 1) + wA - log(numel(phi_B_grid));
        end
    end

    log_terms_Q = zeros(nQ, M);
    idx = 0;
    for ia = 1:numel(A_grid)
        wA = log(A_weights(ia));
        for ip = 1:numel(phi_Q_grid)
            idx = idx + 1;
            [~, log_pQ] = log_likelihood_hypotheses(Y, A_grid(ia), phi_Q_grid(ip), alpha_c, gamma_c, 'Q');
            log_terms_Q(idx, :) = sum(log_pQ, 1) + wA - log(numel(phi_Q_grid));
        end
    end

    mB = max(log_terms_B, [], 1);
    log_marg_B = mB + log(sum(exp(log_terms_B - mB), 1));

    mQ = max(log_terms_Q, [], 1);
    log_marg_Q = mQ + log(sum(exp(log_terms_Q - mQ), 1));

    L_alrt = log_marg_Q - log_marg_B;
    dec = (L_alrt > 0);
end
