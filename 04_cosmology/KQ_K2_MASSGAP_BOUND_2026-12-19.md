# K2 lower bound from the MPS-window mass gap

**Date:** 2026-12-19 · **Agent:** devin_cli · **Script:**
`kq_k2_massgap_bound.py` · **Data:** `KQ_K2_MASSGAP_BOUND.json`
**Builds on:** `KQ_WINDOW_REFINE` (PR #514, merged `688271e1`)

## The gap this closes

The refined scan left K2 **bounded but not measured**: causality
`c_s² ≤ 1` gives K2 ≥ 0.75; the galaxy floor gives K2 ≤ ~300;
the background χ² is flat in w0 over three decades. This adds the
third physical cut — the scalar perturbation mass gap — to convert
"bounded" into a quantitative interval.

## The cut

On the Cosh background the massive branch is
`ω² = c_s²k² + M²` with `M ~ μ = 1/μ⁻¹` (D5 §3.4–3.5; the μ²Φ²
condensate mass). A massive scalar does not cluster below its Compton
scale: for the linear MPS window `k ∈ [0.01, 0.2] Mpc⁻¹` (D5's stated
window), CDM-like growth requires `M ≳ k_max ≈ 0.2 Mpc⁻¹`, i.e.
`μ⁻¹ ≲ 5 Mpc`.

## Result

Across all 21 profiled + extension points:

| cut | K2 bound |
|---|---|
| nominal `M ≥ 0.2` (μ⁻¹ ≤ 5 Mpc) | **K2 ≥ 3.0** |
| conservative `M ≥ 0.3` (μ⁻¹ ≤ 3.3 Mpc) | **K2 ≥ 6.75** |
| galaxy floor (μ⁻¹ ≥ 0.5 Mpc) | K2 ≤ ~300 |
| causality `c_s² ≤ 1` | K2 ≥ 0.75 (weaker than mass gap) |

**Allowed interval: K2 ∈ [3.0, 300] nominal, [6.75, 300] conservative.**
The preferred interior is unchanged: K2 ~ 10–120 (μ⁻¹ ~ 0.8–2.5 Mpc,
M ~ 0.4–1.26 Mpc⁻¹), where the best profiled Δχ² sits and the mass gap
sits comfortably above the MPS window.

Boundary points: the w0 = 3e-7 vertex (K2 = 3.95, M = 0.229) passes the
nominal cut but fails the conservative one — it is the soft edge of
the allowed region.

## Honest boundaries

- The criterion is the same structural level as D5 §3.4: "mass gap above
  the MPS window ⇒ non-clustering scalar ⇒ CDM-like." It is **not** a
  fitted bound — the exact threshold depends on the MPS k-range adopted
  and on the unresolved massive/massless branch question (D5 §3.5
  correction, which stands).
- `M ~ μ` is the estimate used throughout the corpus artifacts; the
  exact M(K2, Z0, λ_s) relation on the Cosh background is the
  perturbation-sector rung still owed.
- This bounds K2 from *structure formation*, not from the background
  likelihood — the two are now complementary: χ² flat in w0, physics
  cuts supply the interval.

## Reproduce

```
python3 kq_k2_massgap_bound.py    # reads KQ_WINDOW_REFINE.json, writes KQ_K2_MASSGAP_BOUND.json
```
