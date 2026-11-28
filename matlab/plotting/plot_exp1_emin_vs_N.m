function plot_exp1_emin_vs_N(cfg)
% PLOT_EXP1_EMIN_VS_N Plot E_min vs N and SPRT average stopping length vs N.

    if nargin < 1, cfg = default_config(); end
    load(fullfile(cfg.results_dir, 'exp1_sweep_N.mat'), 'exp1');

    colors  = {'#0072BD', '#D95319', '#77AC30', '#7E2F8E'};
    markers = {'o', 's', '^', 'd'};
    styles  = {'-', '--', '-.', ':'};

    % Figure 2: E_min vs N (all 4 receivers)
    fig1 = figure('Units', 'inches', 'Position', [1 1 3.6 2.8], 'Color', 'w', 'Visible', 'off');
    try theme(fig1, 'light'); catch, end
    hold on; grid on; box on;
    for ir = 1:numel(exp1.rx_names)
        y_vals = exp1.E_min(ir, :);
        if isfield(exp1, 'feasible')
            y_vals(~exp1.feasible(ir, :)) = NaN;
        end
        plot(exp1.N_list, y_vals, ...
            'Color', colors{ir}, 'Marker', markers{ir}, 'LineStyle', styles{ir}, ...
            'LineWidth', 1.6, 'MarkerSize', 5.5, 'DisplayName', exp1.rx_names{ir});
    end
    set(gca, 'XScale', 'log', 'XTick', exp1.N_list, 'XTickLabel', string(exp1.N_list));
    xlabel('Number of Samples, N', 'FontName', 'Times New Roman', 'FontSize', 9);
    ylabel('Minimum Perturbation Energy, E_{min}', 'FontName', 'Times New Roman', 'FontSize', 9);
    title(sprintf('E_{min} vs. Observation Length (SNR_{nom} = %.0f dB)', exp1.snr_nom_db), ...
        'FontName', 'Times New Roman', 'FontSize', 9.5);
    legend('Location', 'best', 'FontName', 'Times New Roman', 'FontSize', 8);
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);

    exportgraphics(fig1, fullfile(cfg.figures_dir, 'fig2_emin_vs_N.png'), 'Resolution', 300);
    exportgraphics(fig1, fullfile(cfg.figures_dir, 'fig2_emin_vs_N.pdf'), 'ContentType', 'vector');
    close(fig1);

    % Figure 3: SPRT Average Stopping Length E[N_stop] vs Max Budget N
    fig2 = figure('Units', 'inches', 'Position', [1 1 3.6 2.8], 'Color', 'w', 'Visible', 'off');
    try theme(fig2, 'light'); catch, end
    hold on; grid on; box on;
    plot(exp1.N_list, exp1.sprt_nstop, '-d', 'Color', colors{4}, ...
        'LineWidth', 1.6, 'MarkerSize', 5.5, 'DisplayName', 'SPRT E[N_{stop}] (Attacked)');
    plot(exp1.N_list, exp1.N_list, '--k', 'LineWidth', 1.1, 'DisplayName', 'Fixed-Sample Budget N');
    set(gca, 'XScale', 'log', 'YScale', 'log', 'XTick', exp1.N_list, 'XTickLabel', string(exp1.N_list));
    xlabel('Maximum Observation Budget, N', 'FontName', 'Times New Roman', 'FontSize', 9);
    ylabel('Average Stopping Length, E[N_{stop}]', 'FontName', 'Times New Roman', 'FontSize', 9);
    title('SPRT Stopping Length Under Optimal Attack', 'FontName', 'Times New Roman', 'FontSize', 9.5);
    legend('Location', 'northwest', 'FontName', 'Times New Roman', 'FontSize', 8);
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);

    exportgraphics(fig2, fullfile(cfg.figures_dir, 'fig3_sprt_nstop_vs_N.png'), 'Resolution', 300);
    exportgraphics(fig2, fullfile(cfg.figures_dir, 'fig3_sprt_nstop_vs_N.pdf'), 'ContentType', 'vector');
    close(fig2);
end
