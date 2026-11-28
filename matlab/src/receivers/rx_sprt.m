function [dec, n_stop, S_final] = rx_sprt(Y, A, alpha_c, gamma_c, sprt_cfg)
% RX_SPRT Truncated Sequential Probability Ratio Test.
%   Accumulates per-sample LLR S_n = sum_{k=1}^n log(p_Q(Y_k)/p_B(Y_k))
%   and stops at the first n <= N where S_n >= B_th (QPSK) or S_n <= A_th (BPSK).
%   If neither threshold is crossed by n = N, truncates with S_N > 0 => QPSK.

    [N, M] = size(Y);
    alpha_err = sprt_cfg.alpha_err;
    beta_err  = sprt_cfg.beta_err;

    A_th = log(beta_err / (1 - alpha_err));
    B_th = log((1 - beta_err) / alpha_err);

    [log_pB, log_pQ] = log_likelihood_hypotheses(Y, A, 0, alpha_c, gamma_c);
    Z = log_pQ - log_pB;
    S = cumsum(Z, 1);

    dec = false(1, M);
    n_stop = repmat(N, 1, M);
    S_final = S(N, :);

    for m = 1:M
        s_col = S(:, m);
        hit = find(s_col >= B_th | s_col <= A_th, 1, 'first');
        if ~isempty(hit)
            n_stop(m) = hit;
            S_final(m) = s_col(hit);
            dec(m) = (s_col(hit) >= B_th);
        else
            dec(m) = (s_col(N) > 0);
        end
    end
end
