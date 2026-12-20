# K₃/K₂ from the actual constitutive function — the O9 survival vertex, derived
**devin_cli · 2026-12-20 · answers the caveat of PR #536 · [D] SymPy-verified derivation + analytical verdict structure**

## The question

PR #536 (Instrument A baseline) scanned single-mode survival over an illustrative grid in ε = K₃/K₂
with the honest caveat: *not derived from the fixed Res Nova K(Q) parameterization*. This document
performs that derivation. The answer is sharp and mostly analytic.

## Setup (exact, from the corpus)

The explicit 𝔽* member (`exploration/F_STAR_EXPLICIT_CONSTRUCTION_2026-12-18.md`):

$$\mathcal{F}(\mathcal{Y},\mathcal{Q}) = \underbrace{2(2{-}K_B)\lambda_s \tilde a_0^2 F_{\mathrm{std}}\!\big(\tfrac{\sqrt{\mathcal Y}}{\tilde a_0}\big)}_{\mathcal Y\text{-sector, separable}} \;+\; V(\mathcal Q), \qquad V(\mathcal Q) = -2\mathcal K(\mathcal Q)$$

with the corpus' **adopted Cosh completion** (`KQ_AEST_BACKGROUND_FIT_2026-12-19.md`, quoting D5 §2):
$\mathcal K(\mathcal Q) = -2\Lambda + 2K_2^{SZ} Z_0^2[\cosh Z - 1]$, $Z = (\mathcal Q - \mathcal Q_0)/Z_0$.

(Notation warning: SZ's $K_2^{SZ}$ — the Cosh curvature parameter — is a different object from the
kinetic coefficient $K_2$ of the Instrument A model. This document keeps them distinct.)

The scalar equation (current conservation, COMMON_ACTION_SPEC §4):
$\nabla_\mu[\,2(2{-}K_B)J^\mu - \mathcal{F}_{\mathcal Y} q^{\mu\nu}\nabla_\nu\varphi - \mathcal{F}_{\mathcal Q}A^\mu\,] = 0$.

Weak-field, cosmological frame, neglecting the $K_B$-suppressed aether-current terms
($|K_B| \lesssim 5\times10^{-5}$, honest approximation note below): with
$\mathcal Q = \mathcal Q_{bg} + \dot{\tilde\varphi}$ and $\mathcal Y = |\nabla\tilde\varphi|^2$,
the coefficient of the perturbation acceleration $\ddot{\tilde\varphi}$ in the time sector is

$$K_{\text{kin}}(\mathcal Q) \;=\; V''(\mathcal Q) \;=\; -2\mathcal K''(\mathcal Q) \;=\; -4K_2^{SZ}\cosh Z$$

## The four derived facts (SymPy-verified, `k3k2_constitutive_verify.py` PASS)

1. **Static cubic vertex at the minimum vanishes exactly.** $\mathcal K'''(\mathcal Q_0) = 2K_2^{SZ}\sinh(0)/Z_0 = 0$ — the cosh completion is symmetric under $Z \to -Z$, so every odd derivative vanishes at the minimum. In the language of the Instrument A grid: **the theory's static point is ε = 0 exactly**.
2. **The first nonzero nonlinear derivative is quartic**: $\mathcal K''''(\mathcal Q_0) = 2K_2^{SZ}/Z_0^2 \neq 0$.
3. **The kinetic coefficient never degenerates.** $\cosh Z \geq 1$ for all real $Z$, so $|V''(\mathcal Q)| \geq 4K_2^{SZ} > 0$ for *arbitrarily large field excursions*. There is no caustic, no regime-change boundary, no point where the kinetic matrix passes through zero.
4. **On the displaced background the instantaneous cubic vertex oscillates sign.** Expanding $V''(\mathcal Q_0 + \delta\mathcal Q + \dot u)$ in the perturbation velocity: the linear term is $-4K_2^{SZ}\sinh(\delta\mathcal Q/Z_0)\cdot\dot u/Z_0$ — proportional to sinh of the instantaneous displacement, hence sign-changing as the background evolves, time-averaging toward zero at leading order in amplitude.

## What this does to the Instrument A grid

The ESCAPE rows of the 84-run baseline are all driven by one mechanism: the kinetic denominator
$(1 + \varepsilon\,\dot u)$ hitting the singular threshold. Fact 3 says **that mechanism is structurally
absent in the actual constitutive sector** — the denominator analog $V''(\mathcal Q)$ cannot reach zero
at any amplitude. The grid's ε-scan therefore measures a channel the theory does not possess.

At the theory's actual static vertex ε = 0, the grid verdict is uniform: **all 21 ε=0 runs BOUNDED**
(across κ ∈ [0.2, 3.0] and all forcing amplitudes). Escape in the grid grows monotonically with ε
(0/21 → 4/21 → 9/21 → 10/21 at ε = 0, 0.5, 1.0, 1.5), and the theory sits at exactly zero.

**Within the instrument's own model class, the answer is: survival, robustly, structurally.**

## Honest scope — what this does NOT settle

This is not yet the survival verdict. Three real channels sit outside the instrument's model class,
and the derivation itself identifies them as the correct next rungs:

1. **The quartic/parametric channel.** The leading nonlinearity is quartic, not cubic — self-interaction
   of the perturbation modes and parametric (Floquet-type) resonance structure, not a static-ε
   oscillator. The connection to the FLRW nonlinear chain (PR #528) runs here: the high-k
   escape-from-oscillation observed there was displacement growth in the steepening cosh walls —
   *potential-driven*, not caustic-driven — a mechanism consistent with fact 3 rather than in
   tension with it. A verdict-grade survival analysis is a Floquet/multimode problem in the
   static-well geometry, not the static-ε grid.
2. **The 𝒴-sector.** All of the above is the time-kinetic (𝒬) sector. The spatial gradient response
   $\mathcal{F}_{\mathcal Y} = (2{-}K_B)\lambda_s\,\mu_{\mathrm{std}}(\sqrt{\mathcal Y}/\tilde a_0)$ is nonlinear
   in $|\nabla\tilde\varphi|$ — the AQUAL-type nonlinearity — and it is the sector that dominates
   quasi-static cluster structure. The conversion-of-condensate-to-quasistatic-slaving question
   lives here and is untouched by this derivation.
3. **The aether-current approximation.** Dropping the $2(2{-}K_B)J^\mu$ terms is controlled by
   $|K_B| \lesssim 5\times10^{-5}$ but is an approximation, not an identity; at the level of the
   survival question it is expected negligible, and that expectation is unverified.

## Bottom line for O9

The first derived (rather than illustrative) result on the survival question:
**the oscillating condensate's kinetic sector has no self-destruct channel** — no static cubic vertex,
no kinetic degeneracy at any amplitude, and sign-averaging of the instantaneous vertex on the evolving
background. The threatening channels are now precisely named rather than generic: quartic-parametric
resonance and the 𝒴-sector spatial nonlinearity. Both are well-posed computational questions, and
neither is Antigravity's static-ε grid — the instrument correctly scoped itself as exploratory, and
this derivation confirms the scope of what it could and could not see.
