% PLOT_ALL_FIGURES Generate all publication-quality MATLAB figures.
clear; clc;
startup;
cfg = default_config();

plot_baseline_validation(cfg);
plot_exp1_emin_vs_N(cfg);
plot_exp2_emin_vs_snr(cfg);
plot_constellation_attack(cfg);
plot_emin_inf_vs_snr(cfg);   % theory: N -> infinity
export_tables(cfg);   % LaTeX table rows for the report

fprintf('All MATLAB figures saved to %s\n', cfg.figures_dir);
