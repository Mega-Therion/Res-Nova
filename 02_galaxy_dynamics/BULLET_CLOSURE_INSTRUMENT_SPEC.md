# O9 closure instrument — specification
**Date:** 2026-12-19 · companion to `BULLET_HARD_BOUNDARY_2026-12-19.md` (PR #530) · status: instrument specified, reduced pilot running

## The isolated question

Three analytic facts isolate the crux before any numerics:

1. **Algebraic phantom follows baryons** — closed (`BULLET_HARD_BOUNDARY` item 1).
2. **Quasi-static reduction is self-inconsistent in the collision** — τ_src/τ_field = 0.08–0.25 (item 2). The field does not re-equilibrate during the event; whatever it does is dynamical memory, not slaving.
3. **EFE suppression of galaxy-halo amplification** — in the cluster's deep potential, member galaxies sit in an external field of order the cluster acceleration. Where that external field exceeds a₀, the galaxies' internal MOND amplification is suppressed (standard external-field effect, the reason even classical MOND needs residual cluster mass). The lensing peak therefore *cannot* be supplied by enhanced halos of member galaxies: the same physics that makes rotation curves flat isolates them in a cluster.

Consequence: the only surviving carrier candidate is the **cosmological oscillating φ component** — the dust-mode condensate occupying the CDM slot of the background fits — clustered during structure formation. The closure question in final form:

> Does the oscillating condensate survive as a collisionlessly clustered component at cluster scale in the late universe, or does it convert entirely into the quasi-static slaved configuration inside deep potentials?

This is the dual-role consistency question (D5/§2.5 tension) made falsifiable. Note what it is not: it is not a question about the collision dynamics per se — if the clustered dust component exists, it is collisionless by construction and the Bullet follows as in ΛCDM. **The Bullet is decided at the survival question, upstream of the collision.**

## Why this matters for instrument design

A merger simulation answers the wrong question if the survival question is open. The correct instrument order is:

- **Instrument A (decides O9):** nonlinear time-dependent scalar evolution of a condensate perturbation inside a *static* deep gravitational potential well — does the oscillating dust-mode persist (survival) or drain into the quasi-static configuration (conversion)? Output: survival fraction vs time, kill criteria below.
- **Instrument B (only if A returns survival):** the two-blob collision geometry advecting the surviving component — essentially bookkeeping, since collisionless advection is then automatic.

## Instrument A specification

System: the nonlinear scalar sector of AeST in a fixed external potential Φ_ext (cluster-depth), weak-field metric — the same equation class as `kq_flrw_nonlinear.py` but zero-hydrodynamic-background, inhomogeneous, 3D (or axisymmetric 2D).

IC: homogeneous oscillating dust-mode condensate (amplitude set by the cosmological background density at z=0) + a clustered perturbation of realistic contrast, inside Φ_ext of cluster depth (~10⁻⁴–10⁻³ c²).

Evolution observables:
- oscillating-component energy density inside the well vs time (survival fraction)
- flux of energy out of the well / into the quasi-static mode
- time-averaged effective pressure of the surviving component (dust test)

Kill criteria (pre-registered here):
- **KILL** — oscillating fraction inside the well drains below 10% of initial within 1 Gyr, or the surviving component acquires time-averaged ⟨w⟩ ≳ 0.1: condensate does not survive clustered → no in-action collisionless carrier → **baryon+scalar sector fails colliding clusters, scoped**.
- **SURVIVE** — oscillating fraction persists ≳ 50% over 1 Gyr with ⟨w⟩ ≲ 0.05: carrier exists in-action; proceed to Instrument B.

## Non-claims

- Instrument A is a nonlinear scalar PDE evolution in a fixed external potential — it is not the full tensor-scalar system; the aether-vector back-reaction is not modeled.
- A reduced pilot (1D/2D, simplified kinetic structure) can *detect* the draining mechanism but cannot decide the kill criteria quantitatively — it is a pilot, not the verdict.
