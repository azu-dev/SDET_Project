function exp2 = run_exp2_sweep_snr(cfg)
% RUN_EXP2_SWEEP_SNR Experiment 2: Minimum perturbation energy E_min vs SNR_nom.

    if nargin < 1, cfg = default_config(); end

    rx_names = {'ML-LRT', 'GLRT', 'ALRT', 'SPRT'};
    snr_list = cfg.exp2.snr_list;
    N_val    = cfg.exp2.N;

    n_rx  = numel(rx_names);
    n_snr = numel(snr_list);

    E_min       = zeros(n_rx, n_snr);
    asr_eval    = zeros(n_rx, n_snr);
    sprt_nstop  = zeros(1, n_snr);
    delta_pos   = complex(zeros(n_rx, n_snr));
    delta_neg   = complex(zeros(n_rx, n_snr));
    feasible    = true(n_rx, n_snr);
    repaired    = false(n_rx, n_snr);

    fprintf('=== Experiment 2: Sweep SNR_nom (N=%d, alpha_c=%.2f, eta=%.2f) ===\n', ...
        N_val, cfg.alpha_c, cfg.eta);

    for is = 1:n_snr
        snr_db  = snr_list(is);
        gamma_c = snr_to_gamma(snr_db, cfg.A);
        fprintf('--- SNR_nom = %d dB (gamma_c = %.4f) ---\n', snr_db, gamma_c);
        for ir = 1:n_rx
            rx = rx_names{ir};
            seed = 2000 * ir + is;
            res = optimize_perturbation(rx, N_val, gamma_c, cfg, seed);
            E_min(ir, is)     = res.E_min;
            asr_eval(ir, is)  = res.asr_eval;
            delta_pos(ir, is) = res.delta_pos;
            delta_neg(ir, is) = res.delta_neg;
            feasible(ir, is)  = res.feasible;
            repaired(ir, is)  = res.repaired;
            if strcmp(rx, 'SPRT')
                sprt_nstop(is) = res.mean_n_stop;
            end
            fprintf('  %-7s : E_min = %.4f | ASR = %.3f | E[N_stop] = %.1f\n', ...
                rx, res.E_min, res.asr_eval, res.mean_n_stop);
        end
    end

    exp2.rx_names   = rx_names;
    exp2.snr_list   = snr_list;
    exp2.N          = N_val;
    exp2.alpha_c    = cfg.alpha_c;
    exp2.eta        = cfg.eta;
    exp2.E_min      = E_min;
    exp2.asr_eval   = asr_eval;
    exp2.sprt_nstop = sprt_nstop;
    exp2.delta_pos  = delta_pos;
    exp2.delta_neg  = delta_neg;
    exp2.feasible   = feasible;
    exp2.repaired   = repaired;

    save(fullfile(cfg.results_dir, 'exp2_sweep_snr.mat'), 'exp2');
end
