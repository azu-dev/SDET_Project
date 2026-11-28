% RUN_ALL_EXPERIMENTS Master script: runs every experiment, the theory,
% and all figures/tables. Everything printed is also saved to
% results/run_log.txt.
clear; clc;
startup;
cfg = default_config();
log_file = fullfile(cfg.results_dir, 'run_log.txt');
if exist(log_file, 'file'), delete(log_file); end
diary(log_file);

t_start = tic;
baseline = run_baseline_validation(cfg);
exp1     = run_exp1_sweep_N(cfg);
exp2     = run_exp2_sweep_snr(cfg);
[exp1, exp2] = reoptimize_glrt_alrt(cfg);   % second pass for GLRT/ALRT
exp3     = run_exp3_lowsnr_N(cfg);
tinf     = run_theory_ninf(cfg);           % theory: N -> infinity
fprintf('All experiments completed in %.1f minutes.\n', toc(t_start) / 60);
diary off;
plot_all_figures;
