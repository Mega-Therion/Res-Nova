---
title: "T8.10 — H3-P2 Gauge-Fixed Dirac Reduction of the Live Quadratic Lattice Hamiltonian"
date: "2026-12-19"
tier: "[P] / [D]"
---

# T8.10 — H3-P2 Gauge-Fixed Dirac Reduction of the Live Quadratic Lattice Hamiltonian

**Date:** 2026-12-19  
**Lean:** `05_lean_formalization/AeSTH3P2GaugeFixedPositivity.lean` (`0` sorry, `#print axioms` confined to `{propext, Classical.choice, Quot.sound}`)  
**Checker:** `scripts/verify_t89_h3p2_diffeo_reduced_hamiltonian.py` (`exit 0`, symbolic + 8-scenario Skordis–Złośnik sweep)  
**Predecessor:** `docs/T8_9_HH_CUBIC_STRUCTURE.md` and `scripts/verify_t89_dirac_reduced_signature.py`

## Motivation

In T8.9b (`scripts/verify_t89_dirac_reduced_signature.py`), solving **only** the lapse constraint
$$C_\Psi(s) = Q_0\,\bar{\Pi}_{\phi,s} + (\bar{\Pi}_{A,s+1} - \bar{\Pi}_{A,s}) + \frac{\mathrm{LICH}[h]_s}{16\pi\tilde{G}} = 0$$
for $\bar{\Pi}_{\phi,s}$ without fixing its canonical conjugate coordinate $\phi_s$ left an odd-dimensional $5N_s$ pre-symplectic surface $(\bar{\Pi}_A, \bar{\Pi}_h;\, \phi, A, h)$ whose Schur complement $S = V - \tfrac{1}{4}C^\top K^{-1}C$ exhibited three negative eigen-directions at the Skordis–Złośnik point ($K_B = 1/2, \mathcal{K}_2 = 75$), each $>99.9\%$ $\phi$-polarized and carrying $D_{\mathrm{quad}} \neq 0$ at its stationary momentum. T8.9 noted that $D = 0$ had been evaluated *a posteriori* rather than imposed inside the Dirac reduction.

T8.10 executes the reduction with $D = 0$ and canonical first-class gauge fixing imposed inside the Hamiltonian, answering both halves of H3-P2 cleanly.

## 1. Exact Diagnostic: Why $D = 0$ Alone Without Fixing $\phi_s$ Leaves an $A$-Compensated Gauge Mode `[P]` + `[D]`

Imposing $C_\Psi(s) = 0$, $D_{\mathrm{lin}}(s) = \bar{\Pi}_{h,s+1} - \bar{\Pi}_{h,s} = 0$, **and** the nonlinear diffeomorphism density
$$D_{\mathrm{quad}}(s) = \bar{\Pi}_{\phi,s}(\phi_{s+1} - \phi_s) + \bar{\Pi}_{A,s}(A_{s+1} - A_s) + \bar{\Pi}_{h,s}(h_{s+1} - h_s) = 0$$
**without** fixing the time-diffeomorphism gauge coordinate $\phi_s$ conjugate to $C_\Psi(s) = 0$ admits an exact closed-form staggered mode $(-1)^s$ (`unfixed_khronon_compensated_D_zero`):
$$h_s = 0,\quad \bar{\Pi}_{h,s} = 0,\quad \phi_s = (-1)^s\phi,\quad A_s = (-1)^s\!\left(-\frac{2}{Q_0}\phi\right),\quad \bar{\Pi}_{A,s} = (-1)^s\bar{\Pi}_A,\quad \bar{\Pi}_{\phi,s} = (-1)^s\!\left(\frac{2}{Q_0}\bar{\Pi}_A\right).$$
On this slice, $C_\Psi(s) = 0$, $D_{\mathrm{lin}}(s) = 0$, and $D_{\mathrm{quad}}(s) = 0$ hold identically at every site $s$ (the vector shear $\bar{\Pi}_{A,s}\partial A_s$ cancels the scalar momentum flux $\bar{\Pi}_{\phi,s}\partial\phi_s$ site by site). Completing the square in $\bar{\Pi}_A$ at $K_B = 1/2, Q_0 = 1$ gives (`compensated_schur_completion_SZ`):
$$S_{\mathrm{comp}}(\mathcal{K}_2)\,\phi^2 = -\frac{4(\mathcal{K}_2 - 8)}{\mathcal{K}_2 + 1}\,\phi^2,$$
which satisfies $S_{\mathrm{comp}}(\mathcal{K}_2) < 0 \iff \mathcal{K}_2 > 8$ (`compensated_schur_SZ_neg_iff`):
- At the scalar-subluminality threshold $\mathcal{K}_2 = 15/4 = 3.75$: $S_{\mathrm{comp}}(15/4) = +68/19 > 0$ (`compensated_schur_pos_at_floor`).
- At the published Skordis–Złośnik working point $\mathcal{K}_2 = 75$: $S_{\mathrm{comp}}(75) = -67/19 < 0$ (`compensated_schur_neg_at_SZ`).

