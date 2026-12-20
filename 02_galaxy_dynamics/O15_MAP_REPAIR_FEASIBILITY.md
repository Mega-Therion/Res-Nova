# O15 map repair, Stage 1 — the two-gate feasibility map [D]

**Date:** 2026-12-20 · **Instrument:** `o15_map_feasibility.py` · **Output:** `O15_MAP_FEASIBILITY.json`
**Rung:** O15 re-scoped (R16): the adopted galaxy interpolation-law slot is VACANT;
the obligation is locating the postulate→law break. This stage maps which
candidate laws survive *both* ends of the acceleration range where the two
historical derived laws died.

## 1. The two kills, one map

The corpus holds two in-corpus derivation routes to a galaxy law:

| route | derivation | law | status |
|---|---|---|---|
| **A — KK fiber geodesic** (flagship May; Paper 09 identity Lean-checked `GOD_Theory.ITAction`) | `a² − a_b·a − a_b·a₀ = 0` | `μ = x/(1+x)` | SPARC winner; **Cassini-dead 2026-09-12** (residual → ã₀, Mercury 193× over) |
| **B — rapidity postulate** | `x = sinh ψ` → `μ = tanh ψ` | `μ_std = x/√(1+x²)` | Cassini-green; **SPARC-dead 2026-12-20** (R16, EFE-inclusive) |

**Gate 1 (solar screening):** residual fraction `x·(1−μ(x))` at Mercury's
acceleration `x_merc = GM☉/(r²a₀) = 3.41×10⁸`, bound `1/193.06` (the D7 §4.3
calibration: constant ã₀ residual → 1.54449″/cy vs ~0.008″/cy allowance).
**Gate 2 (SPARC shape):** algebraic per-point χ², 175 rotmod files, frozen
a₀ = 1.1607×10⁻¹⁰, Yd=0.5, Yb=0.7 — the shapes-only channel (QUMOND+nuisance
is the ruling-grade recheck on the shortlist, owed).

## 2. The (p,κ) family map: `dx/dμ = (1−μ^p)^{−κ}`

Asymptotic tail (exact): `1−μ = [p^κ(κ−1)x]^{−1/(κ−1)}`, residual
`a₀x(1−μ) = a₀[p^κ(κ−1)]^{−1/(κ−1)}·x^{(κ−2)/(κ−1)}` — screens iff κ<2;
constant residual at κ=2 (`x/(1+x)` = the (1,2) point, the kill); diverges κ>2.

| | κ=1.5 | κ=1.75 | κ=1.8 | κ=1.9 | κ=2.0 |
|---|---|---|---|---|---|
| **p=1.0** | 191060 ✓ | **188508 ✓ (margin 2.47×)** | 188723 ✗ | 189854 ✗ | 191898 ✗ |
| p=1.5 | 220825 ✓ | 210493 ✓ | 208743 ✓ | 205546 ✗ | 202740 ✗ |
| p=2.0 (=μ_std at κ1.5) | 248557 ✓ | 238621 ✓ | 236814 ✓ | 233373 ✗ | 230155 ✗ |
| p=2.5 | 268251 ✓ | 259762 ✓ | 258180 ✓ | 255128 ✗ | 252222 ✗ |

Gate-2 wants **small p and κ→~1.78**; Gate-1 cuts at κ≈1.79–1.85 (p-dependent).
The feasible wedge is nonempty: **{(p ≲ 1.5, κ ≈ 1.7–1.8)}**, optimum ≈ (1.0, 1.75) —
the family member that best balances both gates sits just inside the
screening boundary. SPARC data literally prefer the most tail-heavy law that
still screens.

## 3. Named laws through both gates

