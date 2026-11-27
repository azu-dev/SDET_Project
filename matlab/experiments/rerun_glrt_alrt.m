% RERUN_GLRT_ALRT Re-evaluate GLRT and ALRT points that hit fallback/overshoot.
clear; clc;
startup;
cfg = default_config();

% Patch Experiment 1 (N = 16 for GLRT idx=2, ALRT idx=3)
load(fullfile(cfg.results_dir, 'exp1_sweep_N.mat'), 'exp1');
for ir = [2, 3]
    rx = exp1.rx_names{ir};
    for iN = 1:numel(exp1.N_list)
        if exp1.E_min(ir, iN) > 2.0
            N_val = exp1.N_list(iN);
            res = optimize_perturbation(rx, N_val, exp1.gamma_c, cfg, 1000 * ir + iN);
            exp1.E_min(ir, iN)     = res.E_min;
            exp1.asr_eval(ir, iN)  = res.asr_eval;
            exp1.delta_pos(ir, iN) = res.delta_pos;
            exp1.delta_neg(ir, iN) = res.delta_neg;
            fprintf('Patched Exp1 %s N=%d: E_min=%.4f ASR=%.3f\n', rx, N_val, res.E_min, res.asr_eval);
        end
    end
end
save(fullfile(cfg.results_dir, 'exp1_sweep_N.mat'), 'exp1');

% Patch Experiment 2 (SNR points for GLRT idx=2, ALRT idx=3 where E_min > 1.5)
load(fullfile(cfg.results_dir, 'exp2_sweep_snr.mat'), 'exp2');
for ir = [2, 3]
    rx = exp2.rx_names{ir};
    for is = 1:numel(exp2.snr_list)
        if exp2.E_min(ir, is) > 1.5
            snr_db  = exp2.snr_list(is);
            gamma_c = snr_to_gamma(snr_db, cfg.A);
            res = optimize_perturbation(rx, exp2.N, gamma_c, cfg, 2000 * ir + is);
            exp2.E_min(ir, is)     = res.E_min;
            exp2.asr_eval(ir, is)  = res.asr_eval;
            exp2.delta_pos(ir, is) = res.delta_pos;
            exp2.delta_neg(ir, is) = res.delta_neg;
            fprintf('Patched Exp2 %s SNR=%d dB: E_min=%.4f ASR=%.3f\n', rx, snr_db, res.E_min, res.asr_eval);
        end
    end
end
save(fullfile(cfg.results_dir, 'exp2_sweep_snr.mat'), 'exp2');

plot_all_figures;
