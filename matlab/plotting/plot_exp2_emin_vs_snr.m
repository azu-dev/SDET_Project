function plot_exp2_emin_vs_snr(cfg)
% PLOT_EXP2_EMIN_VS_SNR Plot E_min vs nominal SNR for all four receivers.

    if nargin < 1, cfg = default_config(); end
    load(fullfile(cfg.results_dir, 'exp2_sweep_snr.mat'), 'exp2');

    colors  = {'#0072BD', '#D95319', '#77AC30', '#7E2F8E'};
    markers = {'o', 's', '^', 'd'};
    styles  = {'-', '--', '-.', ':'};

    fig = figure('Units', 'inches', 'Position', [1 1 3.6 2.8], 'Color', 'w', 'Visible', 'off');
    try theme(fig, 'light'); catch, end
    hold on; grid on; box on;
    for ir = 1:numel(exp2.rx_names)
        y_vals = exp2.E_min(ir, :);
        % Mask points where no feasible perturbation was found
        % (e.g., GLRT/ALRT at -5 dB with N = 64)
        if isfield(exp2, 'feasible')
            y_vals(~exp2.feasible(ir, :)) = NaN;
        end
        y_vals(exp2.asr_eval(ir, :) < 0.80) = NaN;
        plot(exp2.snr_list, y_vals, ...
            'Color', colors{ir}, 'Marker', markers{ir}, 'LineStyle', styles{ir}, ...
            'LineWidth', 1.6, 'MarkerSize', 5.5, 'DisplayName', exp2.rx_names{ir});
    end
    xlabel('Nominal SNR (dB)', 'FontName', 'Times New Roman', 'FontSize', 9);
    ylabel('Minimum Perturbation Energy, E_{min}', 'FontName', 'Times New Roman', 'FontSize', 9);
    title(sprintf('E_{min} vs. Nominal SNR (N = %d, \\alpha_c = %.1f)', exp2.N, exp2.alpha_c), ...
        'FontName', 'Times New Roman', 'FontSize', 9.5);
    legend('Location', 'best', 'FontName', 'Times New Roman', 'FontSize', 8);
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);

    exportgraphics(fig, fullfile(cfg.figures_dir, 'fig4_emin_vs_snr.png'), 'Resolution', 300);
    exportgraphics(fig, fullfile(cfg.figures_dir, 'fig4_emin_vs_snr.pdf'), 'ContentType', 'vector');
    close(fig);
end