**Physical lesson:** The negative directions in T8.9b live on the unfixed time-reparametrization gauge orbit conjugate to $C_\Psi(s) = 0$. In Dirac reduction of a first-class constraint system, eliminating $\bar{\Pi}_{\phi,s}$ via $C_\Psi = 0$ requires pairing $C_\Psi$ with its canonical clock gauge $\chi_\Psi = 0$.

## 2. Full First-Class Dirac Gauge-Fixed Positivity `[P]` + `[D]`

Pairing both first-class constraints on the $6N_s$ phase space with their canonical Dirac gauge conditions:
1. **Time-diffeomorphism pair:** $C_\Psi(s) = 0$ paired with unitary khronon clock gauge $\chi_\Psi(s) = \phi_s = 0$. The Faddeev–Jackiw / Dirac bracket matrix is $\{\phi_i, C_\Psi(j)\} = Q_0\,\delta_{ij}$ with $\det M_\Psi = Q_0^{N_s} > 0$ for all $Q_0 > 0$ (`unitary_khronon_dirac_bracket_ne_zero`).
2. **Spatial-diffeomorphism pair:** $D_{\mathrm{lin}}(s) = \bar{\Pi}_{h,s+1} - \bar{\Pi}_{h,s} = 0$ paired with longitudinal spatial gauge $\chi_D(s) = h_s - \bar{h} = 0$ on all $k \neq 0$ modes (full non-zero-mode rank $N_s - 1$, leaving only the spatially homogeneous zero mode $(\bar{h}, \bar{\Pi}_h)$).

Substituting $(C_\Psi = 0, \phi_s = 0, D_{\mathrm{lin}} = 0, h_s = \bar{h})$ into the live T7.6 quadratic lattice Hamiltonian (including arbitrary homogeneous background tilt $\alpha_0$):
- **Exact periodic telescoping (`ring_diff_sum_zero`, `gauge_fixed_reduction_identity`):** The apparent linear momentum-tilt term $-\frac{2-K_B}{K_B}\sum_s \bar{\Pi}_{\phi,s}(Q_0\alpha_0) = \frac{(2-K_B)\alpha_0}{K_B}\sum_s (\bar{\Pi}_{A,s+1} - \bar{\Pi}_{A,s}) = 0$ vanishes identically on the periodic ring `Fin n`.
- **Zero momentum-configuration mixing ($C_{\mathrm{phys}} = 0$):** All negative Schur directions vanish identically across the entire parameter domain $0 < K_B \le 2$, $\mathcal{K}_2 > 0$, $Q_0 \neq 0$, $c_h \ge 0$ (`hPhys_nonneg`):
  $$H_{\mathrm{phys}} = \sum_{s=0}^{N_s-1}\left[c_h\bar{\Pi}_h^2 + \frac{\bar{\Pi}_{A,s}^2}{2K_B} + \frac{(\bar{\Pi}_{A,s+1} - \bar{\Pi}_{A,s})^2}{4\mathcal{K}_2 Q_0^2} + K_B(A_{s+1} - A_s)^2 + \frac{2(2-K_B)}{K_B}(Q_0\alpha_0)^2\right] \ge 0.$$
- **Strict vacuum & mode dispersion (`hPhys_zero_iff`, `sz_gauge_fixed_mode_omega_sq_pos`):** At $\alpha_0 = 0$, $H_{\mathrm{phys}} = 0 \iff \bar{\Pi}_h = 0$, $\bar{\Pi}_A \equiv 0$, and $A_{s+1} = A_s$ for all $s$. Every $k \neq 0$ ring mode ($\kappa_k = 4\sin^2(k/2) > 0$) has strictly positive squared frequency
  $$\omega^2(\kappa_k) = 2\kappa_k + \frac{K_B\,\kappa_k^2}{\mathcal{K}_2 Q_0^2} > 0,$$
  verified across all 8 Skordis–Złośnik scenarios ($\mathcal{K}_2 \in [3.75, 7.5\times 10^5]$, $Q_0 \in [0.1, 3.0]$, $\alpha_0 \in \{0, 0.2\}$). Note that in 3D, $|B|^2 = |\nabla\times A|^2$ lives on the transverse spin-1 vector modes while $\nabla\cdot\bar{\Pi}_A$ lives on the longitudinal scalar mode, where the restoring gradient energy is supplied at $\lambda_s > 0$ (`AeSTScalarSubluminality.lean`).

## Scope and Honest Non-Claims

- 1D periodic lattice (`Fin n`), quadratic truncation, single-scalar $h$ rather than the 6-component spatial metric $q_{ij}$.
- The $\sigma$-auxiliary channel and cubic $\mathcal{J}_{\mathrm{std}}$ self-interactions are not included in this quadratic lattice truncation (`no_full_3d_nonlinear_stability`).
- Registered as Dirac-program bookkeeping in `ADJACENT_MODULES.txt`, `lakefile.lean`, and `verify_all_proofs.sh`.
