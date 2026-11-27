function gamma_c = snr_to_gamma(snr_nom_db, A)
% SNR_TO_GAMMA Convert nominal scale-based SNR (dB) to S-alpha-S scale gamma_c.
%
%   SNR_nom = 10 * log10(A^2 / (4 * gamma_c^2))
%   At alpha_c = 2 (Gaussian), complex noise variance is 4 * gamma_c^2.
    if nargin < 2
        A = 1.0;
    end
    gamma_c = A ./ (2 * 10.^(snr_nom_db / 20));
end
