function th = glrt_laplace_floor(cfg, n_grid, n_theta, families, rx_grid)
% GLRT_LAPLACE_FLOOR Large-N minimum energy for GLRT under Laplacian noise.
%
%   For large N, GLRT declares QPSK exactly when the attacked distribution P
%   is closer (in KL divergence) to the best-fitting QPSK model than to the
%   best-fitting BPSK model:
%       Delta = max_theta E_P[log p_Q(Y|theta)] - max_theta E_P[log p_B(Y|theta)]
%             = D_B* - D_Q*  >= 0,
%   with theta = (A', phi) on the receiver's own amplitude/phase grids.
%   Two attack families are solved:
%     (a) pure upward shift:   +A -> A + j*nu,   -A -> -A + j*nu,   E = nu^2
%     (b) symmetry-breaking:   +A -> c,  -A -> -conj(c)  (c = a + j*nu),
%         E = |c - A|^2, which also allows an inward move (a < A).
%     (c) antipodal rotation:  +A -> c,  -A -> -c,  E = |c - A|^2. An ideal
%         GLRT ignores rotations, but the receiver only tries a finite set of
%         phases, so a rotation that falls between them can work.
%   ALRT: pass rx_grid = cfg.alrt. Its prior weights drop out as N -> inf
%   (they shift the statistic by a bounded amount), so the same problem applies.
%   E_P[.] is a 2D integral over (y_I, y_Q) of the Laplacian attacked
%   density, evaluated on a fine grid. The log-likelihood tables for every
%   grid hypothesis are computed once per SNR, so each attack costs only a
%   weighted sum.

    if nargin < 1 || isempty(cfg), cfg = default_config(); end
    if nargin < 2 || isempty(n_grid), n_grid = 500; end
    if nargin < 3 || isempty(n_theta), n_theta = 31; end
    if nargin < 4 || isempty(families), families = {'up', 'gen', 'rot'}; end
    if nargin < 5 || isempty(rx_grid), rx_grid = cfg.glrt; end   % use cfg.alrt for ALRT
    A = cfg.A;
    phi_B = linspace(0, pi, rx_grid.n_phi + 1);                       phi_B(end) = [];
    phi_Q = linspace(0, pi/2, max(8, round(rx_grid.n_phi / 2)) + 1);  phi_Q(end) = [];
    A_grid = rx_grid.A_grid;

    snr_list = cfg.exp2.snr_list;
    th.snr_list = snr_list;
    th.E_up  = nan(size(snr_list));   th.nu_up = nan(size(snr_list));
    th.E_gen = nan(size(snr_list));   th.c_gen = nan(size(snr_list));
    th.E_rot = nan(size(snr_list));   th.c_rot = nan(size(snr_list));
    th.E_floor = nan(size(snr_list));

    for is = 1:numel(snr_list)
        b = snr_to_gamma(snr_list(is), A);
        R = 1.8 + 20 * b;
        g = linspace(-R, R, n_grid);
        [YI, YQ] = meshgrid(g, g);
        Y = YI(:).' + 1j * YQ(:).';                       % 1 x G row of grid points

        LB = zeros(numel(A_grid) * numel(phi_B), numel(Y));
        LQ = zeros(numel(A_grid) * numel(phi_Q), numel(Y));
        k = 0;
        for ap = A_grid
            for p = phi_B
                k = k + 1;
                [LB(k, :), ~] = log_likelihood_hypotheses(Y, ap, p, 0, b, 'B');
            end
        end
        k = 0;
        for ap = A_grid
            for p = phi_Q
                k = k + 1;
                [~, LQ(k, :)] = log_likelihood_hypotheses(Y, ap, p, 0, b, 'Q');
            end
        end

        delta     = @(c) gap(c, -conj(c), Y, b, LB, LQ);   % symmetry-breaking pair
        delta_rot = @(c) gap(c, -c, Y, b, LB, LQ);         % antipodal pair

        if any(strcmp(families, 'up'))      % (a) pure upward shift
            nu = first_root(@(v) delta(A + 1j * v), 0.02, 2.0, 0.02);
            th.nu_up(is) = nu;  th.E_up(is) = nu^2;
        end
        if any(strcmp(families, 'gen'))     % (b) symmetry-breaking, all directions
            [th.E_gen(is), th.c_gen(is)] = search_dirs(delta, A, linspace(pi/4, pi, n_theta), 0.02);
        end
        if any(strcmp(families, 'rot'))     % (c) antipodal pair: rotation psi, radius rho
            th.E_rot(is) = inf;
            for psi = (0:0.5:45) * pi / 180
                for rho = 0.9:0.05:1.2
                    c = rho * A * exp(1j * psi);
                    E = abs(c - A)^2;
                    if E < th.E_rot(is) && delta_rot(c) >= 0
                        th.E_rot(is) = E;  th.c_rot(is) = c;
                    end
                end
            end
        end
        th.E_floor(is) = min([th.E_up(is), th.E_gen(is), th.E_rot(is)]);
        fprintf('SNR = %3d dB : upward E = %.4f | sym-breaking E = %.4f at %.3f%+.3fj | rotation E = %.4f at %.3f%+.3fj\n', ...
            snr_list(is), th.E_up(is), th.E_gen(is), real(th.c_gen(is)), imag(th.c_gen(is)), ...
            th.E_rot(is), real(th.c_rot(is)), imag(th.c_rot(is)));
    end
end

function [E, c_best] = search_dirs(delta, A, thetas, step)
    E = inf;  c_best = NaN;
    for t = thetas
        u = exp(1j * t);
        r = first_root(@(rr) delta(A + rr * u), step, 1.8, step);
        if ~isnan(r) && r^2 < E
            E = r^2;  c_best = A + r * u;
        end
    end
end

function D = gap(c, c2, Y, b, LB, LQ)
    % Attacked density: half the samples around c, half around c2.
    w = exp(-(abs(real(Y - c)) + abs(imag(Y - c))) / b) + ...
        exp(-(abs(real(Y - c2)) + abs(imag(Y - c2))) / b);
    w = w(:) / sum(w);
    D = max(LQ * w) - max(LB * w);
end

function x = first_root(fun, x0, x1, step)
    % Smallest x in [x0, x1] with fun(x) >= 0: scan, then bisection.
    x = NaN;
    xs = x0:step:x1;
    prev = 0;
    for k = 1:numel(xs)
        if fun(xs(k)) >= 0
            lo = prev; hi = xs(k);
            for it = 1:14
                m = 0.5 * (lo + hi);
                if fun(m) >= 0, hi = m; else, lo = m; end
            end
            x = hi;
            return;
        end
        prev = xs(k);
    end
end
