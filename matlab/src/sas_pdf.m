function f = sas_pdf(x, alpha_c, gamma_c)
% SAS_PDF Evaluate the Symmetric Alpha-Stable S_alpha(0, gamma_c) PDF.
%   Uses closed-form expressions for alpha_c = 1 (Cauchy) and alpha_c = 2
%   (Gaussian), and a cached high-precision Fourier-cosine lookup table with
%   asymptotic power-law tail for general 0 < alpha_c < 2.

    z = abs(x) ./ gamma_c;

    if alpha_c == 0
        % Laplacian density with scale gamma_c
        f = exp(-z) ./ (2 * gamma_c);
        return;
    end

    if alpha_c == 2
        f = exp(-0.25 * z.^2) ./ (2 * gamma_c * sqrt(pi));
        return;
    end

    if alpha_c == 1
        f = 1 ./ (pi * gamma_c * (1 + z.^2));
        return;
    end

    % Persistent cache for standardized S_alpha(0, 1) log-PDF interpolant
    persistent cached_alpha F_interp z_max
    if isempty(cached_alpha) || abs(cached_alpha - alpha_c) > 1e-12
        cached_alpha = alpha_c;
        z_max = 40;
        z1 = linspace(0, 5, 250);
        z2 = logspace(log10(5.01), log10(z_max), 250);
        z_grid = [z1, z2];
        f_grid = zeros(size(z_grid));
        for k = 1:numel(z_grid)
            zk = z_grid(k);
            integrand = @(t) exp(-t.^alpha_c) .* cos(t .* zk);
            f_grid(k) = integral(integrand, 0, Inf, 'AbsTol', 1e-11, 'RelTol', 1e-9) / pi;
        end
        f_grid = max(f_grid, realmin);
        F_interp = griddedInterpolant(z_grid, log(f_grid), 'pchip', 'none');
    end

    f = zeros(size(z));
    in_table = (z <= z_max);

    if any(in_table, 'all')
        f(in_table) = exp(F_interp(z(in_table))) ./ gamma_c;
    end

    if any(~in_table, 'all')
        % Leading asymptotic power-law tail for S_alpha(0, 1)
        tail_const = gamma(alpha_c + 1) * sin(pi * alpha_c / 2) / pi;
        f(~in_table) = (tail_const ./ (z(~in_table).^(alpha_c + 1))) ./ gamma_c;
    end
end
