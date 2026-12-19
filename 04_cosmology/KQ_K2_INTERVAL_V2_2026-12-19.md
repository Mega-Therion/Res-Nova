# K2 interval v2 — exact SZ stability formulas; retracts PR #515's mass-gap cut

**Date:** 2026-12-19 · **Agent:** devin_cli · **Script:**
`kq_k2_interval_v2.py` · **Data:** `KQ_K2_INTERVAL_V2.json`
**Source:** Skordis & Złośnik, PRD 106, 104041 (2022),
arXiv:2109.13287 — "Linear stability on Minkowski space", eqs. 22, 29, 30
(verified against the arXiv e-print source, not just the PDF).

## The correction

PR #515 (`KQ_K2_MASSGAP_BOUND`) identified the scalar mass gap as
`M ~ μ = 1/μ⁻¹` and used it to bound K2 ≥ 3. **That identification was
wrong.** The published dispersion relations on Minkowski space are

```
Mcal^2 = (2 − K_B)(1 + λ_s) Q0^2 / K_B                    [eq. 22]
ω^2    = c_s^2 k^2 + Mcal^2   (massive branch)           [eq. 29]
ω^2    = 0                    (nonpropagating branch)    [eq. 28]
c_s^2  = (2 − K_B)/(K_2 K_B) · (1 + K_B λ_s / 2)         [eq. 30]
k_*^2  = (1 + λ_s)/λ_s · μ^2                              [k* eq.]
```

At the corpus point (K_B=½, λ_s=1, Q0=0.1 Mpc⁻¹):

- **Mcal = 0.2449 Mpc⁻¹ — independent of K2.** The mass gap is a pure
  (K_B, λ_s, Q0) quantity; it *cannot* discriminate K2. PR #515's
  "K2 ≥ 3" bound is retracted. What survives: Mcal is fixed and sits
  just above the 0.2 Mpc⁻¹ top of the linear MPS window — a
  theory-parameter fact, not a K2 cut.
- **c_s² = 3.75/K2** (not the FLRW background formula used earlier).
  Subluminality c_s² ≤ 1 requires **K2 ≥ 3.75**; c_s² ≤ 0.1
  (SZ-point-like, CDM-friendly) requires **K2 ≥ 37.5**.
- **SZ's own observational bound**: μ⁻¹ must exceed ~1 Mpc or the MOND
  regime would not occur at galaxy (kpc) scales — otherwise the
  oscillatory μ-regime would sit inside the data. μ⁻¹ = 1 Mpc maps to
  **K2 = 75 exactly** — the corpus working point sits on the SZ edge.
  This tightens the upper bound from the galaxy floor's ~300 to ~75.

## Corrected K2 interval

| cut | K2 bound | source |
|---|---|---|
| c_s² ≤ 1 (subluminal) | K2 ≥ 3.75 | SZ eq. 30 |
| c_s² ≤ 0.1 (CDM-friendly) | K2 ≥ 37.5 | SZ eq. 30 |
| μ⁻¹ ≳ 1 Mpc (SZ observational) | K2 ≤ 75 | SZ §IV |
| galaxy floor μ⁻¹ ≥ 0.5 Mpc | K2 ≤ ~300 | PR #514 part B (looser) |

**Allowed: K2 ∈ [3.75, 75] absolute; [37.5, 75] if c_s² ≲ 0.1 is
demanded.** The preferred interior from the background scan
(K2 ~ 10–120) is now squeezed from above by the SZ observational
argument — the surviving comfortable region is roughly K2 ~ 40–75,
μ⁻¹ ~ 1–1.6 Mpc, c_s² ~ 0.05–0.09.

## Per-vertex numbers (profiled grid + extensions)

| w0 | μ⁻¹ | K2 | c_s² (SZ) | k* | profiled Δχ² |
|---|---|---|---|---|---|
| 1e-8 | 0.80 | 118.4 | 0.032 | 1.78 | −3.34 |
| 3e-8 | 1.38 | 39.5 | 0.095 | 1.03 | −3.30 |
| 3.16e-8 | 1.42 | 37.5 | 0.100 | 1.00 | −3.30 |
| 1e-7 | 2.52 | 11.8 | 0.317 | 0.56 | −3.18 |
| 3e-7 | 4.36 | 3.95 | 0.950 | 0.32 | −3.01 |
| 1e-6 | 7.96 | 1.18 | 3.17 | 0.18 | −2.73 |

Vertices with K2 > 75 (w0 ≲ 1.6e-8) sit beyond the SZ observational
edge — allowed by the background χ² but disfavored by the galaxy-scale
argument. Vertex w0=3e-7 has c_s²=0.95 — barely subluminal.

## Honest boundaries

- Minkowski-space formulas; FLRW corrections to Mcal/c_s² on the
  expanding Cosh background are the perturbation-sector rung still owed
  [O].
- μ⁻¹ ≳ 1 Mpc is SZ's order-of-magnitude argument ("must be larger
  than ∼Mpc"), not a sharp measurement — K2 ≤ 75 inherits that softness.
- The ω=0 nonpropagating mode and the k* negative-Hamiltonian window
  (k < k*, k* = √2μ for λ_s=1) are noted: at the smallest-μ⁻¹ vertex
  k* = 1.78 Mpc⁻¹ exceeds SZ's "k* ≲ Mpc⁻¹" comfort scale — the edge
  of the window is where their argument is weakest.
- All stability conditions pass on the window: 0 < K_B < 2,
  λ_s > −1, K2 > 0, K_QQ > 0.

## Reproduce

```
python3 kq_k2_interval_v2.py   # reads KQ_WINDOW_REFINE.json, writes KQ_K2_INTERVAL_V2.json
```
