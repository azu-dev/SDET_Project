# Minimum Adversarial Perturbation Energy Against Likelihood-Based AMC Receivers under Laplacian Noise

This repository contains the MATLAB code, results, IEEE-format report and slides for our SDET project. We find the smallest perturbation energy an attacker needs to make a BPSK signal be classified as QPSK at least 90% of the time, for four likelihood-based Automatic Modulation Classification (AMC) receivers, with independent Laplacian noise on the in-phase and quadrature components.

- **Report:** [`report/SDET_Report.pdf`](report/SDET_Report.pdf) (LaTeX source: `report/main.tex`)
- **Slides (Beamer):** [`slides/SDET_Presentation.pdf`](slides/SDET_Presentation.pdf) (LaTeX source: `slides/SDET_Presentation.tex`)

## Receivers
1. **ML-LRT**: fixed-sample likelihood ratio test with known amplitude and phase.
2. **GLRT**: generalized likelihood ratio test (maximizes over unknown amplitude and phase on a grid).
3. **ALRT**: average likelihood ratio test (averages over priors on amplitude and phase).
4. **SPRT**: truncated sequential probability ratio test (stops early when the evidence is strong enough).

## Repository layout
| Folder | Contents |
|---|---|
| `matlab/config/` | All parameters (`default_config.m`) |
| `matlab/src/` | Noise generator and densities, signal models, the four receivers, and the minimum-energy optimizer |
| `matlab/experiments/` | Baseline validation, Experiment 1 (N sweep), Experiment 2 (SNR sweep), Experiment 3 (low SNR, larger N), second optimization pass for GLRT/ALRT, and the master script |
| `matlab/theory/` | Minimum-energy problems as N → ∞ for all four receivers (`run_theory_ninf.m`, uses `glrt_laplace_floor.m`); `sprt_laplace_theory.m` is a standalone SPRT version |
| `matlab/plotting/` | Figure scripts and `export_tables.m` (writes the report's table rows to `report/tables/`) |
| `results/` | Saved results (`.mat`), the run log (`run_log.txt`), and all figures (`figures/`) |
| `report/` | IEEE conference report (`main.tex`, `references.bib`, compiled `SDET_Report.pdf`) |
| `slides/` | Beamer slide deck (`SDET_Presentation.tex` and the compiled `SDET_Presentation.pdf`) |
| `Guidelines/` | Course submission guidelines and IEEE template |

## How to run (MATLAB)
```matlab
cd matlab
startup
run_all_experiments
```
This single command runs every experiment and the N → ∞ theory, saves everything to `results/` (with a full log in `results/run_log.txt`), and then produces all figures in `results/figures/` and the table rows in `report/tables/`. It takes about 10 minutes on a laptop. To redraw the figures from saved results only, run `plot_all_figures`.

| Figure | Content |
|---|---|
| `fig1_baseline_validation` | Accuracy and false-alarm rate without an attack |
| `fig2_emin_vs_N` | Minimum energy vs. observation length N (5 dB) |
| `fig3_sprt_nstop_vs_N` | SPRT average stopping length under attack |
| `fig4_emin_vs_snr` | Minimum energy vs. SNR (N = 64) |
| `fig5_constellation_attack` | Optimal perturbation geometry |
| `fig6_emin_inf_vs_snr` | Theory: minimum energy as N → ∞ vs. SNR |

## Building the report and slides
- **Report:** compile `report/main.tex` with pdfLaTeX + BibTeX (it reads figures from `results/figures/` and tables from `report/tables/`).
- **Slides:** compile `slides/SDET_Presentation.tex` with pdfLaTeX (Beamer, Metropolis theme; it reads figures from `results/figures/`).

## Noise model
The noise model is selected by `cfg.alpha_c` in `matlab/config/default_config.m`: `0` selects Laplacian noise (used for all results here); a value in (0, 2] selects Symmetric Alpha-Stable noise with that exponent. An earlier version of this study used SαS noise with α = 1.5; it is available in the repository history. (Some file names, such as `sas_rnd.m`, date from that version but handle both noise models.)

## Optimizer notes
- For each candidate perturbation, the attack success rate is measured by simulating the receiver (300 trials, common random numbers).
- Search: radial scan from 0 to 6A with bisection along several directions, then Nelder–Mead refinement.
- Every result is verified on 1500 fresh trials; if it falls below 90%, the perturbation is enlarged and verified again on another fresh batch.
- GLRT and ALRT points are optimized a second time from neighbouring solutions, keeping the lowest verified energy.
