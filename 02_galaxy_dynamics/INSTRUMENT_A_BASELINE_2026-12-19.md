# Instrument A — Weak-Field Condensate Survival Baseline (2026-12-19)

**Status:** `[D]` exploratory single-mode baseline (`INSTRUMENT_A_SURVIVAL_RECEIPT.json`)

## 1. Action-Derived Weak-Field Scalar Equation (SymPy-Verified)

Expanding the Skordis–Złośnik action (`signature (-,+,+,+)`, `C = 2 - K_B`) around the dust condensate minimum `𝒬₀` with `𝒦(𝒬) = ½ K₂ (𝒬 - 𝒬₀)²`:

$$\mathcal{L}_\varphi = \frac{1}{2} K_2\,\dot{\delta\varphi}^2 - \frac{1}{2} C\bigl(1 + \mathcal{J}'(\mathcal{Y})\bigr)\,|\nabla\delta\varphi|^2 + C\,\nabla\Phi\cdot\nabla\delta\varphi$$

yields the Euler–Lagrange equation:

$$K_2\,\ddot{\delta\varphi} - C\bigl(1 + \mathcal{J}'(\mathcal{Y})\bigr)\,\nabla^2\delta\varphi + C\,\nabla^2\Phi = 0$$

with homogeneous dispersion relation `ω² = [C(1 + 𝒥') / K₂] k²`. For `K₂ > 0`, `C > 0`, and `1 + 𝒥' > 0`, the linear mode is strictly stable.

## 2. Nonlinear Cubic-Vertex Mode Scan

Adding the `𝒬`-sector cubic vertex `ε = K₃/K₂` gives the dimensionless single-mode equation:

$$(1 + \epsilon\,\dot{u})\,\ddot{u} + \kappa^2\,u = f(\tau), \qquad \kappa = k/\mu$$

Integrated across `κ ∈ {0.2, 0.3, 0.35, 0.5, 1.0, 2.0, 3.0}`, `ε ∈ {0.0, 0.5, 1.0, 1.5}`, and Gaussian core-passage amplitudes `amp_f ∈ {0.1, 0.25, 0.5}` (84 runs total).

- **Linear & weak cubic (`ε ≤ 0.5`):** modes remain `BOUNDED` across the core-passage impulse.
- **Strong cubic (`ε = 1.5`):** low-to-cluster modes (`k/μ ≤ 1.0`) cross the non-perturbative singular boundary `1 + ε u̇ ≤ 0.05` (`ESCAPE`), while shorter-wavelength modes (`k/μ ≥ 2.0`) remain `BOUNDED`.

## 3. Caveat

This establishes the **quantitative shape of the survival boundary** `(K₃/K₂) · |u̇|_max < 1` as a reusable Python baseline; it does not yet fix `K₃/K₂` from the exact Res Nova `𝒦(𝒬)` parameterization or perform a full 3D multimode merger solve.

## Reproduce

```bash
python3 02_galaxy_dynamics/instrument_a_condensate_survival.py --self-test
python3 02_galaxy_dynamics/instrument_a_condensate_survival.py
```
