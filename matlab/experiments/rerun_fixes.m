% RERUN_FIXES Re-optimize the Experiment 1 and 2 points that need it.
%
%   Uses the fixed optimizer (full-range radial scan, warm starts from
%   neighbouring solutions, and the repair stage) with FRESH seeds, so the
%   reruns are new optimizations rather than copies of the original runs.
%
%   A point is re-optimized if any of these holds:
%     1. its independent verification ASR is below eta (constraint not met),
%     2. it was stored with the old 6A placeholder (E_min > 5, i.e. no
%        feasible point was found by the old capped search),
%     3. its E_min is more than 15% above BOTH neighbours in the same sweep
%        (an optimizer miss, e.g. GLRT at 15 dB).
%
%   Set rerun_all = true to re-optimize every point instead.

clear; clc;
startup;
cfg = default_config();
rerun_all   = false;
seed_offset = 50000;   % new seeds, different from the original runs

%% Experiment 1 (sweep N at fixed SNR)
load(fullfile(cfg.results_dir, 'exp1_sweep_N.mat'), 'exp1');
exp1 = ensure_flags(exp1);
to_fix = rerun_all | needs_fix(exp1, cfg.eta);
fprintf('=== Re-optimizing %d Experiment 1 point(s) ===\n', nnz(to_fix));
for ir = 1:numel(exp1.rx_names)
    for iN = find(to_fix(ir, :))
        rx    = exp1.rx_names{ir};
        N_val = exp1.N_list(iN);
        warm  = neighbour_dirs(exp1, ir, iN, cfg.eta);
        res   = optimize_perturbation(rx, N_val, exp1.gamma_c, cfg, seed_offset + 1000 * ir + iN, warm);
        exp1  = store(exp1, ir, iN, res);
        if strcmp(rx, 'SPRT'), exp1.sprt_nstop(iN) = res.mean_n_stop; end
        report(sprintf('Exp1 %-6s N=%-4d', rx, N_val), res);
    end
end
save(fullfile(cfg.results_dir, 'exp1_sweep_N.mat'), 'exp1');

%% Experiment 2 (sweep SNR at fixed N)
load(fullfile(cfg.results_dir, 'exp2_sweep_snr.mat'), 'exp2');
exp2 = ensure_flags(exp2);
to_fix = rerun_all | needs_fix(exp2, cfg.eta);
fprintf('=== Re-optimizing %d Experiment 2 point(s) ===\n', nnz(to_fix));
for ir = 1:numel(exp2.rx_names)
    for is = find(to_fix(ir, :))
        rx      = exp2.rx_names{ir};
        snr_db  = exp2.snr_list(is);
        gamma_c = snr_to_gamma(snr_db, cfg.A);
        warm    = neighbour_dirs(exp2, ir, is, cfg.eta);
        res     = optimize_perturbation(rx, exp2.N, gamma_c, cfg, seed_offset + 2000 * ir + is, warm);
        exp2    = store(exp2, ir, is, res);
        if strcmp(rx, 'SPRT'), exp2.sprt_nstop(is) = res.mean_n_stop; end
        report(sprintf('Exp2 %-6s SNR=%3d dB', rx, snr_db), res);
    end
end
save(fullfile(cfg.results_dir, 'exp2_sweep_snr.mat'), 'exp2');

fprintf('Done. Run plot_all_figures to regenerate the figures.\n');

%% ---------------------------------------------------------------------
function ex = ensure_flags(ex)
    % Older result files have no feasibility/repair flags.
    if ~isfield(ex, 'feasible'), ex.feasible = ex.E_min < 5; end
    if ~isfield(ex, 'repaired'), ex.repaired = false(size(ex.E_min)); end
    ex.E_min(~ex.feasible) = NaN;
end

function mask = needs_fix(ex, eta)
    E = ex.E_min;
    mask = ~ex.feasible | (ex.asr_eval < eta);
    for ir = 1:size(E, 1)
        for j = 2:size(E, 2) - 1
            if E(ir, j) > 1.15 * E(ir, j - 1) && E(ir, j) > 1.15 * E(ir, j + 1)
                mask(ir, j) = true;
            end
        end
    end
end

function warm = neighbour_dirs(ex, ir, j, eta)
    % Solutions at the neighbouring sweep points that met the constraint.
    warm = zeros(4, 0);
    for jj = [j - 1, j + 1]
        if jj >= 1 && jj <= size(ex.E_min, 2) && ex.feasible(ir, jj) && ex.asr_eval(ir, jj) >= eta
            dp = ex.delta_pos(ir, jj);
            dn = ex.delta_neg(ir, jj);
            warm(:, end + 1) = [real(dp); imag(dp); real(dn); imag(dn)]; %#ok<AGROW>
        end
    end
end

function ex = store(ex, ir, j, res)
    ex.E_min(ir, j)     = res.E_min;
    ex.asr_eval(ir, j)  = res.asr_eval;
    ex.delta_pos(ir, j) = res.delta_pos;
    ex.delta_neg(ir, j) = res.delta_neg;
    ex.feasible(ir, j)  = res.feasible;
    ex.repaired(ir, j)  = res.repaired;
end

function report(label, res)
    if res.feasible
        fprintf('  %s : E_min = %.4f | ASR = %.3f%s\n', label, res.E_min, res.asr_eval, ...
            ternary(res.repaired, ' (repaired)', ''));
    else
        fprintf('  %s : INFEASIBLE (best ASR found = %.3f)\n', label, res.asr_max_found);
    end
end

function out = ternary(c, a, b)
    if c, out = a; else, out = b; end
end
