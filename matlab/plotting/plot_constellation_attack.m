function plot_constellation_attack(cfg)
% PLOT_CONSTELLATION_ATTACK Visualize optimal BPSK perturbations vs QPSK constellation.

    if nargin < 1, cfg = default_config(); end
    load(fullfile(cfg.results_dir, 'exp2_sweep_snr.mat'), 'exp2');

    % Pick SNR = 5 dB (index 3 in [-5, 0, 5, 10, 15, 20])
    [~, idx_snr] = min(abs(exp2.snr_list - 5));
    A = cfg.A;
    sQ = A * exp(1j * (pi/4 + (0:3) * pi/2));

    fig = figure('Units', 'inches', 'Position', [1 1 3.6 3.0], 'Color', 'w', 'Visible', 'off');
    try theme(fig, 'light'); catch, end
    hold on; grid on; box on; axis equal;

    % Unit circle reference
    th = linspace(0, 2*pi, 200);
    plot(A*cos(th), A*sin(th), ':', 'Color', [0.7 0.7 0.7], 'LineWidth', 1.0, 'HandleVisibility', 'off');

    % Original BPSK
    plot([-A, A], [0, 0], 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 7, 'DisplayName', 'Clean BPSK');

    % Target QPSK
    plot(real(sQ), imag(sQ), 'rx', 'MarkerSize', 8, 'LineWidth', 1.6, 'DisplayName', 'QPSK Constellation');

    % Perturbed BPSK for ML-LRT (idx 1) and GLRT (idx 2)
    rx_idx_show = [1, 2];
    cols = {'#0072BD', '#D95319'};
    mrks = {'^', 's'};
    for k = 1:numel(rx_idx_show)
        ir = rx_idx_show(k);
        dp = exp2.delta_pos(ir, idx_snr);
        dn = exp2.delta_neg(ir, idx_snr);
        xp = A + dp;
        xn = -A + dn;
        plot([real(xp), real(xn)], [imag(xp), imag(xn)], mrks{k}, ...
            'Color', cols{k}, 'MarkerFaceColor', cols{k}, 'MarkerSize', 6.5, ...
            'DisplayName', [exp2.rx_names{ir} ' Perturbed']);
        quiver([A, -A], [0, 0], [real(dp), real(dn)], [imag(dp), imag(dn)], 0, ...
            'Color', cols{k}, 'LineWidth', 1.2, 'MaxHeadSize', 0.35, 'HandleVisibility', 'off');
    end

    xlabel('In-Phase Component, I', 'FontName', 'Times New Roman', 'FontSize', 9);
    ylabel('Quadrature Component, Q', 'FontName', 'Times New Roman', 'FontSize', 9);
    title(sprintf('Optimal Perturbation Geometry (N=%d, SNR=%d dB)', exp2.N, exp2.snr_list(idx_snr)), ...
        'FontName', 'Times New Roman', 'FontSize', 9.5);
    xlim([-1.4 1.4]); ylim([-1.2 1.4]);
    legend('Location', 'southoutside', 'NumColumns', 2, 'FontName', 'Times New Roman', 'FontSize', 7.5);
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 8);

    exportgraphics(fig, fullfile(cfg.figures_dir, 'fig5_constellation_attack.png'), 'Resolution', 300);
    exportgraphics(fig, fullfile(cfg.figures_dir, 'fig5_constellation_attack.pdf'), 'ContentType', 'vector');
    close(fig);
end
