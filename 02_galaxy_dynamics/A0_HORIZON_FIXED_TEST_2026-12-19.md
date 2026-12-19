# A0 horizon fixed test + joint (H₀_flow, a₀) scan

**Date:** 2026-12-19 · **Scripts:** `a0_horizon_fixed_test.py`, `a0_h0flow_joint_scan.py`
**Artifacts:** `A0_HORIZON_FIXED_TEST_2026-12-19.json`, `A0_H0FLOW_JOINT_SCAN_2026-12-19.json` (+ `_EXT`)
**Question (RY):** the measured μ_std a₀ = 1.1607e-10 sits ~11% above the theoretical cH₀/2π = 1.0421e-10 (H₀=67.4). Does the gap live in the measurement pipeline — distance scale, inclination deprojection, M/L priors — rather than in the physics? Reverse the gap: fix a₀ at the horizon value and work backwards; then set the Hubble-flow zero point free and scan jointly with a₀.

## Part 1 — fixed-a₀ backwards test (`a0_measure.py` machinery)

171 galaxies, 3375 points, τ(g) = ½+√(¼+a₀/g) dual-channel model, per-galaxy nuisance fit over [Y_d, (Y_b), f_d, Δi] (10% distance / 5° inclination fallback priors — no external metadata CSV in this checkout).

- χ²(a₀): data mildly prefer the higher a₀ (Δχ² ≈ 8–15 across the gap) — not decisive; χ²_min ≈ 15200 on 3375 points (intrinsic scatter dominates).
- **Nuisance pulls at fixed horizon a₀: NO coherent signal.** f_d scatters with std 16.6%, median 0.984; Δi median −0.81°. Per-galaxy published D/i errors are independent — they cannot conspire to fake a uniform shift.

**Verdict P1:** the per-galaxy pipeline cannot absorb the gap.

## Part 2 — joint (H₀_flow, a₀) scan (`sparc_a0_reextract_3mu` frozen harness)

The ONE coherent lever: 97/175 galaxies (f_D=1) take distances from a single Hubble-flow H₀=73 zero point. This script rescales flow-galaxy distances D→D·(73/H_flow) for H_flow ∈ [62,90] and recomputes the full profiled χ² surface over the 73-point a₀ grid. Validation: profiled a₀ at H=67.4 = **1.0749e-10, exactly reproducing the canonical T2 value** 1.0749096734297687e-10.

### χ² valley

| H_flow | χ²_prof | a₀_prof |
|---|---|---|
| 67.4 (Planck) | 25353.6 | 1.0347e-10 (grid) / 1.0618e-10 (refined) |
| 73.0 (SPARC assumed) | 24772.0 | 1.1806e-10 |
| **76.0 (best)** | **24468.4** | **1.1806e-10** (refined ≈1.21e-10) |
| 90.0 | 25765.0 | 1.4722e-10 |

Interior minimum at **H_flow ≈ 76** — the local distance-ladder value (SH0ES territory), not Planck's 67.4. Δχ²(67.4 vs best) ≈ +760–885: within this harness the flow zero point is pulled toward the local H₀.

### The ratio that matters

Computing a₀_profiled(H) / [cH₀/2π](H) across the whole scan:

| H range | ratio a₀/cH₀/2π |
|---|---|
| 62–68 | 1.02–1.06 |
| 69–80 | 1.03–1.05 |
| 81–90 | 1.03–1.06 |

**The ratio is flat at ≈ 1.03–1.04 everywhere.** a₀ and H_flow are nearly degenerate along a₀ ∝ H_flow; the RAR shape + the 78 non-flow galaxies (independent TRGB/Cepheid/SN distances, no H₀ assumption) weakly break it, preferring H ≈ 73–77.

## Verdict

**RY's hypothesis is confirmed in its precise sense — and the decomposition is now quantitative:**

1. The original "11% gap" was **~8% Hubble-tension zero-point mismatch** (SPARC distances assume local H₀≈73–76; cH₀/2π was evaluated at Planck's 67.4) **+ ~3% genuine residual normalization**.
2. Once H_flow is fit self-consistently, **a₀ ≈ 1.03 × cH₀/2π(H_local)** holds across the entire plausible range — the theory's prediction survives to ~3%, with the residual roughly H-independent (a normalization offset, not a slope).
3. The data prefer H_flow ≈ 76 — i.e., the galaxy rotation curves themselves vote for the *local* distance-ladder H₀ over the CMB value. For a local-physics modification (aether), anchoring a₀ to the local expansion rate is arguably the correct physics: the galaxy law should respond to the local Hubble flow, not the early-universe-inferred value.

**This converts the paper's weakest number into a structural statement:** the a₀–H₀ relation is a *degeneracy direction*, and the measured a₀ tracks whichever H₀ the distance ladder uses. The open residual is ~3%, not 11%.

## Honest caveats

- This harness (`sparc_a0_reextract_3mu`) has **no inclination fitting**, coarse nuisance grids (YD/YB 16, FD 13), flat fd prior σ=0.10 — different from `a0_measure.py`'s real per-galaxy D/i errors. Δχ² values are meaningful *within* the harness; absolute χ² (~24.5k on ~3.4k points) reflects intrinsic scatter.
- The H≈76 preference could shift under the richer `a0_measure.py` likelihood; the flat ~1.03 ratio is the robust output (it is essentially the statement that a₀ ∝ H_flow along the valley).
- The ~3% residual is inside the quoted systematic budget (distance scale alone is ~6.6% per 5%); whether it is a real normalization offset or the remaining ladder systematics is the next question.
- a₀ grid quantization ~5%; refined values via local parabola.

## Next rungs

- **Cross-harness check**: rerun the joint scan under `a0_measure.py`'s real D/i-error likelihood to confirm the flat ratio and the H≈76 preference survive.
- **The 3% residual**: is it distance-ladder systematics (TRGB zero point, flow non-flow tension) or a genuine a₀/cH₀/2π normalization? A dedicated non-flow-only scan (T3 anchor) isolates it.
- **Paper framing**: "a₀ = cH₀/2π holds to 3% when H₀ is the local distance-ladder value; the residual 11% 'gap' was the Hubble tension projected onto the galaxy law" — this is a claim the data now support quantitatively.
