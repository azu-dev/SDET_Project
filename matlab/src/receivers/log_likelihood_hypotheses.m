function [log_pB, log_pQ] = log_likelihood_hypotheses(Y, A, phi, alpha_c, gamma_c)
% LOG_LIKELIHOOD_HYPOTHESES Per-sample log-likelihoods under H_B and H_Q.
%   Y       : N x M complex observation matrix
%   A       : Scalar amplitude (> 0)
%   phi     : Scalar carrier phase (rad)
%   alpha_c : S-alpha-S characteristic exponent
%   gamma_c : S-alpha-S scale parameter
%
%   Outputs:
%     log_pB : N x M matrix of log p_B(Y_k | A, phi)
%     log_pQ : N x M matrix of log p_Q(Y_k | A, phi)

    % BPSK constellation: {-A*exp(j*phi), +A*exp(j*phi)}
    sB1 = A * exp(1j * phi);
    sB2 = -sB1;
    lpB1 = complex_sas_logpdf(Y, sB1, alpha_c, gamma_c);
    lpB2 = complex_sas_logpdf(Y, sB2, alpha_c, gamma_c);
    mB = max(lpB1, lpB2);
    log_pB = mB + log(0.5 * (exp(lpB1 - mB) + exp(lpB2 - mB)));

    % QPSK constellation: A*exp(j*(phi + pi/4 + m*pi/2)), m = 0..3
    sQ = A * exp(1j * (phi + pi/4 + (0:3) * pi/2));
    lpQ_all = zeros([size(Y), 4]);
    for m = 1:4
        lpQ_all(:, :, m) = complex_sas_logpdf(Y, sQ(m), alpha_c, gamma_c);
    end
    mQ = max(lpQ_all, [], 3);
    log_pQ = mQ + log(0.25 * sum(exp(lpQ_all - mQ), 3));
end
