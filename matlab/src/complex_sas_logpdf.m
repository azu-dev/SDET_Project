function lp = complex_sas_logpdf(y, s, alpha_c, gamma_c)
% COMPLEX_SAS_LOGPDF Evaluate log q(y - s) for independent I/Q noise:
% Laplacian (alpha_c = 0) or S-alpha-S.
%   y : complex array
%   s : complex scalar or compatible array (constellation point)
    diff_val = y - s;
    if alpha_c == 0
        % Laplacian: log-density computed directly (exact, no underflow).
        % The receiver's "distance" is the city-block (L1) distance.
        lp = -(abs(real(diff_val)) + abs(imag(diff_val))) ./ gamma_c - 2 * log(2 * gamma_c);
        return;
    end
    fI = sas_pdf(real(diff_val), alpha_c, gamma_c);
    fQ = sas_pdf(imag(diff_val), alpha_c, gamma_c);
    lp = log(max(fI, realmin)) + log(max(fQ, realmin));
end
