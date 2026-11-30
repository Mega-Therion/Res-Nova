# Screening on the tidal coordinate: GW speed, well-posedness, SPARC and Cassini

> **SCOPE NOTICE (2026-11-21):** Solar-system tidal screening as a required gate for `μ_std` is **withdrawn** under [`GALAXY_LAW_SCOPE_2026-11-21.md`](GALAXY_LAW_SCOPE_2026-11-21.md) and [`../OUTSIDE_GALAXIES.md`](../OUTSIDE_GALAXIES.md) (Erratum `E-16`). `μ_std` is the galaxy law scored on galaxies, while ordinary Newtonian gravity and GR govern the high-acceleration regime (local, solar-system, and intra-galactic interior); computed numbers below remain archived as historical exploratory records only.

**Tier:**  `[D]` for §1–§2.  `[E]` for §3  (SPARC,  Cassini).  `[X]` for the curvature-built coordinate, the linear-onset form S1, and the AeST single-scalar form. `[O]` for the new constant x*, which RY admitted on 2026-10-15 under a refined rule (§5). **`[X]` since 2026-10-16 for the surviving form as built** (QUMOND, Φ_N's tidal tensor, S2, with the Lagrangian's zero C = 0): its shell term empties the observed Oort peak (`OORT_TORQUE_2026-10-16.md`). A variant with C ≠ 0 is `[O]` and untested.

**Date:**  2026-10-15. This follows  `06_foundations/SETA_EXTERNAL_FIELD_SCREENING.md` §5: a  gradient  cannot  tell a compact body's surroundings from a galactic disk, and the tidal tensor can.

**Checks:**  `02_galaxy_dynamics/tidal_screening_consistency.py` (exit 0,  five sabotaged copies  exit  1)  and `02_galaxy_dynamics/tidal_screening_sparc_cassini.py`, pre-registered in `639fa63` before its first run.

---

The  screening term is  −F S(x). Here  F  >  0 is the MOND scalar sector, x = c²‖∇∇Φ‖/a₀² (Frobenius norm) and S decreases from 1. Two forms are carried: S1 = 1/(1 + x/x*) and S2 = 1/(1 + (x/x*)²). Nothing natural fixes x*, because x ≫ 1 everywhere: the Sun's MOND radius has x = 1.8×10¹², a galactic disk at R₀ has 3.9×10⁷, and intergalactic space has about 8.

## 1. Gravitational-wave speed

- **Built  from curvature `[X]`.**  In the aether  frame  the  tidal tensor is E_ij = c²R_0i0j. For a TT wave, E_ij = −ḧ_ij/2, so S(x) carries second time derivatives of h. That is an Ostrogradsky ghost. Its ḧ² term exceeds the Einstein–Hilbert kinetic term by 5×10¹⁸ to 2×10³¹ at 100 Hz, and by 0.05 to 2×10¹¹ at 10 nHz. Linear theory around the background fails for amplitudes above 3×10⁻³⁵ in a galaxy and 7×10⁻⁴² between galaxies.
- **Built from the scalar's own spatial Hessian `[D]`.** Here h enters only through Christoffel symbols, multiplied by ∇Φ_s and Φ̇_s, so first derivatives only. Inside galaxies the tensor kinetic term moves by at most 1.4×10⁻¹⁹. Between galaxies, S2 moves it by at most 1.6×10⁻¹⁹. S1 moves it by 1.9×10⁻¹⁵ to 2.3×10⁻¹⁰, which is past GW170817's ~10⁻¹⁵. The upper end assumes the scalar drifts at φ̇ ~ H₀. S1's onset is linear in ‖H‖, so it is not analytic in the Hessian, and that is what fails. S1 is out `[X]`.

## 2. Well-posedness

- **AeST's  single-scalar (AQUAL) form  `[X]`.** The Legendre–Hadamard  condition  on  the highest derivatives of J·S(x(H)), with J > 0, fails for every decreasing S, at every point. Along a direction ξ with ξ·H·ξ = 0, the second variation is J S′(x)(c²/a₀²)/‖H‖ < 0. The scalar's energy is then unbounded below at short wavelengths, and those modes grow.
- **QUMOND two-field form `[D]`.** Varying Φ still gives ∇²Φ_N = 4πGρ, with no S in it. Φ then obeys a linear Poisson equation whose source is built from Φ_N, so the static problem is well-posed. The form left is: QUMOND, x from Φ_N's Hessian (the Newtonian tidal tensor), and S2. Its covariant completion is open `[O]`; it is not AeST.
- **What the split decides `[D]`, `[O]`.** Without screening, AQUAL (one field) and QUMOND (two fields) are mirror readings of MOND. Their interpolating functions are inverses (xμ(x) = y exactly when yν(y) = x), and on round systems they give the same curve. The tidal screen breaks the mirror. It is well-posed only in the two-field reading, where Φ_N supplies the tide without S entering its own equation, and there the action also requires the W term (`TIDAL_WIDE_BINARY_2026-10-15.md` §1). AeST reduces to AQUAL in the weak field (`sz_aqual_reduction`), the reading in which the screen fails Legendre–Hadamard, so AeST as written cannot host it. A covariant home needs a second field to read the tide from, as in Milgrom's bimetric MOND (2009), whose nonrelativistic limit is QUMOND `[C]`. That is open `[O]`.

