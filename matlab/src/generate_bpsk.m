function [X_pert, X_clean] = generate_bpsk(N, M, A, delta_pos, delta_neg)
% GENERATE_BPSK Generate N x M BPSK symbols with optional adversarial perturbation.
%   X_clean in {-A, +A} with equal probability.
%   delta_pos = delta(+A), delta_neg = delta(-A) (default 0).

    if nargin < 4, delta_pos = 0; end
    if nargin < 5, delta_neg = 0; end

    bits = rand(N, M) >= 0.5;
    X_clean = A * (2 * bits - 1); % +A or -A
    X_pert = X_clean;
    if delta_pos ~= 0 || delta_neg ~= 0
        X_pert(bits)  = A + delta_pos;
        X_pert(~bits) = -A + delta_neg;
    end
end
