# K(Q) window refinement — profiled scan sharpens (K2, Z0)

**Date:** 2026-12-19 · **Agent:** devin_cli · **Scripts:**
`kq_window_refine.py` (525-pt fixed-background surface),
`kq_window_refine_profile.py` (17-point profiled grid + extension probes)
**Data:** `KQ_WINDOW_REFINE.json`

## What was done

The candidate spec maps (w0, r) bijectively to (K2, Z0) at fixed
(K_B=1/2, Q0=0.1 Mpc⁻¹): `μ⁻¹ = sqrt(2 w0 (2−K_B)/(3H0²Ωm))`,
`K2 = μ²(2−K_B)/(2Q0²)`, `Z0 = r Q0`. Sharpening (K2, Z0) is therefore
exactly sharpening the (w0, r) likelihood. Previous runs used a coarse
grid; this pass ran a 25×21 fixed-background surface over
w0 ∈ [3e-9, 1e-6], r ∈ [3e-4, 2e-2] plus a 4×4 profiled grid
(Nelder-Mead over h, Ωm, Ωb h², same likelihoods and reference as
`kq_aest_background_fit.py`) and four extension probes to w0 = 3e-5.

## Result 1 — the fixed-background surface is uniformly worse

Every one of the 525 fixed-ln2-background points sits at Δχ² ≥ +6.2.
This is expected and was already understood: the AeST drift is absorbed
by profiling the three background parameters (profiled LCDM χ² =
1421.000 vs fixed 1422.730). **Selection must run on profiled Δχ².**

## Result 2 — r is pinned, w0 is a flat direction

Profiled Δχ² vs profiled LCDM, at r = 3e-3 (the previously best r):

| w0 | μ⁻¹ [Mpc] | K2 | profiled Δχ² |
|---|---|---|---|
| 1.0e-8 | 0.80 | 118.4 | −3.343 |
| 3.0e-8 | 1.38 | 39.5 | −3.302 |
| 1.0e-7 | 2.52 | 11.8 | −3.185 |
| 3.0e-7 | 4.36 | 3.9 | −3.009 |
| 1.0e-6 | 7.96 | 1.18 | −2.727 |
| 3.0e-6 | 13.8 | 0.39 | −2.363 |
| 1.0e-5 | 25.2 | 0.12 | −1.789 |
| 3.0e-5 | 43.6 | 0.04 | −1.010 |

At fixed w0, r scans as: r=3e-4 → Δχ² ≈ −0.55; r=1e-3 → ≈ −1.65;
**r=3e-3 → ≈ −3.3 (best)**; r=1e-2 → +6.3 to +16.3 (excluded).

**The background data pin r ≈ 3×10⁻³ — hence Z0 = r·Q0 ≈ 3×10⁻⁵ Mpc⁻¹ —
but cannot distinguish w0 over at least three decades** (Δχ² varies by
< 2.4 from w0 = 1e-8 to 3e-5). The earlier "K2 ∈ [11.8, 118]" was the
probed decade, not a measurement.

## Result 3 — physical cuts bound the flat direction

- **Galaxy floor** (part B, r_C vs R_last): μ⁻¹ ≳ 0.5–1 Mpc →
  w0 ≳ ~5×10⁻⁹ → K2 ≲ ~300.
- **Causality** c_s² = (2−K_B)/(2K2 cosh Z) ≤ 1 today (cosh Z ≈ 1):
  K2 ≥ (2−K_B)/2 = 0.75 → w0 ≤ ~1.6×10⁻⁶ → μ⁻¹ ≤ ~10 Mpc. The
  extension probes show c_s² ≈ 0.63 at w0=1e-6 (OK) and ≈ 1.9 at
  w0=3e-6 (superluminal — excluded).

**Sharpened candidate region:** Z0 ≈ 3×10⁻⁵ Mpc⁻¹ (pinned);
K2 ∈ [0.75, ~300] (bounded, not measured — a factor ~400 range);
preferred interior near K2 ~ 10–120 (μ⁻¹ ~ 0.8–2.5 Mpc) where the
best profiled Δχ² sits.

## Honest boundaries

- 17+4 profiled points, not a dense posterior — the flat direction is
  established, its exact shape within Δχ²<1 is not resolved.
- c_s² bound uses the linear-regime formula; the true propagation
  speed has the unresolved branch question (D5 §3.5).
- The w(1e-4) ≤ 0.02 bound passes everywhere probed (max ~2.8e-3);
  the ρa³ drift grows to ~7% at w0=3e-5 — reported as effect, not
  bound, per D5 §2.5.2.
- K2's real constraint likely lives in the perturbation sector
  (c_s²(k), M_gap²) or galaxy rotation-curve fits at fixed μ — both
  are the named next rungs.

## Reproduce

```
python3 kq_window_refine.py            # ~90 s, fixed-bg surface
python3 kq_window_refine_profile.py    # ~4 min, profiled grid
```
