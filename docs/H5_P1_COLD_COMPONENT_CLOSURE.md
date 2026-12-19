# H5-P1 — Cold-component closure attempt (DISCHARGED AS A NEGATIVE)

**Date:** 2026-12-19 · **Author:** Devin · **Tags:** `[D]` computed · `[X]` closure excluded · `[O]` residual sharpening

## The obligation

`docs/H5_EFFECTIVE_FLUID_PACKET.md` P1: the joint Planck `plik_lite` + DESI
BAO fits carry a free cold component ω_cdm. The question: is ω_cdm fixed by the
theory's other inputs, or is it a genuine fit parameter?

## The candidate derivation — and why it fails

Candidate: flatness + the Ω_Λ = ln2 boundary + standard radiation + BBN ω_b
uniquely fix the cold component:

    Ω_m = 1 − ln2 − Ω_r
    ω_cdm = Ω_m·h² − ω_b

At the joint Planck+SPARC chain's posterior
(`joint_planck_sparc/JOINT_LITE_FD1_POSTERIOR.json`, 14,400 accepted steps,
converged R−1 = 0.042):

| Quantity | Value |
|---|---|
| H0 posterior mean | 69.417 ± 0.580 km/s/Mpc |
| Ω_m predicted by ln2 closure | 0.3068 |
| ω_cdm predicted | **0.1251** |
| ω_cdm posterior | **0.11560 ± 0.00124** |
| Pull | **7.6σ — excluded** |

The ln2-closure prediction is ruled out under this H0. ω_cdm is **not** fixed
by flatness + ln2 + ω_b. It remains a fit parameter `[D]` — H5-P1 closes as a
negative.

## What the failure sharpens (the useful residue)

Reading the closure backwards: the fitted matter density implies

    Ω_de(z=0) = 1 − Ω_m − Ω_r = 0.7128

against ln2 = 0.6931 — a **+2.9% offset at z=0**. This is not a contradiction
with the ledger, which already tags "Ω_Λ(z=0) = ln2" as an *open present-epoch
boundary relation* `[O]`, not a fitted value. Two readings survive:

1. **ln2 is asymptotic, not present-epoch.** If Ω_de approaches ln2 at late
   times (a → boundary), the measured 0.713 at z=0 is the transient value, and
   the +2.9% is the distance from the attractor — a number the theory would
   need to produce from the Q⁴ tracker dynamics, not a free parameter.
2. **ln2 at z=0 is excluded** under the chain's H0 ≈ 69.4. Either reading is
   honest; which one is live depends on whether ln2 is claimed as a z=0
   boundary condition (ruled) or an asymptotic one (open).

The narrowing is the point: H5-P1 asked "is ω_cdm derived?" Answer: **no —
but the residual is now one named number**: the 0.713 vs 0.693 offset, whose
origin is the tracker equation-of-state integral, not a fit dof.

## Sources

- Chain: `04_cosmology/joint_planck_sparc/chains/lite_fd1.1.txt`
  (sha256 `87062d8e…`, receipt `JOINT_LITE_FD1_RECEIPT.json`)
- Closure candidates enumerated and discriminated in
  `TWOPI_HUBBLE_FORM_AUDIT_2026-09-16.md`; DESI Δχ² = +1.8 joint-consistency
  line in `OPEN_PROBLEMS_AND_TESTS.md` §O2 test path.
- Arithmetic: `ω_r = 2.473×10⁻⁵(1+0.2271·3.046)`; ln2 = 0.693147; all in the
  chain's own posterior units.
