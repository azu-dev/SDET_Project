function exp1 = run_exp1_sweep_N(cfg)
% RUN_EXP1_SWEEP_N Experiment 1: Minimum perturbation energy E_min vs N.

    if nargin < 1, cfg = default_config(); end

    rx_names = {'ML-LRT', 'GLRT', 'ALRT', 'SPRT'};
    N_list   = cfg.exp1.N_list;
    snr_db   = cfg.exp1.snr_nom_db;
    gamma_c  = snr_to_gamma(snr_db, cfg.A);

    n_rx = numel(rx_names);
    n_N  = numel(N_list);

    E_min       = zeros(n_rx, n_N);
    asr_eval    = zeros(n_rx, n_N);
    sprt_nstop  = zeros(1, n_N);
    delta_pos   = complex(zeros(n_rx, n_N));
    delta_neg   = complex(zeros(n_rx, n_N));
    feasible    = true(n_rx, n_N);
    repaired    = false(n_rx, n_N);

    fprintf('=== Experiment 1: Sweep N (SNR_nom=%.1f dB, alpha_c=%.2f, eta=%.2f) ===\n', ...
        snr_db, cfg.alpha_c, cfg.eta);

    for iN = 1:n_N
        N_val = N_list(iN);
        fprintf('--- N = %d ---\n', N_val);
        for ir = 1:n_rx
            rx = rx_names{ir};
            seed = 1000 * ir + iN;
            res = optimize_perturbation(rx, N_val, gamma_c, cfg, seed);
            E_min(ir, iN)     = res.E_min;
            asr_eval(ir, iN)  = res.asr_eval;
            delta_pos(ir, iN) = res.delta_pos;
            delta_neg(ir, iN) = res.delta_neg;
            feasible(ir, iN)  = res.feasible;
            repaired(ir, iN)  = res.repaired;
            if strcmp(rx, 'SPRT')
                sprt_nstop(iN) = res.mean_n_stop;
            end
            fprintf('  %-7s : E_min = %.4f | ASR = %.3f | E[N_stop] = %.1f\n', ...
                rx, res.E_min, res.asr_eval, res.mean_n_stop);
        end
    end

    exp1.rx_names   = rx_names;
    exp1.N_list     = N_list;
    exp1.snr_nom_db = snr_db;
    exp1.gamma_c    = gamma_c;
    exp1.alpha_c    = cfg.alpha_c;
    exp1.eta        = cfg.eta;
    exp1.E_min      = E_min;
    exp1.asr_eval   = asr_eval;
    exp1.sprt_nstop = sprt_nstop;
    exp1.delta_pos  = delta_pos;
    exp1.delta_neg  = delta_neg;
    exp1.feasible   = feasible;
    exp1.repaired   = repaired;

    save(fullfile(cfg.results_dir, 'exp1_sweep_N.mat'), 'exp1');
end
