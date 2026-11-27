function plot_baseline_validation(cfg)
% PLOT_BASELINE_VALIDATION Plot no-attack receiver accuracy and false-alarm rate.

    if nargin < 1, cfg = default_config(); end
    load(fullfile(cfg.results_dir, 'baseline_validation.mat'), 'baseline');

    colors  = {'#0072BD', '#D95319', '#77AC30', '#7E2F8E'};
    markers = {'o', 's', '^', 'd'};
    styles  = {'-', '--', '-.', ':'};

    fig = figure('Units', 'inches', 'Position', [1 1 7.0 3.0], 'Color', 'w', 'Visible', 'off');
    try theme(fig, 'light'); catch, end

    % Subplot 1: Overall Classification Accuracy
    subplot(1, 2, 1); hold on; grid on; box on;
    for ir = 1:numel(baseline.rx_names)
        plot(baseline.snr_list, 100 * baseline.p_acc(ir, :), ...
            'Color', colors{ir}, 'Marker', markers{ir}, 'LineStyle', styles{ir}, ...
            'LineWidth', 1.5, 'MarkerSize', 5, 'DisplayName', baseline.rx_names{ir});
    end
    xlabel('Nominal SNR (dB)', 'FontName', 'Times New Roman', 'FontSize', 9);
    ylabel('Classification Accuracy (%)', 'FontName', 'Times New Roman', 'FontSize', 9);
    title('No-Attack Accuracy', 'FontName', 'Times New Roman', 'FontSize', 10);
    ylim([45 102]);
    legend('Location', 'southeast', 'FontName', 'Times New Roman', 'FontSize', 8);
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);

    % Subplot 2: False-Alarm Rate P(QPSK | H_B)
    subplot(1, 2, 2); hold on; grid on; box on;
    for ir = 1:numel(baseline.rx_names)
        plot(baseline.snr_list, 100 * baseline.p_fa_bpsk(ir, :), ...
            'Color', colors{ir}, 'Marker', markers{ir}, 'LineStyle', styles{ir}, ...
            'LineWidth', 1.5, 'MarkerSize', 5, 'DisplayName', baseline.rx_names{ir});
    end
    xlabel('Nominal SNR (dB)', 'FontName', 'Times New Roman', 'FontSize', 9);
    ylabel('False-Alarm Rate (%)', 'FontName', 'Times New Roman', 'FontSize', 9);
    title('BPSK Misclassified as QPSK', 'FontName', 'Times New Roman', 'FontSize', 10);
    ylim([0 55]);
    legend('Location', 'northeast', 'FontName', 'Times New Roman', 'FontSize', 8);
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);

    out_png = fullfile(cfg.figures_dir, 'fig1_baseline_validation.png');
    out_pdf = fullfile(cfg.figures_dir, 'fig1_baseline_validation.pdf');
    exportgraphics(fig, out_png, 'Resolution', 300);
    exportgraphics(fig, out_pdf, 'ContentType', 'vector');
    close(fig);
end
