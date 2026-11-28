function th = sprt_laplace_theory(cfg, n_theta)
% SPRT_LAPLACE_THEORY Wald-approximation E_min for SPRT under Laplacian noise.
%
%   Solves   minimize   (c_I - A)^2 + c_Q^2
%            subject to 2*mu_L(c) / V_L(c) >= log(eta/(1-eta)) / b_s
%   where c is the attacked +A symbol (-A is moved to -c), b_s = log(99) is
%   the SPRT threshold, and mu_L, V_L are the mean and variance of the
%   per-sample LLR. With independent Laplacian I/Q noise the LLR separates:
%     Z = -log 2 + g_I(y_I) + g_Q(y_Q)
%     g_I(x) = log S_a(x) - log S_A(x)
%     g_Q(x) = log S_a(x) + |x|/b
%     S_d(x) = exp(-|x-d|/b) + exp(-|x+d|/b),   a = A/sqrt(2)
%   so mu_L = -log 2 + mu_I + mu_Q and V_L = V_I + V_Q, each a 1D integral
%   against the Laplacian density (evaluated here on a fine grid).
%   Also returns Wald's stopping time E[tau] ~ (2*eta - 1) * b_s / mu_L.

    if nargin < 1 || isempty(cfg), cfg = default_config(); end
    if nargin < 2, n_theta = 181; end
    A   = cfg.A;
    eta = cfg.eta;
    b_s = log((1 - cfg.sprt.beta_err) / cfg.sprt.alpha_err);
    k_req = log(eta / (1 - eta)) / b_s;
    a = A / sqrt(2);

    snr_list = cfg.exp2.snr_list;
    th.snr_list = snr_list;
    th.k_req    = k_req;
    th.E_min    = nan(size(snr_list));
    th.c_opt    = nan(size(snr_list));
    th.E_tau    = nan(size(snr_list));

    thetas = linspace(pi/2, pi, n_theta);     % push directions from +A
    for is = 1:numel(snr_list)
        b = snr_to_gamma(snr_list(is), A);      % Laplacian scale
        w = linspace(-40 * b, 40 * b, 40001);   % integration grid
        f = exp(-abs(w) / b) / (2 * b);         % Laplacian density
        logS = @(x, d) logsumexp2(-abs(x - d) / b, -abs(x + d) / b);
        gI = @(x) logS(x, a) - logS(x, A);
        gQ = @(x) logS(x, a) + abs(x) / b;
        stats = @(cI, cQ) moments(gI(cI + w), gQ(cQ + w), f, w);

        best = inf;
        for t = thetas
            u = exp(1j * t);
            ratio = @(r) ratio_at(stats, A + r * u);
            r_hi = find_first(ratio, k_req);
            if isnan(r_hi), continue; end
            if r_hi^2 < best
                best = r_hi^2;
                th.c_opt(is) = A + r_hi * u;
            end
        end
        th.E_min(is) = best;
        [mu, ~] = stats(real(th.c_opt(is)), imag(th.c_opt(is)));
        th.E_tau(is) = (2 * eta - 1) * b_s / mu;
        fprintf('SNR = %3d dB : E_min = %.4f at c = %.3f%+.3fj | E[tau] = %.1f\n', ...
            snr_list(is), th.E_min(is), real(th.c_opt(is)), imag(th.c_opt(is)), th.E_tau(is));
    end
end

function v = logsumexp2(p, q)
    m = max(p, q);
    v = m + log(exp(p - m) + exp(q - m));
end

function [mu, V] = moments(zI, zQ, f, w)
    muI = trapz(w, f .* zI);
    muQ = trapz(w, f .* zQ);
    VI  = trapz(w, f .* (zI - muI).^2);
    VQ  = trapz(w, f .* (zQ - muQ).^2);
    mu = -log(2) + muI + muQ;
    V  = VI + VQ;
end

function R = ratio_at(stats, c)
    [mu, V] = stats(real(c), imag(c));
    R = 2 * mu / V;
end

function r = find_first(ratio, k_req)
    % Smallest r in (0, 1.2] with ratio(r) >= k_req: coarse scan, then bisection.
    r_grid = 0.01:0.01:1.2;
    r = NaN;
    for k = 1:numel(r_grid)
        if ratio(r_grid(k)) >= k_req
            lo = r_grid(max(k - 1, 1)) * (k > 1);
            hi = r_grid(k);
            for it = 1:20
                m = 0.5 * (lo + hi);
                if ratio(m) >= k_req, hi = m; else, lo = m; end
            end
            r = hi;
            return;
        end
    end
end
