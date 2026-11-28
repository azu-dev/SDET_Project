function [log_pB, log_pQ] = log_likelihood_hypotheses(Y, A, phi, alpha_c, gamma_c, which)
% LOG_LIKELIHOOD_HYPOTHESES Per-sample log-likelihoods under H_B and H_Q.
%   Y       : N x M complex observation matrix
%   A       : Scalar amplitude (> 0)
%   phi     : Scalar carrier phase (rad)
%   alpha_c : S-alpha-S characteristic exponent
%   gamma_c : S-alpha-S scale parameter
%   which   : 'both' (default), 'B' or 'Q'. Only the requested hypothesis is
%             computed; the other output is returned empty. GLRT/ALRT use
%             this to avoid computing the unused hypothesis (same results,
%             less run time).
%
%   Outputs:
%     log_pB : N x M matrix of log p_B(Y_k | A, phi)
%     log_pQ : N x M matrix of log p_Q(Y_k | A, phi)

    if nargin < 6, which = 'both'; end
    log_pB = [];
    log_pQ = [];

    % BPSK constellation: {-A*exp(j*phi), +A*exp(j*phi)}
    if ~strcmpi(which, 'Q')
        sB1 = A * exp(1j * phi);
        sB2 = -sB1;
        lpB1 = complex_sas_logpdf(Y, sB1, alpha_c, gamma_c);
        lpB2 = complex_sas_logpdf(Y, sB2, alpha_c, gamma_c);
        mB = max(lpB1, lpB2);
        log_pB = mB + log(0.5 * (exp(lpB1 - mB) + exp(lpB2 - mB)));
    end

    % QPSK constellation: A*exp(j*(phi + pi/4 + m*pi/2)), m = 0..3
    if ~strcmpi(which, 'B')
        sQ = A * exp(1j * (phi + pi/4 + (0:3) * pi/2));
        lpQ_all = zeros([size(Y), 4]);
        for m = 1:4
            lpQ_all(:, :, m) = complex_sas_logpdf(Y, sQ(m), alpha_c, gamma_c);
        end
        mQ = max(lpQ_all, [], 3);
        log_pQ = mQ + log(0.25 * sum(exp(lpQ_all - mQ), 3));
    end
end

