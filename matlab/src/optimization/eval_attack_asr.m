function [asr, mean_n_stop] = eval_attack_asr(rx_name, d_vec, X_clean, N_noise, bits, A, alpha_c, gamma_c, cfg)
% EVAL_ATTACK_ASR Evaluate attack success rate P(declare QPSK | H_B, delta).
%   d_vec = [d_pos_I; d_pos_Q; d_neg_I; d_neg_Q]

    delta_pos = d_vec(1) + 1j * d_vec(2);
    delta_neg = d_vec(3) + 1j * d_vec(4);

    Y = X_clean + N_noise;
    Y(bits)  = Y(bits)  + delta_pos;
    Y(~bits) = Y(~bits) + delta_neg;

    mean_n_stop = size(Y, 1);

    switch upper(rx_name)
        case 'ML-LRT'
            [dec, ~] = rx_ml_lrt(Y, A, alpha_c, gamma_c);
        case 'GLRT'
            [dec, ~] = rx_glrt(Y, alpha_c, gamma_c, cfg.glrt);
        case 'ALRT'
            [dec, ~] = rx_alrt(Y, alpha_c, gamma_c, cfg.alrt);
        case 'SPRT'
            [dec, n_stop, ~] = rx_sprt(Y, A, alpha_c, gamma_c, cfg.sprt);
            mean_n_stop = mean(n_stop);
        otherwise
            error('Unknown receiver name: %s', rx_name);
    end

    asr = mean(dec);
end
