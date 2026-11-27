function lp = complex_sas_logpdf(y, s, alpha_c, gamma_c)
% COMPLEX_SAS_LOGPDF Evaluate log q(y - s) for independent I/Q S-alpha-S noise.
%   y : complex array
%   s : complex scalar or compatible array (constellation point)
    diff_val = y - s;
    fI = sas_pdf(real(diff_val), alpha_c, gamma_c);
    fQ = sas_pdf(imag(diff_val), alpha_c, gamma_c);
    lp = log(max(fI, realmin)) + log(max(fQ, realmin));
end
