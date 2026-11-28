function [dec, L_glrt] = rx_glrt(Y, alpha_c, gamma_c, glrt_cfg)
% RX_GLRT Generalized Likelihood Ratio Test over unknown (A, phi).
%   Maximizes joint log-likelihood separately under H_Q and H_B over
%   candidate grids of amplitude A and carrier phase phi.
%   Exploits rotational symmetry: BPSK period is pi, QPSK period is pi/2.

    M = size(Y, 2);
    A_grid = glrt_cfg.A_grid;
    n_phi  = glrt_cfg.n_phi;

    phi_B_grid = linspace(0, pi, n_phi + 1);
    phi_B_grid(end) = [];

    phi_Q_grid = linspace(0, pi/2, max(8, round(n_phi / 2)) + 1);
    phi_Q_grid(end) = [];

    max_logL_B = -inf(1, M);
    for ia = 1:numel(A_grid)
        A_val = A_grid(ia);
        for ip = 1:numel(phi_B_grid)
            [log_pB, ~] = log_likelihood_hypotheses(Y, A_val, phi_B_grid(ip), alpha_c, gamma_c, 'B');
            max_logL_B = max(max_logL_B, sum(log_pB, 1));
        end
    end

    max_logL_Q = -inf(1, M);
    for ia = 1:numel(A_grid)
        A_val = A_grid(ia);
        for ip = 1:numel(phi_Q_grid)
            [~, log_pQ] = log_likelihood_hypotheses(Y, A_val, phi_Q_grid(ip), alpha_c, gamma_c, 'Q');
            max_logL_Q = max(max_logL_Q, sum(log_pQ, 1));
        end
    end

    L_glrt = max_logL_Q - max_logL_B;
    dec = (L_glrt > 0);
end
