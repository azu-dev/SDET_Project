# Adversarial Perturbation Energy Analysis Against Likelihood-Based AMC Receivers under SαS Noise

This repository contains the MATLAB simulation framework, plotting scripts, IEEE conference report source, and presentation slides for studying the minimum adversarial perturbation energy required to cause targeted BPSK-to-QPSK misclassification across four likelihood-based Automatic Modulation Classification (AMC) receivers under Laplacian noise. (An earlier version of the study used Symmetric Alpha-Stable noise; it is in the repository history, and setting `cfg.alpha_c` in `matlab/config/default_config.m` to a value in (0, 2] switches back to it. `cfg.alpha_c = 0` selects Laplacian noise.)

## Receivers Evaluated
1. **ML-LRT**: Fixed-sample Maximum-Likelihood / Likelihood Ratio Test (known parameters).
2. **GLRT**: Generalized Likelihood Ratio Test (unknown amplitude $A$ and carrier phase $\phi$).
3. **ALRT**: Bayesian / Average Likelihood Ratio Test (integrates over priors on $A$ and $\phi$).
4. **SPRT**: Truncated Sequential Probability Ratio Test (variable stopping length $N_{\text{stop}} \le N_{\max}$).

## Project Structure
- `matlab/config/` — Simulation and optimization parameters (`default_config.m`).
- `matlab/src/` — noise generator and densities (Laplacian and $S\alpha S$), signal models, four receivers, and perturbation optimizer.
- `matlab/experiments/` — Baseline validation, $N$-sweep, $\mathrm{SNR}_{\mathrm{nom}}$-sweep, and low-SNR $N$-sweep (Experiment 3) scripts, plus `rerun_fixes.m`.
- `matlab/theory/` — `run_theory.m`: analytical predictions of $E_{\min}$ (ML-LRT, SPRT, GLRT/ALRT large-$N$ floor) without receiver Monte Carlo.
- `matlab/plotting/` — Publication-quality MATLAB plotting scripts and `export_tables.m`, which writes the report's table rows to `report/tables/`.
- `results/` — Saved `.mat` experiment outputs and exported `.png`/`.pdf` figures.
- `report/` — IEEE Conference template LaTeX report (`main.tex`, `references.bib`).
- `slides/` — Presentation slide deck (`SDET_Presentation.pdf`).

## How to Run (MATLAB)
```matlab
cd matlab
startup
run_all_experiments   % Baseline validation, Experiment 1 (N sweep), Experiment 2 (SNR sweep), Experiment 3 (low SNR, larger N)
run_theory            % Analytical predictions (saved to ../results/theory.mat)
plot_all_figures      % Figures in ../results/figures/ and table rows in ../report/tables/
```

### Updating existing results
`rerun_fixes.m` re-optimizes only the points in the saved results that need it (verified ASR below the target, an old "not found" placeholder, or an energy spike above both neighbours), using fresh seeds and the fixed optimizer. Run it, then `run_exp3_lowsnr_N` and `plot_all_figures`, and recompile the report.

### Optimizer notes
- The radial scan covers the full range 0 to 6A (an earlier version capped it at 2.5A).
- Solutions at neighbouring sweep points are used as extra starting directions.
- If the independent check falls below the target ASR, the perturbation is enlarged along the same direction and re-verified on a second fresh batch.
- Points where no feasible perturbation is found are stored with `feasible = false` and `E_min = NaN`.
