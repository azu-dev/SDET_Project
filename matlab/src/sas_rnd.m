function x = sas_rnd(alpha_c, gamma_c, sz)
% SAS_RND Generate i.i.d. noise samples: Laplacian (alpha_c = 0) or
% Symmetric Alpha-Stable S_alpha(0, gamma_c).
%   Characteristic function: phi(t) = exp(-gamma_c^alpha_c * |t|^alpha_c).
%   Uses the Chambers-Mallows-Stuck (1976) method.
%
%   Inputs:
%     alpha_c : Characteristic exponent in (0, 2]
%     gamma_c : Scale parameter (> 0)
%     sz      : Size vector (e.g., [N, M])

    if alpha_c == 0
        % Laplacian noise with scale gamma_c (variance 2 * gamma_c^2):
        % the log-ratio of two independent uniforms is standard Laplacian.
        x = gamma_c * log((1 - rand(sz)) ./ (1 - rand(sz)));
        return;
    end

    if alpha_c == 2
        % Gaussian case: variance = 2 * gamma_c^2
        x = gamma_c * sqrt(2) * randn(sz);
        return;
    end

    U = pi * (rand(sz) - 0.5); % Uniform(-pi/2, pi/2)
    if alpha_c == 1
        % Cauchy case
        x = gamma_c * tan(U);
        return;
    end

    W = -log(1 - rand(sz));    % Exponential(1), avoiding log(0)
    num = sin(alpha_c * U);
    den = cos(U).^(1 / alpha_c);
    frac = (cos((1 - alpha_c) * U) ./ W).^((1 - alpha_c) / alpha_c);
    x = gamma_c * (num ./ den) .* frac;
end
