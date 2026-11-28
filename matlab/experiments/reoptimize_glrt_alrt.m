function [exp1, exp2] = reoptimize_glrt_alrt(cfg)
% REOPTIMIZE_GLRT_ALRT Second optimization pass for GLRT and ALRT.
%   The energy landscape of GLRT/ALRT has several local minima, so every
%   GLRT and ALRT point is optimized again, starting from the best
%   solutions at neighbouring settings, the other phase-blind receiver, the
%   matching point of the other experiment, and an "inward + upward" shift.
%   A new result replaces the old one if it meets the target ASR and has
%   lower energy (or the old point was infeasible).

    if nargin < 1, cfg = default_config(); end
    dv = @(ex, ir, j) [real(ex.delta_pos(ir, j)); imag(ex.delta_pos(ir, j)); ...
                       real(ex.delta_neg(ir, j)); imag(ex.delta_neg(ir, j))];
    inward_up = [-0.2; 0.5; 0.2; 0.5];
    load(fullfile(cfg.results_dir, 'exp1_sweep_N.mat'), 'exp1');
    load(fullfile(cfg.results_dir, 'exp2_sweep_snr.mat'), 'exp2');
    i5  = find(exp2.snr_list == exp1.snr_nom_db, 1);   % Exp 2 index of the Exp 1 SNR
    i64 = find(exp1.N_list == exp2.N, 1);              % Exp 1 index of the Exp 2 N

    fprintf('=== Second optimization pass for GLRT and ALRT ===\n');
    for ir = [2 3]
        for j = numel(exp1.N_list):-1:1
            warm = [inward_up, dv(exp1, 5 - ir, j)];
            for jj = [j - 1, j + 1]
                if jj >= 1 && jj <= numel(exp1.N_list), warm = [warm, dv(exp1, ir, jj)]; end %#ok<AGROW>
            end
            if j == i64 && ~isempty(i5), warm = [warm, dv(exp2, ir, i5)]; end %#ok<AGROW>
            r = optimize_perturbation(exp1.rx_names{ir}, exp1.N_list(j), exp1.gamma_c, cfg, 70000 + 100 * ir + j, warm);
            exp1 = keep_better(exp1, ir, j, r, cfg.eta, sprintf('Exp1 %s N=%d', exp1.rx_names{ir}, exp1.N_list(j)));
        end
    end
    save(fullfile(cfg.results_dir, 'exp1_sweep_N.mat'), 'exp1');

    for ir = [2 3]
        for j = numel(exp2.snr_list):-1:1
            warm = [inward_up, dv(exp2, 5 - ir, j)];
            for jj = [j - 1, j + 1]
                if jj >= 1 && jj <= numel(exp2.snr_list), warm = [warm, dv(exp2, ir, jj)]; end %#ok<AGROW>
            end
            if j == i5 && ~isempty(i64), warm = [warm, dv(exp1, ir, i64)]; end %#ok<AGROW>
            r = optimize_perturbation(exp2.rx_names{ir}, exp2.N, snr_to_gamma(exp2.snr_list(j), cfg.A), cfg, 80000 + 100 * ir + j, warm);
            exp2 = keep_better(exp2, ir, j, r, cfg.eta, sprintf('Exp2 %s SNR=%d', exp2.rx_names{ir}, exp2.snr_list(j)));
        end
    end
    save(fullfile(cfg.results_dir, 'exp2_sweep_snr.mat'), 'exp2');
end

function ex = keep_better(ex, ir, j, r, eta, label)
    old = ex.E_min(ir, j);
    better = r.feasible && r.asr_eval >= eta && (~ex.feasible(ir, j) || ~isfinite(old) || r.E_min < old);
    fprintf('  %s: new %.4f (ASR %.3f), old %.4f%s\n', label, r.E_min, r.asr_eval, old, ternary(better, '  -> kept new', ''));
    if better
        ex.E_min(ir, j)     = r.E_min;
        ex.asr_eval(ir, j)  = r.asr_eval;
        ex.delta_pos(ir, j) = r.delta_pos;
        ex.delta_neg(ir, j) = r.delta_neg;
        ex.feasible(ir, j)  = true;
        ex.repaired(ir, j)  = r.repaired;
    end
end

function out = ternary(c, a, b)
    if c, out = a; else, out = b; end
end
