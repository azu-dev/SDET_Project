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
    ax.text(0.5, 0.22, 'Adversarial Perturbation Energy Against Likelihood-Based AMC Under SαS Noise',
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
        ax.text(1.25, 5.1, 'Minimum Adversarial Perturbation Energy\nAgainst Likelihood-Based AMC Receivers\nUnder Symmetric Alpha-Stable Noise',
                color='white', fontsize=27, fontweight='bold', va='top', linespacing=1.3)
        ax.text(1.25, 2.75, 'Comparing ML-LRT, GLRT, ALRT, and SPRT for Targeted BPSK-to-QPSK Misclassification',
                color='#E2E8F0', fontsize=15, va='top')
        ax.text(1.25, 1.95, 'Team Members: Member 1, Member 2, Member 3  |  SDET Project',
                color='#A0AEC0', fontsize=13, va='top')
        ax.text(1.25, 1.35, 'GitHub Repository: https://github.com/azu-dev/SDET_Project',
                color='#81E6D9', fontsize=12, fontweight='bold', va='top')
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 2: Problem & Motivation
        fig, ax = new_slide('1. Problem & Research Objective', 2)
        ax.add_patch(patches.FancyBboxPatch((0.5, 4.55), 12.333, 1.7, boxstyle='round,pad=0.15',
                                            facecolor=LIGHT_BG, edgecolor=BLUE, linewidth=1.5))
        ax.text(0.8, 5.95, 'Core Research Question', color=NAVY, fontsize=16, fontweight='bold', va='top')
        ax.text(0.8, 5.45, 'How much adversarial perturbation energy is required to force likelihood-based AMC receivers\n'
                           'to misclassify BPSK as QPSK (with probability ≥ 90%) under impulsive SαS noise,\n'
                           'and how does this energy depend on receiver type, sample count N, and SNR?',
                color='#1A202C', fontsize=14, va='top', linespacing=1.4)
        add_bullets(ax, 0.6, 4.0, [
            'Automatic Modulation Classification (AMC) is critical in cognitive radio and spectrum monitoring.',
            'Real-world wireless channels often exhibit heavy-tailed impulsive noise (modeled by SαS, α_c < 2).',
            'Prior adversarial AMC work focuses on deep-learning classifiers in Gaussian noise.',
            'We benchmark four classical statistical receivers: ML-LRT, GLRT, ALRT, and SPRT.'
        ], fontsize=14.5, dy=0.65)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 3: System & Channel Model
        fig, ax = new_slide('2. System & SαS Channel Model', 3)
        blocks = ['BPSK Tx\nX_k ∈ {-A, +A}', 'Attacker\nX\'_k = X_k + δ(X_k)',
                  'SαS Channel\nY_k = X\'_k + N_k', 'AMC Receiver\nH_B vs H_Q']
        xs = [0.6, 3.8, 7.0, 10.2]
        for i, (bx, lbl) in enumerate(zip(xs, blocks)):
            col = ORANGE if i == 1 else NAVY
            ax.add_patch(patches.FancyBboxPatch((bx, 4.9), 2.5, 1.15, boxstyle='round,pad=0.1',
                                                facecolor=LIGHT_BG, edgecolor=col, linewidth=2))
            ax.text(bx + 1.25, 5.47, lbl, color=col, fontsize=13, fontweight='bold', ha='center', va='center')
            if i < 3:
                ax.annotate('', xy=(xs[i+1] - 0.05, 5.47), xytext=(bx + 2.55, 5.47),
                            arrowprops=dict(arrowstyle='->', lw=2.2, color=GRAY))
        add_bullets(ax, 0.6, 4.25, [
            'Memoryless Attacker: δ(+A) = δ_+ ∈ ℂ and δ(-A) = δ_- ∈ ℂ (4 real optimization variables).',
            'Perturbation Energy per Symbol:  E_δ = 0.5 |δ_+|^2 + 0.5 |δ_-|^2  (fair comparison across N).',
            'Channel Noise: Independent I/Q components N_I, N_Q ~ Sα_c S(0, γ_c) with α_c = 1.5.',
            'Nominal Scale-Based SNR (since variance is infinite for α_c < 2):  SNR_nom = 10 log10(A^2 / (4 γ_c^2)).',
            'Receiver is unaware of the attack and uses its clean BPSK / QPSK likelihood models.'
        ], fontsize=13.8, dy=0.62)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 4: Four Receivers
        fig, ax = new_slide('3. Four Likelihood-Based AMC Receivers', 4)
        rows = [
            ['Receiver', 'Parameter Assumptions', 'Decision Statistic & Rule'],
            ['ML-LRT', 'Known A, φ=0, α_c, γ_c', 'Fixed N:  L_N = Σ log(p_Q(Y_k) / p_B(Y_k)) > 0  ⇒ QPSK'],
            ['GLRT', 'Unknown (A, φ)', 'Maximizes log-likelihood over (A, φ) separately under H_Q and H_B'],
            ['ALRT', 'Unknown (A, φ) with priors', 'Integrates likelihood over prior on A and uniform φ (log-sum-exp)'],
            ['SPRT', 'Known A, φ=0 (Sequential)', 'Stops at first n ≤ N where S_n ≥ B_th or S_n ≤ A_th (truncates at N)']
        ]
        y0 = 5.6
        col_x = [0.6, 2.5, 6.2, 12.7]
        for r_idx, row in enumerate(rows):
            h = 0.85 if r_idx > 0 else 0.65
            y_bot = y0 - r_idx * 0.92
            bg = NAVY if r_idx == 0 else (LIGHT_BG if r_idx % 2 == 1 else 'white')
            fg = 'white' if r_idx == 0 else '#1A202C'
            fw = 'bold' if r_idx == 0 else 'normal'
            ax.add_patch(patches.Rectangle((col_x[0], y_bot), col_x[-1] - col_x[0], h,
                                           facecolor=bg, edgecolor=BORDER, linewidth=1))
            for c_idx in range(3):
                ax.text(col_x[c_idx] + 0.15, y_bot + h / 2, row[c_idx],
                        color=fg, fontsize=13, fontweight=fw if c_idx > 0 or r_idx == 0 else 'bold', va='center')
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 5: Optimization & Setup
        fig, ax = new_slide('4. Minimum-Energy Optimization & Setup', 5)
        ax.add_patch(patches.FancyBboxPatch((0.6, 4.7), 12.1, 1.45, boxstyle='round,pad=0.12',
                                            facecolor=LIGHT_BG, edgecolor=NAVY, linewidth=1.5))
        ax.text(6.65, 5.75, 'minimize   E_δ = 0.5 (|δ_+|^2 + |δ_-|^2)', color=NAVY, fontsize=16, fontweight='bold', ha='center')
        ax.text(6.65, 5.15, 'subject to   P(Receiver i declares QPSK | H_B, δ_+, δ_-) ≥ η = 0.90',
                color=ORANGE, fontsize=15, fontweight='bold', ha='center')
        add_bullets(ax, 0.6, 4.15, [
            'Solver: radial scan (0 to 6A) + bisection on 6 directions and neighbour solutions, then 4D Nelder-Mead.',
            'CRN for optimization (M_opt = 300); independent check (M_eval = 1500), re-verified if ASR < 0.90.',
            'Experiment 1 (N Sweep): Fix SNR_nom = 5 dB, α_c = 1.5; sweep N ∈ {16, 32, 64, 128, 256, 512}.',
            'Experiment 2 (SNR Sweep): Fix N = 64, α_c = 1.5; sweep SNR_nom ∈ {-5, 0, 5, 10, 15, 20} dB.',
            'Experiment 3 (Low SNR): GLRT & ALRT at -5 dB with N ∈ {64, 128, 256}.'
        ], fontsize=14, dy=0.65)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 6: Baseline Validation
        fig, ax = new_slide('5. Baseline Validation (No Attack, N = 64)', 6)
        add_image(ax, 'fig1_baseline_validation.png', [0.05, 0.25, 0.90, 0.58])
        ax.text(0.6, 1.35, '• All 4 receivers achieve 99.6%–100.0% accuracy with near-zero false alarms for SNR_nom ≥ 5 dB.\n'
                           '• At -5 dB, GLRT (63.5%) & ALRT (72.5%) trail ML-LRT/SPRT (82.7%) due to unknown (A, φ).',
                color='#1A202C', fontsize=13.5, va='top', linespacing=1.45)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 7: Experiment 1 (N Sweep)
        fig, ax = new_slide('6. Experiment 1: Effect of Observation Length N', 7)
        add_image(ax, 'fig2_emin_vs_N.png', [0.04, 0.26, 0.45, 0.56])
        add_image(ax, 'fig3_sprt_nstop_vs_N.png', [0.51, 0.26, 0.45, 0.56])
        ax.text(0.6, 1.38, '• ML-LRT E_min drops from ≈0.37 (N=16) to ≈0.23 (N=512), like E_∞ + b/√N; GLRT/ALRT need ~30–70% more.\n'
                           '• SPRT plateaus for N ≥ 32: it stops after ≈11–12 samples, and Wald\'s condition does not involve N.',
                color='#1A202C', fontsize=13.5, va='top', linespacing=1.45)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 8: Experiment 2 (SNR Sweep)
        fig, ax = new_slide('7. Experiment 2: Effect of Nominal SNR (N = 64)', 8)
        add_image(ax, 'fig4_emin_vs_snr.png', [0.04, 0.14, 0.48, 0.70])
        add_bullets(ax, 7.1, 5.7, [
            'Higher SNR shrinks noise scale γ_c,\nlowering E_min across all receivers.',
            'ML-LRT: ≈0.69 (-5 dB) → ≈0.12 (20 dB).\nSPRT: ≈0.71 → ≈0.16; E[N_stop] 62 → 4.',
            'GLRT & ALRT: no attack reaches 90%\nat -5 dB with N = 64 ...',
            '... but the same attack works with\nmore samples (Experiment 3): low SNR\nslows the attacker, it does not stop it.',
            'For SNR ≥ 0 dB, GLRT/ALRT are always\nharder to fool (> 2x ML-LRT at 20 dB).'
        ], fontsize=13.5, dy=0.88)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 9: Perturbation Geometry
        fig, ax = new_slide('8. Why GLRT & ALRT Require More Energy', 9)
        add_image(ax, 'fig5_constellation_attack.png', [0.04, 0.13, 0.46, 0.72])
        add_bullets(ax, 6.8, 5.6, [
            'ML-LRT assumes known phase φ = 0:\nAttacker uses antipodal rotation\n(+A → Ae^{jπ/4}, -A → Ae^{-j3π/4}).',
            'GLRT & ALRT are phase-invariant:\nAny antipodal rotation still fits BPSK!',
            'To fool GLRT/ALRT, the attacker must\nbreak antipodal symmetry by shifting\nboth symbols in +Q.',
            'This symmetry-breaking requirement\nexplains their extra energy cost.'
        ], fontsize=13.8, dy=1.05)
        pdf.savefig(fig)
        plt.close(fig)

        # Slide 10: Conclusion & Future Work
        fig, ax = new_slide('9. Conclusions, Future Work & Code', 10)
        add_bullets(ax, 0.6, 5.85, [
            'ML-LRT is the most vulnerable receiver; E_min decreases monotonically with both N and SNR_nom.',
            'Parameter uncertainty (GLRT, ALRT) provides natural robustness via phase invariance.',
            'SPRT limits the attacker\'s N-advantage through early stopping (E[N_stop] ≈ 12 at 5 dB).',
            'Simple theory (CLT, Wald, large-N KL limit) predicts ML-LRT E_min within a few % and explains SPRT and GLRT/ALRT.',
            'At -5 dB, GLRT/ALRT resist only because N = 64 is too few samples; with more data the attack succeeds.',
            'Future Work: Vary α_c ∈ (1, 2], test 16-QAM/64-QAM, and explore 4-point sequence attacks.'
        ], fontsize=13.5, dy=0.66)
        ax.add_patch(patches.FancyBboxPatch((0.6, 0.95), 12.1, 0.9, boxstyle='round,pad=0.1',
                                            facecolor=LIGHT_BG, edgecolor=BLUE, linewidth=1.5))
        ax.text(6.65, 1.4, 'Public GitHub Repository:  https://github.com/azu-dev/SDET_Project',
                color=NAVY, fontsize=14, fontweight='bold', ha='center', va='center')
        pdf.savefig(fig)
        plt.close(fig)

    print(f'Generated presentation: {OUT_PDF}')


if __name__ == '__main__':
    main()
