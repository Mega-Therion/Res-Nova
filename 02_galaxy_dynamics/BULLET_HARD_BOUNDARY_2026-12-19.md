# O9 derivation — Bullet Cluster hard boundary and the single closure computation

**Date:** 2026-12-19 · **Tier:** `[D]` for items 1–3 (arithmetic on corpus parameters); `[O]` for item 4 (the undecided regime question) · **Method note:** this document replaces the exploratory framing. It states hard boundaries first, names the one in-action candidate concretely, and reduces the open question to a single decidable computation with pre-committed verdicts in both directions.

---

## 1. Hard boundary — baryon-only fails (final, no resurrection)

The algebraic QUMOND phantom of μ_std, evaluated on the two-blob toy
(`SHEAR_SELECTIVE_OPERATOR.md`, 96³ grid), peaks on the gas whenever the
gas is the heavier baryon. This is not a numerical accident of the toy:
it is algebraic. The phantom density is *defined* by

4πG ρ_ph = ∇·((ν−1)∇Φ_N),   ∇²Φ_N = 4πG(ρ_★ + ρ_g),

so ρ_ph is a fixed linear-algebraic functional of the instantaneous
baryon distribution. No rearrangement, grid refinement, or
interpolation-function choice can move the peak off the dominant
baryon, because the phantom carries no independent degrees of freedom.
**Within the baryon-only + algebraic-phantom sector, colliding clusters
fail. This is closed.**

## 2. Hard boundary — the toy is not AeST's collision prediction

The algebraic reduction is the *quasi-static limit* of a dynamical
field equation. Its validity requires the source to evolve slowly
compared with the field's response time across the region of interest.

In the Bullet geometry, with corpus numbers:

- lensing-region scale L ≈ 250 kpc (the observed offsets are 150–250 kpc)
- scalar sound speed at the galaxy-consistent point (K_B = 0.5, 𝒦₂ = 75,
  𝒬₀ = 0.1, from the D3 chain): c_s ≈ 600–750 km/s
- sound-crossing time τ_field ≈ L/c_s ≈ **330–410 Myr**
- source evolution time τ_src: galaxy–gas separation velocity
  v_★ − v_g ≈ 3000–4500 km/s develops the observed 150–250 kpc offsets in
  **τ_src ≈ 33–81 Myr**

τ_src/τ_field ≈ 0.08–0.25 < 1. The baryon distribution is rearranged
several times faster than the field can re-adjust across the lensing
region. The quasi-static reduction is therefore **self-inconsistent in
the collision geometry**: the toy computes the prediction of an
approximation outside its domain of validity. It constrains
QUMOND-as-algebra. It does not constrain the time-dependent AeST system.

This arithmetic is `[D]`: it uses only the corpus' own parameters and
the observed collision scales. Its consequence is narrow and exact —
the falsifier as currently written is disarmed, **not** the threat
removed. What the theory actually predicts requires the time-dependent
equations, which is item 4.

## 3. Hard inventory — exactly one in-action candidate

The action's stress-energy content in the cluster regime:

| component | collisional? | budget | verdict |
|---|---|---|---|
| gas | yes (shocks) | dominant baryon | displaced — the problem |
| galaxies/stars | no | ~1/7–1/10 of gas | collisionless but insufficient |
| algebraic phantom ρ_ph | n/a | slaved to baryons | not independent — item 1 |
| **oscillating φ condensate** | **no — pressureless on time-average** | **Ω_c-scale by construction** | **the candidate** |

The φ condensate is not an added species: in the corpus cosmology it
already occupies the CDM slot — ρ_φ(a) ∝ a⁻³ B(a)/B(1) in the background
fits (`KQ_AEST_BACKGROUND_FIT_2026-12-19.md`), and the joint
background+galaxy-safe window sits at w₀ ~ 3×10⁻⁸–10⁻⁷ (μ⁻¹ ~ 1–1.8 Mpc),
r ~ 10⁻³–3×10⁻³, with the best AeST point *beating* ΛCDM by Δχ² = −3.3.
Its abundance is therefore the full dark-matter abundance — the budget
question that kills most modified-gravity cluster answers is satisfied
by construction. Its time-averaged equation of state in the oscillating
regime is dust-like — collisionless by construction. The mass period at
μ⁻¹ = 1.4 Mpc is T ≈ 29 Myr, short against the collision evolution
(33–81 Myr), so the oscillation-averaged pressurelessness is adequate
through the event.

## 4. The single closure computation `[O]`

Everything reduces to one binary question:

**In the collision geometry, does the condensate configuration remain
in its oscillating, pressureless, collisionlessly-clustered regime —
concentrated in the deep galaxy-centered potential wells — or does it
re-slave to the total baryonic potential?**

- If the former: ρ_× is specified — it *is* the φ condensate, the
  lensing peak rides the galaxies, and the Bullet is consistent with the
  action with no new ingredients.
- If the latter: the condensate reproduces the algebraic failure
  dynamically, no other in-action candidate exists, and the correct
  statement is the scoped one: **the theory's baryon+scalar sector
  fails colliding clusters**. That verdict is pre-committed here; it
  does not get softened if it lands.

The computation that decides it: time-dependent integration of the
AeST scalar equation in the two-blob collision geometry — initial
condition the pre-collision equilibrium condensate of the merged
cluster, sources separated at the observed speeds, endpoints compared
against the observed lensing-peak positions. Inputs all exist in-repo:
the scalar equation structure (`kq_flrw_nonlinear.py` machinery is the
cosmological analog), cluster mass models (`clusters/`), the μ⁻¹ window
(Part A above). This is the exact closure computation for O9, and it is
the only remaining one: nothing else stands between the theory and a
verdict.

## What this document retires

- The ρ_× "intension" placeholder in `BULLET_OFFSET_EQUATION.md` — the
  role is now either filled by the named condensate or empty. No
  unnamed role is carried.
- Any further use of the two-blob algebraic toy as evidence about the
  Bullet in either direction — it is outside its approximation domain
  (item 2).
- Exploratory condensate-tracking narratives. The question is the
  binary in item 4 and it is decided by the integration named there or
  not at all.
