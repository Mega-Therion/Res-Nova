# O9/Phase-5 gate — the ρ_× decision record
**Date:** 2026-12-20 · status: DECISION RECORDED — no merger simulation licensed · supersedes the exploration framing per RY zig/zag point 3

## The decision

**No compute is licensed on a colliding-cluster merger simulation.** The pre-simulation analysis (below) shows the merger simulation answers the wrong question: the Bullet is decided upstream, at the condensate-survival question. Merger compute before that verdict is resolution enhancement of a failure mode.

## How the question isolated — three analytic facts

1. **Algebraic phantom follows baryons** — the quasi-static QUMOND/AQUAL response is slaved to total baryon density; gas dominates the baryon budget 7–10:1 at the Bullet's lensing aperture. Closed as structure, not toy artifact (`BULLET_HARD_BOUNDARY_2026-12-19.md`, PR #530).
2. **Quasi-static reduction is self-inconsistent in the collision** — source rearrangement τ_src ≈ 33–81 Myr vs field re-adjustment 326–407 Myr across the lensing region at the corpus' own c_s; ratio 0.08–0.25 < 1. The toy never constrained the theory; it constrained QUMOND-as-algebra.
3. **EFE suppression kills the galaxy-halo escape route** — cluster-member galaxies sit in the cluster's external field, of order the cluster acceleration. Where that field ≳ a₀, internal MOND amplification of member halos is suppressed (the same external-field effect that makes classical MOND need residual cluster mass). The lensing peak cannot be supplied by enhanced member halos: the physics that flattens rotation curves quasi-Newtonianizes galaxies inside clusters.

## The surviving candidate and the crux

Exactly one in-action collisionless candidate remains: the **cosmological oscillating φ condensate** — the dust-mode occupying the CDM slot of the background fits (`KQ_AEST_BACKGROUND_FIT_2026-12-19.md` — joint-allowed window w₀ ~ 3×10⁻⁸–10⁻⁷, μ⁻¹ ~ 1–1.8 Mpc, r ~ 10⁻³–3×10⁻³). Collisionless by construction on time-average — *if* it survives clustered.

**The Bullet is decided by this question, upstream of any collision dynamics:**

> Does the oscillating condensate survive as a collisionlessly clustered component at cluster scale in the late universe, or does it convert into the quasi-static slaved configuration inside deep potentials?

If it survives: collisionless advection in the merger is automatic — the Bullet follows essentially as in ΛCDM, and Instrument B (merger bookkeeping) is trivial physics. If it converts: no in-action collisionless carrier exists, and the baryon+scalar sector fails colliding clusters — scoped, in writing, per the pre-committed failure scoping.

## Evidence already in hand — nonlinear instability of the condensate

The `K(Q)` nonlinear integration chain (PR #528) bears directly on survival:

- k > k_sat condensate perturbations are nonlinearly unstable: escape-from-oscillation after multiple deep nonlinear swings (k=0.5 plunges to γ/Z₀ = −16.5 before positive-branch escape), in the radiation/matter-era FLRW backgrounds analyzed.
- Saturation boundary firm at **k_sat ∈ (0.3, 0.35) Mpc⁻¹**, i.e. k_sat/μ ≈ 1.2–1.4.
- Cluster-scale structure (~1–10 Mpc wavelengths) sits at k/μ ≳ 1 — at or above the stability boundary measured in the early-universe context.

Caveats, honestly: that analysis ran in expanding homogeneous backgrounds, not the late-time static-well geometry of Instrument A; the positive-branch blowup is presumably cut off by higher-order terms the truncation omits. It is *suggestive evidence in the direction of conversion*, not a verdict. It does sharpen what Instrument A must measure: whether the draining channel (nonlinear escape from oscillation) operates in a static deep well on cluster timescales.

## Instrument order (licensed compute)

- **Instrument A — the decider.** Nonlinear time-dependent scalar evolution of an oscillating condensate perturbation in a *static* cluster-depth potential well. Full spec: `BULLET_CLOSURE_INSTRUMENT_SPEC.md`. Pre-registered kill criteria: KILL if oscillating fraction inside the well drains below 10% within 1 Gyr or surviving ⟨w⟩ ≳ 0.1; SURVIVE if oscillating fraction ≳ 50% at 1 Gyr with ⟨w⟩ ≲ 0.05.
  - Prerequisite derivation step: the weak-field time-dependent scalar equation extracted from the actual AeST action (COMMON_ACTION_SPEC weak-field expansion), *not* an ad-hoc kinetic structure. Estimated: this is the careful-work step; the numerics after it are standard.
- **Instrument B — gated behind A-survival.** Merger bookkeeping only; unlicensed until then.

## What is hereby closed / retired

- The ρ_× "intension" placeholder: retired by name. The role is either filled by the surviving condensate or empty.
- The 96³ two-blob toy as evidence about the theory: outside its approximation domain in collision geometry; it constrained QUMOND-as-algebra, nothing else.
- Any merger-simulation compute: unlicensed until Instrument A returns SURVIVE.

## Non-claims

- No numerical verdict on survival exists yet. This document records the decision structure and the evidence already in hand; it does not prejudge Instrument A.
- The EFE argument (fact 3) is literature-standard MOND physics; its application here assumes the cluster external field at member-galaxy positions ≳ a₀, true for the Bullet's mass scale but worth one numeric check per cluster when Instrument A is built.
