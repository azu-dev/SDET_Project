function exp3 = run_exp3_lowsnr_N(cfg)
% RUN_EXP3_LOWSNR_N Experiment 3: does more data make the low-SNR attack possible?
%   At SNR_nom = -5 dB and N = 64, no perturbation reaches ASR >= eta against
%   GLRT or ALRT. Theory says the attacker's per-sample advantage is small
%   but positive there, so the attack should become feasible for larger N.
%   This experiment re-runs the optimization at -5 dB for larger N.

    if nargin < 1, cfg = default_config(); end

    rx_names = {'GLRT', 'ALRT'};
    snr_db   = -5;
    N_list   = [64, 128, 256, 512];
    gamma_c  = snr_to_gamma(snr_db, cfg.A);

    n_rx = numel(rx_names);
    n_N  = numel(N_list);
    E_min     = nan(n_rx, n_N);
    asr_eval  = nan(n_rx, n_N);
    asr_max   = nan(n_rx, n_N);
    feasible  = false(n_rx, n_N);
    delta_pos = complex(nan(n_rx, n_N));
    delta_neg = complex(nan(n_rx, n_N));

    % Pure-Q symmetric shift of size A (two points 90 degrees apart):
    % the best direction found in the low-SNR analysis, used as a warm start.
    warm = [0; cfg.A; 0; cfg.A];

    fprintf('=== Experiment 3: low SNR (%d dB), sweep N ===\n', snr_db);
    for iN = 1:n_N
        for ir = 1:n_rx
            res = optimize_perturbation(rx_names{ir}, N_list(iN), gamma_c, cfg, 3000 * ir + iN, warm);
            E_min(ir, iN)     = res.E_min;
            asr_eval(ir, iN)  = res.asr_eval;
            asr_max(ir, iN)   = res.asr_max_found;
            feasible(ir, iN)  = res.feasible;
            delta_pos(ir, iN) = res.delta_pos;
            delta_neg(ir, iN) = res.delta_neg;
            if res.feasible
                fprintf('  %-5s N=%-4d : E_min = %.4f | ASR = %.3f\n', rx_names{ir}, N_list(iN), res.E_min, res.asr_eval);
            else
                fprintf('  %-5s N=%-4d : INFEASIBLE (best ASR found = %.3f)\n', rx_names{ir}, N_list(iN), res.asr_max_found);
            end
        end
    end

    exp3.rx_names  = rx_names;
    exp3.snr_nom_db = snr_db;
    exp3.N_list    = N_list;
    exp3.gamma_c   = gamma_c;
    exp3.eta       = cfg.eta;
    exp3.E_min     = E_min;
    exp3.asr_eval  = asr_eval;
    exp3.asr_max_found = asr_max;
    exp3.feasible  = feasible;
    exp3.delta_pos = delta_pos;
    exp3.delta_neg = delta_neg;

    save(fullfile(cfg.results_dir, 'exp3_lowsnr_N.mat'), 'exp3');
end