## 3. Cassini and SPARC `[E]`

Run  as pre-registered in  `639fa63`, at the  live  a₀  = 1.1607×10⁻¹⁰ m/s². **Superseded for the model on 2026-10-16.** These runs solve the divergence form, which drops the term the action produces when x is varied (`TIDAL_WIDE_BINARY_2026-10-15.md` §1–§3). In the action form, Cassini sets x* = 7.04×10¹¹ and SPARC is again unchanged (Δχ² = −0.0004).

- **Cassini.**  Calibrated on Cassini  alone, the least  screening  that  passes is x* = 2.84×10¹², about 1.6 times the Sun's MOND-radius x. Q₂ falls from 19.0 and 20.0 to 5.20 and 3.45 ×10⁻²⁷ s⁻² at g_e = 1.9 and 2.4 ×10⁻¹⁰, against the 2026 bound's 2σ value of 5.2. The screened integrator reproduces the unscreened Q₂ at cH₀/2π, and a constant S scales it exactly.
- **SPARC.** At that x*, over 171 galaxies, the total χ² stays at 18123.5 (Δχ² = −0.00) for every thickness bracket: in-plane tides only, h_z = 0.3 kpc and 0.1 kpc. The largest change of g anywhere is 1.9×10⁻⁷. The largest galaxy x is 1.9×10¹⁰, two decades below x*. That is a pass under K1, but a weak test: it passes by construction once x* sits between galaxies and the Sun.

## 4. Predictions, stated and not tested

S  at x*_A =  7.04×10¹¹ (action form).  The  wide-binary  prediction is the two-body computation in `TIDAL_WIDE_BINARY_2026-10-15.md` §4, which replaces the single-point proxy this table carried on 2026-10-15.

| System | S |
|---|---|
| Dwarf spheroidal, ρ ~ 0.1 M☉/pc³ | 1.000 |
| Globular-cluster core, 10³ / 10⁴ M☉/pc³ | 0.78 / 0.03 |

x*_A  corresponds to the  tidal field of  about  2×10³  M☉/pc³, a globular-cluster core density, so the model predicts Newtonian cores and unscreened outskirts within one cluster. The pre-registered wide-binary orientation test (Amendment A) was not touched.

## 5. Against the screening kill criteria pre-registered on 2026-10-14

| Criterion | Result |
|---|---|
| K1, Cassini, SPARC, dwarfs | Cassini at the 2σ bound by calibration (action form, x* = 7.04×10¹¹); SPARC Δχ² = −0.0004; dwarfs not run |
| K2, refined by RY on 2026-10-15: a constant fixed once by one system is allowed if it predicts the others without retuning, and stays `[O]` until derived | passes on those terms: x* = 7.04×10¹¹ (action form), fixed by Cassini, did not move in the wide-binary test |
| K3, no new tension in wide binaries, Oort cloud, dwarfs | wide binaries: not excluded under C3 (strict χ² 2.25; the loose cut fails, as it does for Newton); the strict cut's power against Newton is Z = 3.0–3.5, below 4, and the pipeline's local-force velocity step is approximate for this force law. With energy-integral speeds (post-hoc), T is best in the strict cut and passes the loose one (`TIDAL_WIDE_BINARY_2026-10-15.md`). **Oort cloud: fails** (`OORT_TORQUE_2026-10-16.md`). Comets reach perihelion with 1/a ≥ 1.2–1.6×10⁻⁴ au⁻¹, which empties the observed Oort peak, and the torques reach the inner cloud as in unscreened MOND. Dwarfs not run |
| K4, c_T = c | passes for Φ_N's Hessian with S2; fails for the curvature coordinate and for S1 |
| K5, derived from an action | the quasistatic QUMOND action, yes, with its W term kept (the `639fa63` runs dropped it); the covariant action is open |

The  tidal coordinate does  what the gradient  could  not.  It separates the Sun from galaxies by two decades, and the only form that survives GW170817 and well-posedness passes Cassini without touching SPARC. The price is a third constant, x*, set by the Solar System, alongside a₀ and the choice of μ. RY accepted that price on 2026-10-15 under the refined K2: x* is fixed once by Cassini, stays `[O]` until derived, and must predict wide binaries without moving. On 2026-10-16 the two-body test did not move it. The same two checks apply to an a₀(x) on this coordinate. A redo of the Legendre–Hadamard analysis for a₀(x) (Muse, 2026-10-15) finds the same split: well-posed only in the two-field form, with x taken from Φ_N.
