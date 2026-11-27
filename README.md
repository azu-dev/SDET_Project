# Adversarial Perturbation Energy Analysis Against Likelihood-Based AMC Receivers under SαS Noise

This repository contains the MATLAB simulation framework, plotting scripts, IEEE conference report source, and presentation slides for studying the minimum adversarial perturbation energy required to cause targeted BPSK-to-QPSK misclassification across four likelihood-based Automatic Modulation Classification (AMC) receivers under Symmetric Alpha-Stable ($S\alpha S$) impulsive noise.

## Receivers Evaluated
1. **ML-LRT**: Fixed-sample Maximum-Likelihood / Likelihood Ratio Test (known parameters).
2. **GLRT**: Generalized Likelihood Ratio Test (unknown amplitude $A$ and carrier phase $\phi$).
3. **ALRT**: Bayesian / Average Likelihood Ratio Test (integrates over priors on $A$ and $\phi$).
4. **SPRT**: Truncated Sequential Probability Ratio Test (variable stopping length $N_{\text{stop}} \le N_{\max}$).

## Project Structure
- `matlab/config/` — Simulation and optimization parameters (`default_config.m`).
- `matlab/src/` — $S\alpha S$ noise generator/PDF, signal models, four receivers, and perturbation optimizer.
- `matlab/experiments/` — Baseline validation, $N$-sweep, and $\mathrm{SNR}_{\mathrm{nom}}$-sweep scripts.
- `matlab/plotting/` — Publication-quality MATLAB plotting scripts.
- `results/` — Saved `.mat` experiment outputs and exported `.png`/`.pdf` figures.
- `report/` — IEEE Conference template LaTeX report (`main.tex`, `references.bib`).
- `slides/` — Presentation slide deck (`SDET_Presentation.pdf`).

## How to Run (MATLAB)
```matlab
cd matlab
startup
run_all_experiments   % Runs baseline validation, Experiment 1 (N sweep), Experiment 2 (SNR sweep)
plot_all_figures      % Generates all figures in ../results/figures/
```
