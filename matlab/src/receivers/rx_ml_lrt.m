function [dec, L_N] = rx_ml_lrt(Y, A, alpha_c, gamma_c)
% RX_ML_LRT Fixed-sample ML-LRT with known parameters (A, phi=0, alpha_c, gamma_c).
%   Y   : N x M complex observations (columns = independent trials)
%   dec : 1 x M logical array (true = declare QPSK, false = declare BPSK)
%   L_N : 1 x M log-likelihood ratio sum_{k=1}^N log(p_Q(Y_k)/p_B(Y_k))

    [log_pB, log_pQ] = log_likelihood_hypotheses(Y, A, 0, alpha_c, gamma_c);
    L_N = sum(log_pQ - log_pB, 1);
    dec = (L_N > 0);
end
