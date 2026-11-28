function baseline = run_baseline_validation(cfg)
% RUN_BASELINE_VALIDATION Validate normal (no-attack) receiver performance.
%   Computes P(correct classification), False Alarm Rate P(QPSK | H_B),
%   Miss Detection Rate P(BPSK | H_Q), and SPRT E[N_stop] across SNR_nom.

    if nargin < 1, cfg = default_config(); end
    rng(100, 'twister');

    rx_names = {'ML-LRT', 'GLRT', 'ALRT', 'SPRT'};
    snr_list = cfg.exp2.snr_list;
    N        = cfg.exp2.N;
    M        = cfg.mc_baseline;
    A        = cfg.A;
    alpha_c  = cfg.alpha_c;

    n_rx  = numel(rx_names);
    n_snr = numel(snr_list);

    p_fa_bpsk  = zeros(n_rx, n_snr); % P(declare QPSK | H_B) - false alarm
    p_cc_qpsk  = zeros(n_rx, n_snr); % P(declare QPSK | H_Q)
    p_acc      = zeros(n_rx, n_snr); % Overall accuracy 0.5*(1-p_fa + p_cc)
    sprt_nstop_B = zeros(1, n_snr);
    sprt_nstop_Q = zeros(1, n_snr);

    fprintf('=== Baseline Validation (No Attack, N=%d, %s, M=%d) ===\n', N, noise_label(alpha_c), M);

    for is = 1:n_snr
        snr_db = snr_list(is);
        gamma_c = snr_to_gamma(snr_db, A);

        % Clean BPSK observations
        [X_B, ~] = generate_bpsk(N, M, A, 0, 0);
        N_B = sas_rnd(alpha_c, gamma_c, [N, M]) + 1j * sas_rnd(alpha_c, gamma_c, [N, M]);
        Y_B = X_B + N_B;

        % Clean QPSK observations
        X_Q = generate_qpsk(N, M, A);
        N_Q = sas_rnd(alpha_c, gamma_c, [N, M]) + 1j * sas_rnd(alpha_c, gamma_c, [N, M]);
        Y_Q = X_Q + N_Q;

        % 1. ML-LRT
        [decB, ~] = rx_ml_lrt(Y_B, A, alpha_c, gamma_c);
        [decQ, ~] = rx_ml_lrt(Y_Q, A, alpha_c, gamma_c);
        p_fa_bpsk(1, is) = mean(decB);
        p_cc_qpsk(1, is) = mean(decQ);

        % 2. GLRT
        [decB, ~] = rx_glrt(Y_B, alpha_c, gamma_c, cfg.glrt);
        [decQ, ~] = rx_glrt(Y_Q, alpha_c, gamma_c, cfg.glrt);
        p_fa_bpsk(2, is) = mean(decB);
        p_cc_qpsk(2, is) = mean(decQ);

        % 3. ALRT
        [decB, ~] = rx_alrt(Y_B, alpha_c, gamma_c, cfg.alrt);
        [decQ, ~] = rx_alrt(Y_Q, alpha_c, gamma_c, cfg.alrt);
        p_fa_bpsk(3, is) = mean(decB);
        p_cc_qpsk(3, is) = mean(decQ);

        % 4. SPRT
        [decB, nB, ~] = rx_sprt(Y_B, A, alpha_c, gamma_c, cfg.sprt);
        [decQ, nQ, ~] = rx_sprt(Y_Q, A, alpha_c, gamma_c, cfg.sprt);
        p_fa_bpsk(4, is) = mean(decB);
        p_cc_qpsk(4, is) = mean(decQ);
        sprt_nstop_B(is) = mean(nB);
        sprt_nstop_Q(is) = mean(nQ);

        p_acc(:, is) = 0.5 * ((1 - p_fa_bpsk(:, is)) + p_cc_qpsk(:, is));

        fprintf('SNR=%3d dB | Acc: ML=%.3f, GLRT=%.3f, ALRT=%.3f, SPRT=%.3f (E[N_stop]=%.1f/%.1f)\n', ...
            snr_db, p_acc(1,is), p_acc(2,is), p_acc(3,is), p_acc(4,is), ...
            sprt_nstop_B(is), sprt_nstop_Q(is));
    end

    baseline.rx_names     = rx_names;
    baseline.snr_list     = snr_list;
    baseline.N            = N;
    baseline.alpha_c      = alpha_c;
    baseline.p_fa_bpsk    = p_fa_bpsk;
    baseline.p_cc_qpsk    = p_cc_qpsk;
    baseline.p_acc        = p_acc;
    baseline.sprt_nstop_B = sprt_nstop_B;
    baseline.sprt_nstop_Q = sprt_nstop_Q;

    save(fullfile(cfg.results_dir, 'baseline_validation.mat'), 'baseline');
end
