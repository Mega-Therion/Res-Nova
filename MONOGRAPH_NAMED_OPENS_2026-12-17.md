# Monograph Named Opens — consolidated open-problems ledger
**Date:** 2026-12-17 · **Status of record:** post-Phases-A–D + H-09/BLK-3385 closeout · **Scope:** every open item the monograph carries, stated precisely enough to close or kill. Tier tags per `RULINGS.md`.

A "named open" is closed-loop epistemics: the problem is stated, the evidence state is recorded, the closure condition is written, and nothing conjectural is presented as proven. This document is the monograph's completeness boundary — nothing outside this list is an undocumented gap.

---

## O1 — Derive R′-1/R′-2 from substrate dynamics  `[named open — proven blocked at current assumptions]`
- **Statement:** derive the adopted identification postulates R′-1 `p/(1−p) = ‖∇Φ‖/a₀` (weak-field odds map) and R′-2 `μ = p/√(p²+(1−p)²)` (normalized response) from first-principles substrate dynamics.
- **Evidence state:** Muse/Safa joint closure (BLK-3385/3386): **derivation from current assumptions is impossible** — explicit non-identifiability counterexamples (μ_n family, tanh, 1−e^{−x} all reproduce the observational sector). This is *not* a universal no-go; it is a proof that more substrate structure is required before the postulates can be derived rather than adopted.
- **Machine-checked status:** `SubstrateMuStdIdentification.lean` — conditional theorems, sorry-free, axioms `[propext, Classical.choice, Quot.sound]`; conditional status recorded in-theorem (`non_derivation_contract`). Gated at 382 modules.
- **Closes when:** a substrate dynamical principle is stated that excludes the counterexample family, and R′-1/R′-2 follow from it.

## O2 — a₀ from first principles  `[named open]`
- **Statement:** derive the acceleration scale `a₀` from Res Nova structure rather than importing it as an empirical input.
- **Evidence state:** live fitted value `a₀ = 1.1607×10⁻¹⁰ m/s²` [D empirical]; SPARC bootstrap ceiling 1.295×10⁻¹⁰; Manus's `a₀ = 1.116×10⁻¹⁰` axiom superseded/struck. `ξ = a₀/(cH₀) = 0.177` is a measured ratio, not a derived coupling.
- **Protocol locked:** `exploration/a0_z_protocol_amendment_v2.md` — H0/H1/H2 separated, exact AQUAL inversion `x(y) = √((y²+y√(y²+4))/2)`, preregistered discrimination target σ_η < 1/3 (≥3σ between η=0 and η=1); fails closed to inconclusive.
- **Inversion now machine-checked [P]:** `AqualExactInversion.lean` — `inversion_solves` (the stated x(y) satisfies x·μ_std(x)=y), `inversion_unique` (no other non-negative x does), `xOfY_left_inverse`; axioms std-3.
- **Closes when:** a₀ is computed from the common action's parameters and matches the measured band, or the measured band falsifies the computation.

## O3 — AeST general embedding  `[named open]`
- **Statement:** show the adopted postulates/μ_std identification embed in the *general* AeST action (`ℱ(𝒴,𝒬)` free function of two scalars), not only in the dust+Λ/weak-field slice where the correspondence is already proven.
- **Evidence state:** `COMMON_ACTION_SPEC_2026-12-17.md` §2–§4 — the weak-field slice reproduces RAR/AQUAL in the λ_s→0 limit; the general-ℱ sector and the full `K_B` sector are parametrized but the embedding of the odds/response identification is not proven outside the slice.
- **Closes when:** the identification is derived (or falsified) for general ℱ.

## O4 — Egg Φ selection within the matter sector  `[named open — identification narrowed]`
- **Statement:** determine whether Res Nova structure selects the SM Higgs doublet (rather than a stipulated new matter scalar) as the Egg's Φ.
- **Evidence state:** identification *answered in the negative for gravity* — AeST's φ is shift-symmetric and cannot carry a Mexican-hat potential (breaks shift symmetry, destroys the dust+Λ slice). Φ therefore lives in `S_m`; SM-input check reproduces v=246 GeV, T_c≈160 GeV (consistency, not prediction). Egg survives as conditional template, grade ~45%.
- **Potential math now machine-checked [P]:** `EggMexicanHat.lean` — `mexican_hat_vacuum` (min −m²/4λ iff φ²=m/2λ), `restored_phase` (cT²≥m ⟹ unique global min φ=0), `broken_phase_min` (v(T)²=(m−cT²)/2λ, depth −(m−cT²)²/4λ), `critical_temperature` (T_c=√(m/c)), `vacuum_continuous_at_tc` (v(T_c)²=0, continuous transition); axioms std-3.
- **Closes when:** a structural argument selects Higgs vs. new scalar, or the conditional-Higgs reading produces a distinguishing prediction (see O5).

