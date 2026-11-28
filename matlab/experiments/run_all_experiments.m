% RUN_ALL_EXPERIMENTS Master script to run baseline validation and both sweeps.
clear; clc;
startup;
cfg = default_config();

t_start = tic;
baseline = run_baseline_validation(cfg);
exp1     = run_exp1_sweep_N(cfg);
exp2     = run_exp2_sweep_snr(cfg);
exp3     = run_exp3_lowsnr_N(cfg);
fprintf('All experiments completed in %.1f seconds.\n', toc(t_start));
