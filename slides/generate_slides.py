import os
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.patches as patches
from matplotlib.backends.backend_pdf import PdfPages
from PIL import Image

PROJ_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FIG_DIR = os.path.join(PROJ_ROOT, 'results', 'figures')
OUT_PDF = os.path.join(PROJ_ROOT, 'slides', 'SDET_Presentation.pdf')

NAVY = '#1B365D'
BLUE = '#0072BD'
ORANGE = '#D95319'
GRAY = '#4A5568'
LIGHT_BG = '#F7FAFC'
BORDER = '#CBD5E0'


def new_slide(title_text, slide_num, total=10):
    fig = plt.figure(figsize=(13.333, 7.5), dpi=150)
    fig.patch.set_facecolor('white')
    ax = fig.add_axes([0, 0, 1, 1])
    ax.set_xlim(0, 13.333)
    ax.set_ylim(0, 7.5)
    ax.axis('off')

    # Header bar
    ax.add_patch(patches.Rectangle((0, 6.65), 13.333, 0.85, facecolor=NAVY, edgecolor='none'))
    ax.text(0.5, 7.07, title_text, color='white', fontsize=20, fontweight='bold', va='center')

    # Footer
    ax.plot([0.5, 12.833], [0.45, 0.45], color=BORDER, linewidth=1.0)
    ax.text(0.5, 0.22, 'Adversarial Perturbation Energy Against Likelihood-Based AMC Under Laplacian Noise',
            color=GRAY, fontsize=9.5, va='center')
    ax.text(12.833, 0.22, f'Slide {slide_num} / {total}', color=GRAY, fontsize=9.5, va='center', ha='right')
    return fig, ax


def add_bullets(ax, x, y, items, fontsize=14, dy=0.52, color='#1A202C'):
    for i, item in enumerate(items):
        ax.text(x, y - i * dy, f'•  {item}', color=color, fontsize=fontsize, va='top')


def add_image(ax, img_name, box):
    """box = [left, bottom, width, height] in figure fraction (0..1)"""
    path = os.path.join(FIG_DIR, img_name)
    img = Image.open(path)
    img_ax = ax.figure.add_axes(box)
    img_ax.imshow(img)
    img_ax.axis('off')