## O5 — Egg falsification edge  `[named open]`
- **Statement:** one numerical prediction the Egg makes that a plain Mexican hat (SM finite-T potential alone) does not.
- **Evidence state:** none filed. Without O5, the Egg remains a *relabeling* of the SM electroweak sector — structurally consistent, evidentially inert.
- **Closes when:** a preregistered, Egg-specific number exists and survives comparison.

## O6 — λ > 0 stabilization from structure  `[named open]`
- **Statement:** derive the portal λ>0 that stabilizes the Egg's cyclic lower half from lattice/action structure rather than stipulating the singlet portal `κ|Φ|²|S|² + λ_S|S|⁴` [C].
- **Evidence state:** SM λ_eff runs negative ~10¹⁰ GeV (metastability) — the cyclic half is currently dead under SM inputs. Portal fix exists as textbook mechanics; stipulation only.
- **Closes when:** λ>0 follows from structure, or the cyclic claim is formally retired.

## O7 — E8 branching → fermion spectrum  `[named open — W2/W9]`
- **Statement:** derive the three-generation fermion spectrum from the E8 branching structure, not just the weight-level decomposition.
- **Evidence state:** E8*.lean rungs prove the 248 decomposition and a 3-family selector at weight level [P math]; the mass/hypercharge spectrum is NOT derived. Claim index row stands.
- **Closes when:** a spectrum-deriving map exists and is machine-checked, or the claim is re-scoped to weight-level only in the monograph.

## O8 — Euclid DR1 forecast lock  `[named open — blocked on external corpus]`
- **Statement:** freeze an in-repo, timestamped Euclid DR1 forecast (the 12.34% dipole).
- **Evidence state:** `predictions/LOCKED_PREDICTIONS.json` self-reports NOT_LOCKED/NOT_STAMPED — the forecast lives in another corpus (Zenodo DOI 10.5281/zenodo.24109539); `ots` not installed, so no Bitcoin timestamp exists in-repo. Recorded as-is; nothing invented. Mid-2027 appointment stands.
- **Closes when:** the forecast file is committed in-repo (with hash) and independently timestamped, or the prediction is withdrawn before DR1.

## O9 — Bullet Cluster / lensing falsifier  `[named open — live falsifier]`
- **Statement:** the colliding-cluster lensing/mass offset under the shear-selective operator.
- **Evidence state:** claim index — `[D] fails toy as written; open`. The phantom-dust falsifier is the standing honest gap; it is a *live threat*, not a formality.
- **Closes when:** the offset is reproduced or the affected sector is falsified and scoped.

## O10 — Conjectural extensions held out of scope  `[named open — scope decision, ratified]`
- Per BLK-3376: Number 274 / α-fineness resemblance `[O]` (numerology, not a physical result); MAI and Golden Thread excluded from the monograph; Harmonic Egg conditional per O4–O6. These are deliberately parked, not forgotten — re-entry requires the stated trigger for each.

---

## Ledger status
| # | Item | State |
|---|---|---|
| O1 | R′ derivation | named open (impossibility receipt filed) |
| O2 | a₀ first principles | named open (protocol locked, data stage ahead) |
| O3 | AeST general embedding | named open |
| O4 | Egg Φ selection | named open (narrowed: not AeST; Higgs vs new scalar) |
| O5 | Egg distinguishing prediction | named open (nothing filed) |
| O6 | λ>0 stabilization | named open |
| O7 | E8 → spectrum | named open (weight-level proven only) |
| O8 | Euclid lock | named open (external corpus) |
| O9 | Bullet Cluster | named open (live falsifier) |
| O10 | Parked extensions | named open by ratified scope |

**Rule:** every item above carries its own closure condition. The monograph is complete *as a research framework* when this ledger exists and is cited — per the joint title ceiling, "unresolved conjectural extensions" is a category the document owns, not hides.
