# O11–O15 Bridge Note — concave dressing meets the Gate 3 corridor
**Date:** 2026-12-28 · **Status:** working note · **Tags:** [P] where a named Lean theorem carries it; [D] corridor arithmetic; [O] action-level identification; [A] empirical inputs.

This note records what the 2026-12-26/28 corridor receipts and the DressedKernel
sign-obstruction theorems jointly constrain about any future covariant
environmental-screening completion — the re-scoped O15/O11 question after R16
left the adopted-law slot VACANT. It does not fill that slot. Nothing here is a
new law; it is the boundary map the next derivation must clear.

---

## 1. What the corridor fixes (D, machine-checked Python)

Canonical-`a_0` companion receipt
(`gate3_gravity_corridor_2026-12-26/verify_gate3_gravity_canon_a0.py`, 108/108
PASS, `a_0 = 1.1607×10⁻¹⁰ m s⁻²` [E]):

- **BTFR boundary:** every tested family shares unit asymptotic
  `v_f⁴ = G M a_0`; no selection power.
- **Saturn corridor:** `x_Sat = 561380.3525157076`. The `1/x` (`n=1`) tail fails
  the `10⁻⁸` ephemeris corridor by `178.132×`; the `1/x²` (`n=2`) tail passes
  monopole arithmetic by `6.303×10³`. Corridor arithmetic only — no full PPN,
  lensing, or ephemeris refit.
- **GW170817:** the disformal window is exact,
  `−2.000000000000003×10⁻¹⁵ < u_dis < 1.999999999999997×10⁻¹⁵`. Luminality must
  be structural (cancellation or screening); Planck suppression alone fails by
  ~500× on a controlled `q=10⁻¹²` counterexample.
- **Cluster contrast:** screening must supply
  `S(1 Mpc)/S(10 kpc) ≥ 96` and `S(1 Mpc)/S(Saturn) ≥ 9.6×10⁷`. One positive
  monotonic Yukawa `Y(q) = (1+q)e^{−q}` cannot reach this contrast.

## 2. What the dressing sector fixes (P, Lean 4)

`05_lean_formalization/DressedKernelExt.lean` (PRs #570, #573, plus the
2026-12-28 extension on this branch):

- `dressing_target = 4·A_req = 0.990391859014056`, required per-site
  susceptibility amplitude closure (Gate-1/A6).
- **Sign-obstruction No-Go:** `bi_factor_overshoots_target` and
  `mu_std_dressing_overshoots_target` — the Born-Infeld factor
  `1/√(1+ε²)` and the constitutive `mu_std` dressing both *overshoot* the
  target because their quartic coefficient is negative (`c4 = −3/8`, `−1/4`).
- **Generalized:** `any_convex_over_quadratic_overshoots` and
  `nonpositive_quartic_correction_overshoots` — every dressing of the form
  `1 − ε²/2 − c₄ε⁴` with `c4 ≤ 0` overshoots `dressing_target`. Convex
  suppressions as a class are closed.
- **Rational concave realization:** `rational_concave_dressing_closure` —
  `D(ε) = 1 − ε²/(2(1−αε²))` hits `dressing_target` exactly at
  `α_req ∈ (0.89, 0.90)` (arithmetically `0.898805…`). A concave `c4 > 0` is
  not merely allowed — it is the *required* sign.

## 3. The bridge (O — what the two constraints jointly demand)

Reading both walls together, any covariant completion must produce a screening
mechanism that is:

1. **Concave in the weak gradient** (the A6 side): the dressing of the scalar
   gradient sector must carry `c4 > 0`. Born-Infeld-type and
   `mu_std`-type convex suppressions are machine-checked dead ends for this
   slot.
2. **Non-monotonic in environment** (the corridor side): the cluster/Saturn
   contrast `≥96` cannot come from one monotonic Yukawa — the screen must
   switch its suppression with environmental depth (the corridor's phrasing:
   "a covariant environmental screening realization," not a bare exponent).
3. **Structurally luminal:** `u_dis` inside `±2×10⁻¹⁵` everywhere relevant —
   disformal `B = 0` identically, or a cancellation/screen with no free
   tuning.
4. **Posture:** R16 leaves the adopted-law slot VACANT. The capacity-relaxation
   kernel `K_j = e^{−√y}(1 − e^{−λj})` (O15 receipts,
   `O15_RELAXATION_QUMOND.json`) is the empirical leader — an
   *ignition-attenuation* (capacity switching on in the deep interior) is
   precisely the kind of non-monotonic environmental response items 1–2 demand.

## 4. What is still open (O)

- Whether a single covariant object — one `ℱ(𝒴,𝒬)` or dressed kernel —
  realizes both the concave `c4 > 0` dressing and the ignition-attenuation
  environment response without a second independent function. The corridor
  bounds this as *necessary* arithmetic; the action-level bridge is the work.
- Physical identification of `α` (R14: the algebraic closure `[P]` does not
  derive `α` from the action `[O]`).
- Nonspherical/quadrupole EFE beyond the scalar-suppression leading term.

## 5. Rejection modes already ruled out (X)

- Convex dressing class for the A6 slot (`c4 ≤ 0`): Born-Infeld, `mu_std`,
  cosine, `exp(−ε²/2)` — all overshoot. `[P]`.
- Single monotonic Yukawa for cluster contrast. `[D]`.
- KK-geodesic `q_eff` route to the interpolation (velocity² ≠ acceleration,
  `QeffDimension.lean`). `[P]`, closed 2026-07-16.
- `tanh(arsinh x / k)` rapidity family (`k = 2, 3` fail both gates).
  `[D]`, `O15_MAP_REPAIR_FEASIBILITY.md`.

**Bottom line:** the two constraints rhyme. The dressing sector wants a
response that *activates* rather than *suppresses* as depth increases (concave,
`c4 > 0`); the corridor wants environmental contrast a monotonic screen cannot
give. The O15 capacity-relaxation kernel is the only in-corpus functional form
with that ignition-attenuation shape — making "derive the dressed concave
kernel from the action" the sharpest formulation of the re-scoped O15/O11 wall.