def main():
    with PdfPages(OUT_PDF) as pdf:
        # Slide 1: Title Slide
        fig = plt.figure(figsize=(13.333, 7.5), dpi=150)
        fig.patch.set_facecolor(NAVY)
        ax = fig.add_axes([0, 0, 1, 1])
        ax.set_xlim(0, 13.333)
        ax.set_ylim(0, 7.5)
        ax.axis('off')
        ax.add_patch(patches.Rectangle((0.8, 1.8), 0.12, 3.8, facecolor='#4FD1C5', edgecolor='none'))
        ax.text(1.25, 5.1, 'Minimum Adversarial Perturbation Energy\nAgainst Likelihood-Based AMC Receivers\nUnder Laplacian Noise',
                color='white', fontsize=27, fontweight='bold', va='top', linespacing=1.3)
        ax.text(1.25, 2.75, 'Comparing ML-LRT, GLRT, ALRT, and SPRT for Targeted BPSK-to-QPSK Misclassification',
                color='#E2E8F0', fontsize=15, va='top')
        ax.text(1.25, 1.95, 'SDET Project',
                color='#A0AEC0', fontsize=13, va='top')
        ax.text(1.25, 1.35, 'GitHub Repository: https://github.com/azu-dev/SDET_Project',
                color='#81E6D9', fontsize=12, fontweight='bold', va='top')
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 2: Problem & Model
        fig, ax = new_slide('1. Problem & System Model', 2)
        ax.add_patch(patches.FancyBboxPatch((0.5, 5.15), 12.333, 1.15, boxstyle='round,pad=0.12',
                                            facecolor=LIGHT_BG, edgecolor=BLUE, linewidth=1.5))
        ax.text(0.8, 6.05, 'Research question', color=NAVY, fontsize=15, fontweight='bold', va='top')
        ax.text(0.8, 5.65, 'How much perturbation energy forces a likelihood-based receiver to call BPSK "QPSK" at least 90% of the time\n'
                           'under Laplacian noise, and how does it depend on the receiver, the sample count N and the SNR?',
                color='#1A202C', fontsize=13, va='top', linespacing=1.4)
        blocks = ['BPSK Tx\nX_k ∈ {-A, +A}', 'Attacker\nX\'_k = X_k + δ(X_k)',
                  'Laplacian Channel\nY_k = X\'_k + W_k', 'Receiver\nBPSK vs QPSK']
        xs = [0.6, 3.8, 7.0, 10.2]
        for i, (bx, lbl) in enumerate(zip(xs, blocks)):
            col = ORANGE if i == 1 else NAVY
            ax.add_patch(patches.FancyBboxPatch((bx, 3.55), 2.5, 1.05, boxstyle='round,pad=0.1',
                                                facecolor=LIGHT_BG, edgecolor=col, linewidth=2))
            ax.text(bx + 1.25, 4.07, lbl, color=col, fontsize=12.5, fontweight='bold', ha='center', va='center')
            if i < 3:
                ax.annotate('', xy=(xs[i+1] - 0.05, 4.07), xytext=(bx + 2.55, 4.07),
                            arrowprops=dict(arrowstyle='->', lw=2.2, color=GRAY))
        add_bullets(ax, 0.6, 3.0, [
            'Attacker pushes +A by δ_+ and -A by δ_- (4 real numbers); cost E = 0.5|δ_+|² + 0.5|δ_-|² per symbol.',
            'Noise: independent I/Q Laplacian, f(w) = exp(-|w|/b) / 2b — heavier tails than Gaussian, finite variance.',
            'SNR = 10 log10(A² / 4b²) (ordinary SNR). Receiver\'s "distance" becomes city-block: |Δy_I| + |Δy_Q|.',
            'The receiver does not know about the attack and uses its normal BPSK/QPSK models.'
        ], fontsize=13, dy=0.58)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 3: Four Receivers
        fig, ax = new_slide('2. Four Likelihood-Based Receivers', 3)
        rows = [
            ['Receiver', 'Knows', 'Decision rule', 'Cheapest attack found'],
            ['ML-LRT', 'A, φ = 0', 'Sum of log(p_Q/p_B) over N samples > 0', 'Rotate the pair ≈30°'],
            ['GLRT', 'nothing about (A, φ)', 'Best fit over 5 A × 12 φ for each hypothesis', 'Move both points up + inward'],
            ['ALRT', 'priors on (A, φ)', 'Average fit over the same guesses', 'Move both points up + inward'],
            ['SPRT', 'A, φ = 0', 'Running sum; stop at ±4.6, else sign at N', 'Rotate the pair (larger push)']
        ]
        col_x = [0.5, 1.9, 4.3, 9.2, 12.83]
        for r_idx, row in enumerate(rows):
            h = 0.8 if r_idx > 0 else 0.6
            y_bot = 5.6 - r_idx * 0.88
            bg = NAVY if r_idx == 0 else (LIGHT_BG if r_idx % 2 == 1 else 'white')
            fg = 'white' if r_idx == 0 else '#1A202C'
            ax.add_patch(patches.Rectangle((col_x[0], y_bot), col_x[-1] - col_x[0], h,
                                           facecolor=bg, edgecolor=BORDER, linewidth=1))
            for c_idx in range(4):
                ax.text(col_x[c_idx] + 0.12, y_bot + h / 2, row[c_idx], color=fg, fontsize=12.5,
                        fontweight='bold' if (r_idx == 0 or c_idx == 0) else 'normal', va='center')
        add_bullets(ax, 0.6, 1.25, [
            'GLRT/ALRT search over φ: a rotated BPSK pair still fits BPSK, so the attacker must break the symmetry.'
        ], fontsize=13.5)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 4: Method, setup, baseline
        fig, ax = new_slide('3. Finding the Minimum Energy & Baseline Check', 4)
        ax.add_patch(patches.FancyBboxPatch((0.5, 5.35), 6.0, 0.95, boxstyle='round,pad=0.1',
                                            facecolor=LIGHT_BG, edgecolor=NAVY, linewidth=1.5))
        ax.text(3.5, 6.0, 'minimize  E = 0.5(|δ_+|² + |δ_-|²)', color=NAVY, fontsize=14, fontweight='bold', ha='center', va='center')
        ax.text(3.5, 5.6, 'subject to  ASR = P(receiver says QPSK) ≥ 0.90', color=ORANGE, fontsize=13, fontweight='bold', ha='center', va='center')
        add_bullets(ax, 0.55, 4.95, [
            'Score a push: simulate trials, count QPSK decisions.',
            '1) Radial scan + bisection on many directions',
            '2) Nelder-Mead fine-tuning (same 300 trials)',
            '3) Check on 1500 fresh trials',
            '4) If below 90%: enlarge and check again',
            'GLRT/ALRT: second pass from neighbour solutions.',
            'Exp 1: N = 16…512 at 5 dB.  Exp 2: SNR -5…20 dB',
            'at N = 64.  Exp 3: GLRT/ALRT at -5 dB, N ≤ 512.'
        ], fontsize=12.5, dy=0.52)
        add_image(ax, 'fig1_baseline_validation.png', [0.50, 0.17, 0.48, 0.62])
        ax.text(9.9, 0.75, 'No attack: ≥ 99.5% accuracy for SNR ≥ 0 dB', color=GRAY, fontsize=11.5, ha='center')
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 5: Experiment 1
        fig, ax = new_slide('4. Experiment 1: Effect of Observation Length N (5 dB)', 5)
        add_image(ax, 'fig2_emin_vs_N.png', [0.04, 0.27, 0.45, 0.56])
        add_image(ax, 'fig3_sprt_nstop_vs_N.png', [0.51, 0.27, 0.45, 0.56])
        ax.text(0.6, 1.62, '• ML-LRT: E_min 0.32 → 0.22 as evidence piles up over more samples.\n'
                           '• GLRT/ALRT: 15–24% more than ML-LRT at N = 16, only ≈10–15% more for N ≥ 64.\n'
                           '• SPRT: flat at ≈ 0.32 — it stops after ≈ 8 samples, so for N ≥ 64 it is the hardest to fool.',
                color='#1A202C', fontsize=13, va='top', linespacing=1.5)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 6: Experiment 2
        fig, ax = new_slide('5. Experiment 2: Effect of SNR (N = 64)', 6)
        add_image(ax, 'fig4_emin_vs_snr.png', [0.03, 0.12, 0.48, 0.72])
        add_bullets(ax, 7.0, 5.8, [
            'Higher SNR → sharper likelihoods\n→ smaller push needed.',
            'ML-LRT 0.46 → 0.15;  SPRT 0.48 → 0.18.',
            'GLRT/ALRT: 7–28% above ML-LRT\n(0–15 dB), 1.6–1.8× at -5 dB.',
            'Drop at 20 dB: a 7.5° rotation sits\nbetween the 15°-spaced BPSK phase\nguesses but near a QPSK guess.',
            'Energy (2 sin 3.75°)² = 0.017 — the\nfinite phase grid is a real weakness.'
        ], fontsize=13, dy=0.95)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 7: Experiment 3
        fig, ax = new_slide('6. Experiment 3: Low SNR, More Samples (-5 dB)', 7)
        rows = [['', 'N = 64', 'N = 128', 'N = 256', 'N = 512'],
                ['GLRT', '0.860', '0.616', '0.414', '0.359'],
                ['ALRT', '0.743', '0.453', '0.377', '0.339']]
        col_x = [0.8, 2.8, 5.2, 7.6, 10.0, 12.4]
        for r_idx, row in enumerate(rows):
            y_bot = 5.3 - r_idx * 0.9
            bg = NAVY if r_idx == 0 else (LIGHT_BG if r_idx % 2 == 1 else 'white')
            fg = 'white' if r_idx == 0 else '#1A202C'
            ax.add_patch(patches.Rectangle((col_x[0], y_bot), col_x[-1] - col_x[0], 0.8,
                                           facecolor=bg, edgecolor=BORDER, linewidth=1))
            for c_idx in range(5):
                ax.text(col_x[c_idx] + 0.15, y_bot + 0.4, row[c_idx], color=fg, fontsize=14,
                        fontweight='bold' if (r_idx == 0 or c_idx == 0) else 'normal', va='center')
        add_bullets(ax, 0.8, 2.85, [
            'At -5 dB, GLRT/ALRT are the most expensive receivers to attack (1.6–1.8× ML-LRT at N = 64).',
            'More samples make the attack much cheaper: less than half the energy at N = 512.',
            'Low SNR slows the attacker down; it does not make the attack impossible.'
        ], fontsize=14, dy=0.6)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 8: Geometry
        fig, ax = new_slide('7. Why GLRT & ALRT Need a Different Attack', 8)
        add_image(ax, 'fig5_constellation_attack.png', [0.04, 0.12, 0.44, 0.74])
        add_bullets(ax, 6.7, 5.7, [
            'ML-LRT assumes φ = 0: rotating the\npair ≈30° toward the QPSK diagonals\nis enough.',
            'GLRT & ALRT search over φ: a rotated\npair still looks like BPSK.',
            'So the attacker moves both symbols\nup and slightly inward (±0.78 + 0.48j):\nthey look like two neighbouring QPSK points.',
            'Exception at 20 dB: a rotation that\nfalls between phase guesses works.'
        ], fontsize=13.5, dy=1.12)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 9: Theory, N -> infinity
        fig, ax = new_slide('8. Theory: Minimum Energy as N → ∞', 9)
        add_image(ax, 'fig6_emin_inf_vs_snr.png', [0.03, 0.10, 0.46, 0.74])
        add_bullets(ax, 6.6, 6.0, [
            'ML-LRT:  min |c-A|²  s.t.  mean evidence μ(c) ≥ 0',
            'SPRT:  min |c-A|²  s.t.  2μ/V ≥ 0.478  (no N!)',
            'GLRT/ALRT:  min E  s.t.  closer (KL) to the\nbest-fit QPSK model than to best-fit BPSK',
            'Floors lie just below the N = 512 simulations\n(5 dB: 0.19 / 0.22 / 0.22 vs 0.22 / 0.24 / 0.25).',
            'SPRT theory within 5% of simulation (0–20 dB).',
            'Predicts the phase-grid weakness:\nrotation costs only 0.015 at 20 dB.'
        ], fontsize=12.5, dy=0.82)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 10: Conclusions
        fig, ax = new_slide('9. Conclusions, Future Work & Code', 10)
        add_bullets(ax, 0.6, 5.95, [
            'ML-LRT is the most vulnerable receiver; E_min falls with both N and SNR.',
            'GLRT/ALRT: phase search gives modest protection — 15–24% at N = 16, ≈10–15% for N ≥ 64.',
            'SPRT: early stopping removes the attacker\'s N-advantage; hardest to fool for N ≥ 64.',
            'Low SNR slows the attack (needs more samples) rather than preventing it.',
            'A coarse phase grid is a serious weakness at high SNR (7.5° rotation, E = 0.017).',
            'N → ∞ theory explains all trends. Future: finer phase search, other noise, 16/64-QAM.'
        ], fontsize=13.5, dy=0.62)
        ax.add_patch(patches.FancyBboxPatch((0.6, 0.95), 12.1, 0.9, boxstyle='round,pad=0.1',
                                            facecolor=LIGHT_BG, edgecolor=BLUE, linewidth=1.5))
        ax.text(6.65, 1.4, 'Public GitHub Repository:  https://github.com/azu-dev/SDET_Project',
                color=NAVY, fontsize=14, fontweight='bold', ha='center', va='center')
        pdf.savefig(fig)
        plt.close(fig)

    print(f'Generated presentation: {OUT_PDF}')


if __name__ == '__main__':
    main()