| law | Gate-2 χ² | Gate-1 residual @ x_merc | Gate-1 | verdict |
|---|---:|---:|:-:|---|
| `mu_std` = x/√(1+x²) | 248557 | ~0 (x⁻¹ tail) | ✓ | SPARC-dead |
| `x/(1+x)` [μ_dual, KK-fiber] | 191898 | =ã₀ constant | ✗ | Cassini-dead |
| `mu_exp` = 1−e^{−x} | 215620 | ~0 (e^{−x}) | ✓ | both-pass, non-winning |
| `mu_tanh`, `mu_logistic` | 273057 | ~0 | ✓ | both-pass, non-winning |
| **`mu_rar`** (ν=1/(1−e^{−√y})) | **188542** | 3.4e-7 (e^{−√x}) | ✓ | **survivor** |
| `half-rapidity` = tanh(arsinh x/2) | 364274 | =ã₀ constant | ✗ | **dead both gates** |
| `third-rapidity` = tanh(arsinh x/3) | 969764 | divergent (+0.33) | ✗ | **dead both gates** |

## 4. Findings

**F1 — The rapidity family is exhausted, not mis-scaled.** `tanh(arsinh x/k)`
for k=2,3 fails *both* gates (k=2: constant residual + worse SPARC than
μ_std; k=3: divergent residual, catastrophic χ²). The wrong-coordinate
hypothesis — postulate right, trig function wrong — is dead: **the
postulate→law break is not a rapidity rescaling; the sinh→tanh route emits
no surviving law.** [D]

**F2 — The feasible set is RAR ∪ (p≈1, κ≈1.75-wedge).** `mu_rar` and
(p=1, κ=1.75) are statistically tied on Gate-2 (Δχ²≈34, inside the
algebraic noise floor). `mu_rar` clears Gate-1 trivially (exponential tail);
(p=1,1.75) clears by only 2.47× — the wedge is thin and fragile. [D]

**F3 — The surviving laws share a signature: sharp transition + screened tail.**
Deep-MOND `x≈√y` universally; the discriminator is the transition zone
(SPARC wants sharper than μ_std's `x/√(1+x²)`) times the high-x approach to 1
faster than 1/x (Cassini). [D]

**F4 — Neither survivor has an in-corpus derivation.** The KK-fiber route's
output (x/(1+x)) is the Cassini-dead branch; the rapidity route's output is
the SPARC-dead branch. The map emits two contradictory laws, each killed at
the end where the other lives. **The map-break location is the branch point
between the two derivation chains** — and the repair target is a derivation
that emits the RAR/(1,1.75) signature directly. [D]

**F5 — Structural hint for the derivation hunt (lead, not finding):** the
survivor `ν(y) = 1/(1−e^{−√y})` is a geometric-series / partition-function
form in `e^{−√y}` — the same shape class as a Boltzmann-weighted channel
sum, and the same pole-structure family as the corpus's `T(r) = 1+2/χ`
chirallic correction. If the postulate map produces an ensemble sum over
√y-scaled modes rather than a single geodesic factor, RAR-type falls out.
Unverified. [O]

## 5. Next obligations (register under O15)

1. **QUMOND+nuisance recheck of the wedge:** `mu_rar`, (1,1.75), and the
   wedge boundary (1.5,~1.8) through the ruling-grade 2D QUMOND EFE channel —
   the algebraic map says survivor; only the full solver confirms it.
2. **The derivation hunt:** find which postulate route (KK-fiber completion,
   channel-sum/statistical re-derivation, or the H_RY constitutive route)
   emits the RAR/(1,1.75) signature. The wrong-coordinate family is closed.
3. **Nonspherical/quadrupole EFE** still untested (standing open #3).

## Nonclaims

- Gate 2 here is the algebraic shapes-only χ² (frozen a₀, fixed ML, errV-only);
  χ²_red ~57–80 means relative ordering is signal, absolute values are not.
  The R16 verdict used the QUMOND+nuisance channel; this map informs the
  shortlist, it does not re-rule.
- Gate 1 is the D7 §4.3 pointwise-residual calibration at Mercury, not a
  full ephemeris refit; margins >1 are necessary, not sufficient.
- The wedge's 2.47× margin for (1,1.75) is thin; the EFE-refit could shift it.
- F5 is a structural analogy, not a derivation.
