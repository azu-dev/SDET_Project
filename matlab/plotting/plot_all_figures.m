% PLOT_ALL_FIGURES Generate all publication-quality MATLAB figures.
clear; clc;
startup;
cfg = default_config();

plot_baseline_validation(cfg);
plot_exp1_emin_vs_N(cfg);
plot_exp2_emin_vs_snr(cfg);
plot_constellation_attack(cfg);

fprintf('All MATLAB figures saved to %s\n', cfg.figures_dir);
