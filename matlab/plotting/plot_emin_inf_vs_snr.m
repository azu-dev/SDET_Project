function plot_emin_inf_vs_snr(cfg)
% PLOT_EMIN_INF_VS_SNR Theory: minimum attack energy as N -> infinity vs SNR.
    if nargin < 1, cfg = default_config(); end
    f = fullfile(cfg.results_dir, 'theory_ninf.mat');
    if ~exist(f, 'file')
        fprintf('No theory_ninf.mat yet: run run_theory_ninf first.\n');
        return;
    end
    load(f, 'tinf');

    fig = figure('Units', 'inches', 'Position', [1 1 3.6 2.8], 'Color', 'w', 'Visible', 'off');
    try theme(fig, 'light'); catch, end   % same light style as the other figures
    hold on; grid on; box on;
    colors = {'#0072BD', '#D95319', '#77AC30', '#7E2F8E'};   % same colours as the other figures (ML, GLRT, ALRT, SPRT)
    E = {tinf.E_ml, tinf.E_glrt, tinf.E_alrt, tinf.E_sprt};
    styles = {'-o', '--s', '-.^', ':d'};
    for k = 1:4
        plot(tinf.snr_list, E{k}, styles{k}, 'Color', colors{k}, 'LineWidth', 1.5, 'MarkerSize', 5);
    end
    xlabel('SNR (dB)', 'FontName', 'Times New Roman', 'FontSize', 9);
    ylabel('E_{min} as N \rightarrow \infty', 'FontName', 'Times New Roman', 'FontSize', 9);
    title(sprintf('Theory: N \\rightarrow \\infty (%s)', noise_label(cfg.alpha_c)), ...
        'FontName', 'Times New Roman', 'FontSize', 10);
    legend({'ML-LRT', 'GLRT', 'ALRT', 'SPRT (no cut-off)'}, 'Location', 'southwest', ...
        'FontName', 'Times New Roman', 'FontSize', 8);
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 9);
    exportgraphics(fig, fullfile(cfg.figures_dir, 'fig6_emin_inf_vs_snr.png'), 'Resolution', 300);
    exportgraphics(fig, fullfile(cfg.figures_dir, 'fig6_emin_inf_vs_snr.pdf'), 'ContentType', 'vector');
end
