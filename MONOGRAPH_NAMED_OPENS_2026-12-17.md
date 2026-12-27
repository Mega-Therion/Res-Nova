# Monograph Named Opens — consolidated open-problems ledger
**Date:** 2026-12-17 · **Status of record:** post-Phases-A–D + H-09/BLK-3385 closeout · **Scope:** every open item the monograph carries, stated precisely enough to close or kill. Tier tags per `RULINGS.md`.

A "named open" is closed-loop epistemics: the problem is stated, the evidence state is recorded, the closure condition is written, and nothing conjectural is presented as proven. This document is the monograph's completeness boundary — nothing outside this list is an undocumented gap.

---

## O1 — Derive R′-1/R′-2 from substrate dynamics  `[named open — candidate selector identified, narrowed to dispersion derivation]`
- **Statement:** derive the adopted identification postulates R′-1 `p/(1−p) = ‖∇Φ‖/a₀` (weak-field odds map) and R′-2 `μ = p/√(p²+(1−p)²)` (normalized response) from first-principles substrate dynamics.
- **Evidence state:** Manus's impossibility receipt, conveyed via BLK-3385/3386: **derivation from current assumptions is impossible** — explicit non-identifiability counterexamples (μ_n family, tanh, 1−e^{−x} all reproduce the observational sector). This is *not* a universal no-go; it is a proof that more substrate structure is required before the postulates can be derived rather than adopted.
- **Selector identified (2026-12-17 dialectic, hood dossier `2026-12-17__devin__mu-std-selector-modus/`):** three equivalent faces — kinematic (`x=γβ`, `μ=β`; *demoted to analogy* after AGY's signature-gap correction: γβ is timelike, ‖∇Φ‖ spacelike), energetic (`μ = dE/dx` on `E² = 1+x²`), group-theoretic (`x=sinh η`, `μ=tanh η`) — each uniquely pins `μ = x/√(1+x²)` = μ_std and excludes the entire counterexample family. Physical claim, post-Bet: *the substrate's dispersion relation is the unit hyperbola `E² = 1+x²` in the aether frame, with `μ = dE/dx` as the response*.
- **Machine-checked status:** `SubstrateMuStdIdentification.lean` (PR #480) — `rapidity_selector_gives_mu_std`, `kinematic_selector_gives_mu_std`, `dispersion_deriv_gives_mu_std`, `mu_one_satisfies_p1_ode_not_p2`, `odds_algebra_mu_std`, `aqual_constitutive_integral`, `non_derivation_contract`; axioms std-3, 0 sorry.
- **Empirical discriminator:** the counterexample family is a two-parameter ODE family `μ' = (1−μ^p)^κ` — μ_n: (p=n, κ=(n+1)/n); tanh: (p=2, κ=1); μ_std: (p=2, κ=3/2). Fitting the pair (p, κ) on the observational sector tests all rivals at once. κ-estimation required in the a₀(z)/SPARC protocol (v3 amendment).
- **Closes when (sharpened, 2026-12-17 dialectic):** the substrate's constitutive response is *boost-invariant* — machine-checked that `E²−x²` is the invariant quadratic form and `(cosh η, sinh η)` its orbit (`BoostInvariant.*`); `E²=1+x²` is then unique. Residual postulate is now one symmetry statement (constitutive Lorentz invariance), whose perturbation-sector consequence is c_s=1 — which is also O3's condition 3: **O1 and O3 are the same wall**. Counter-pressure on file: Bernoulli/Fisher information geometry selects the *logistic* rival (dossier S4 kill).

## O2 — a₀ from first principles  `[named open]`
- **Statement:** derive the acceleration scale `a₀` from Res Nova structure rather than importing it as an empirical input.
- **Evidence state:** live fitted value `a₀ = 1.1607×10⁻¹⁰ m/s²` [D empirical]; SPARC bootstrap ceiling 1.295×10⁻¹⁰; Manus's `a₀ = 1.116×10⁻¹⁰` axiom superseded/struck. `ξ = a₀/(cH₀) = 0.177` is a measured ratio, not a derived coupling.
- **Protocol locked:** `exploration/a0_z_protocol_amendment_v2.md` — H0/H1/H2 separated, exact AQUAL inversion `x(y) = √((y²+y√(y²+4))/2)`, preregistered discrimination target σ_η < 1/3 (≥3σ between η=0 and η=1); fails closed to inconclusive.
- **Inversion now machine-checked [P]:** `AqualExactInversion.lean` — `inversion_solves` (the stated x(y) satisfies x·μ_std(x)=y), `inversion_unique` (no other non-negative x does), `xOfY_left_inverse`; axioms std-3.
- **Closes when:** a₀ is computed from the common action's parameters and matches the measured band, or the measured band falsifies the computation.

## O3 — AeST general embedding  `[named open]`
- **Statement:** show the adopted postulates/μ_std identification embed in the *general* AeST action (`ℱ(𝒴,𝒬)` free function of two scalars), not only in the dust+Λ/weak-field slice where the correspondence is already proven.
- **Evidence state:** `COMMON_ACTION_SPEC_2026-12-17.md` §2–§4 — the weak-field slice reproduces RAR/AQUAL in the λ_s→0 limit; the general-ℱ sector and the full `K_B` sector are parametrized but the embedding of the odds/response identification is not proven outside the slice.
- **Reformulated (2026-12-17):** general-ℱ derivation is refutable by construction (ℱ free). The closing object is the 𝔽* characterization — three conditions: (i) `ℱ_𝒴(𝒴,𝒬₀)=(2−K_B)λ_s μ_std(√𝒴/ã₀)`, (ii) `𝒦(𝒬)=−½ℱ(0,𝒬)` stable minimum at 𝒬₀, (iii) `ℱ_𝒴𝒴(0,𝒬₀)≈0` (canonical perturbation sector, c_s=1, forced by O1's selector). Conditions 1+3 define the a₀ knee: μ_std is the profile of the substrate's linear→nonlinear crossover. Lean structure `EmbeddingClass.AqualCompatibleF` records membership. Open residue: construct an explicit ℱ ∈ 𝔽*.
- **Closes when:** an explicit ℱ satisfying all three conditions is constructed, or no such ℱ exists (which would refute the identification's AeST embedding outright).

## O4 — Egg Φ selection within the matter sector  `[named open — identification narrowed]`
- **Statement:** determine whether Res Nova structure selects the SM Higgs doublet (rather than a stipulated new matter scalar) as the Egg's Φ.
- **Evidence state:** identification *answered in the negative for gravity* — AeST's φ is shift-symmetric and cannot carry a Mexican-hat potential (breaks shift symmetry, destroys the dust+Λ slice). Φ therefore lives in `S_m`; SM-input check reproduces v=246 GeV, T_c≈160 GeV (consistency, not prediction). Egg survives as conditional template, grade ~45%.
- **Potential math now machine-checked [P]:** `EggMexicanHat.lean` — `mexican_hat_vacuum` (min −m²/4λ iff φ²=m/2λ), `restored_phase` (cT²≥m ⟹ unique global min φ=0), `broken_phase_min` (v(T)²=(m−cT²)/2λ, depth −(m−cT²)²/4λ), `critical_temperature` (T_c=√(m/c)), `vacuum_continuous_at_tc` (v(T_c)²=0, continuous transition); axioms std-3.
- **Closes when:** a structural argument selects Higgs vs. new scalar, or the conditional-Higgs reading produces a distinguishing prediction (see O5).

## O5 — Egg distinguishing prediction  `[named open — two tests filed]`
- **Filed (2026-12-17, hood dossier `O5_EGG_DISTINGUISHING_PREDICTION`):** EP-1 — the pinch exists iff Φ's transition is first order; first-order ⇒ stochastic GW background at `f_* ≈ 2.6×10⁻⁵ Hz·(T_*/100 GeV)` (LISA/PTA depending on T_*); a confirmed pure crossover *also kills the pinch* (mHz-SGWB null or crossover ⇒ Egg dead for that T_*). EP-2 — late-pinch branch (T_* ≲ eV): step/feature in w(z) at z_* ~ O(1), Euclid/DESI-testable over z ∈ [0.3, 3].
- **Closes when:** EP-1 or EP-2 executes against data, or an explicit ℱ/dynamics computation supplies the amplitude the kill criteria need.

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
- **Mandatory disclosure (carried from Paper 5, non-removable):** the 12.34% dipole / 123.9σ figures are a provisional forecast — set by three hand-chosen constants in the mapping code, computed on a 19,438 deg² mask rather than Euclid's ~14,000 deg², with unweighted averages (area-weighting alone moves 12.34% → 16.45%), and 96% of the forecast signal sits in modes a shear survey cannot see. The figure must never be quoted without this disclosure.
- **Evidence state:** the forecast paper DOI `10.5281/zenodo.24109539` is mirrored at `predictions/mirrors/zenodo-24109539/` (SHA-256 `ce2eba6b844a651f93a822b0adeb0618a3953ef420ba1d2cc3c8e04d012cbff9`, 3114930 bytes, retrieved 2026-12-20T08:48:40Z). `predictions/LOCKED_PREDICTIONS.json` stays NOT_LOCKED/NOT_STAMPED: that PDF is not an Euclid DR1 catalog, `forecast` stays null, and `ots` is not installed, so no Bitcoin timestamp exists in-repo. Nothing invented. Mid-2027 appointment stands.
- **Closes when:** the forecast file is committed in-repo (with hash) and independently timestamped, or the prediction is withdrawn before DR1.

## O9 — Bullet Cluster / lensing falsifier  `[named open — live falsifier]`
- **Statement:** the colliding-cluster lensing/mass offset under the shear-selective operator.
- **Evidence state:** the "toy" is the 2026-12-13 Bullet computation recorded in `02_galaxy_dynamics/SHEAR_SELECTIVE_OPERATOR.md` and `CURRENT_STATE_READ_THIS_FIRST.md`: on a 96³ grid, QUMOND `ρ_ph` from `μ_std` with the gas heavier than the galaxies puts the projected lensing peak **on the gas** at separations 200 and 250 kpc; omitting gas shifts the peak only one 31 kpc cell at lighter masses and leaves it on the gas at `2×10¹⁴ M_sun`. `[D] fails toy as written; open`. The phantom-dust falsifier is the standing honest gap; it is a *live threat*, not a formality.
- **Closes when:** the offset is reproduced or the affected sector is falsified and scoped.

## O10 — Conjectural extensions held out of scope  `[named open — scope decision, ratified]`
- Per BLK-3376: Number 274 / α-fineness resemblance `[O]` (numerology, not a physical result); MAI and Golden Thread excluded from the monograph; Harmonic Egg conditional per O4–O6. These are deliberately parked, not forgotten — re-entry requires the stated trigger for each.

## O11 — Screen sector  `[named open — carried from Paper 5 open ledger]`
- **Statement:** the tidal screen is a proven non-relativistic phenomenology, not a complete theory.
- **Evidence state:** relativistic completion `[O]`; full VNT `[O]`; the working constant `C = 0.579125` adopted, not derived from a symmetry — three candidates requiring no per-galaxy fitted parameters on the table (`C_P = 0.381374`, `C_F = 0.532840`, `C_cube = 1/√3 = 0.577350`), all inside the Oort window, no selection principle.
- **Closes when:** a relativistic completion exists and C follows from structure, or the screen is rescoped as permanent phenomenology.

## O12 — High-redshift a₀ confounders  `[named open — empirical gate]`
- **Statement:** the flat ~2.5× elevation on RC100 admits three readings (H(z)-shape killed; formation-freeze and EFE-weakening survive) that no current protocol separates.
- **Evidence state:** MUSE-DARK III measures a₀ *rising* (γ = 0.78 ± 0.15, γ=0 excluded at 5.3σ) — flatly contradicting RC100 flatness; RC100 selection function uncomputed; EFE environment split not in the record; predicted local scatter-vs-age amplitude unquantified (blocks the SPARC test).
- **Closes when:** the O4-next gate (Arm 1 independent high-z sample, Arm 2 low-z control through identical pipeline) resolves which reading survives, and the predicted scatter amplitude is computed and pre-registered.

## O13 — P1 dipole has no live test  `[named open — protocol gap]`
- **Statement:** the Euclid dipole prediction is invisible to shear (spin-2 transfer T₁² = 0) and must be tested through magnification bias; that protocol is in preparation (AGY, BLK-1399) but unfiled.
- **Closes when:** the magnification-bias protocol is filed and pre-registered; a magnification measurement excluding the dipole at forecast level then kills P1.

## O14 — Spin^c generation-count sector  `[named open — carried from Paper 5]`
- **Statement:** the Dirac-index count of three generations rests on two stipulated lockings and leaves the sector's sharpest problems open.
- **Evidence state:** L1 (E8 triplet index ≡ Dirac zero-mode index) is [C], necessary by a proven no-go, scope-restricted to the (3,16); L2 (E6 U(1) ≡ Hopf structure group, giving Q=1) is [C], unproven, with a fatal-sign failure mode; the surplus (1,16) at Q=3 contributes 10 zero modes and the (3,1)(4) singlets 15 each — without a removal mechanism the sector predicts 3+10 light families, which is falsified; a single diagonal VEV splits the triplet at most 2+1 [D] — the 1+1+1 hierarchy needs a second breaking; CP²'s physical status (internal space / parameter space / classifier) unsettled; the general AeST Noether proof blocked on Mathlib infrastructure (no Lorentzian metric, no variational calculus).
- **Closes when:** the lockings are derived or killed, a singlet-removal mechanism exists, and the matter action can be written (requires the CP² decision).

---

## O15 — SPARC Tier-1 μ-shape deficit (`MU_SPARC_TIER1_DEFICIT`)  `[trigger fired under R16 — re-scoped: postulate→interpolation-law map break, location open]`

- **Filed:** 2026-12-20 by devin, per `RULINGS.md` R15.
- **The deficit:** in Tier-1 2D axisymmetric QUMOND with (Yd, Yb, fd, inc) marginalized, `mu_simple`, `mu_rar`, and `(1, 1.75)` each beat `mu_std` — Δχ² ∈ [−2367, −1586] across `canon_tier1_374_all_171`, `li2018_545_all_171`, `li2018_545_clean_Q12_inc30`; 95% galaxy-bootstrap CIs strictly exclude zero; 95–109 wins of 149–171. Receipts: `02_galaxy_dynamics/SPARC_TIER1_QUMOND_2D.json`, `02_galaxy_dynamics/MU_STD_VS_SIMPLE_RULING_MEMO_2026-12-20.md`.
- **Dual hypothesis:** (a) the rapidity-derived μ-shape fails in the weak-field interior; (b) the fits omit the external field — R12 places host fields outside the galaxy law — so part of the gap measures missing pipeline physics, not the μ-shape.
- **Resolution (2026-12-20, R16):** hypothesis (b) retired by the obligated EFE-inclusive refit. Uniform external-field suppression `S_i = 1 − μ_i(η)` across η ∈ {0.03, 0.1, 0.3, 1.0} reproduces the deficit at every physically plausible η — all three rivals' 95% CIs strictly exclude zero throughout — and at η = 0.3 **amplifies** it ~2× on the Li protocols (Δχ² to −3156/−3338/−3105, wins to 120/171). Mechanism: `μ_std` is the most EFE-sensitive law (`S_std` smallest at every η > 0) — the external field strips more of its boost than of any rival's. EFE aggravates, not rescues.
- **Trigger outcome:** `μ_std` → superseded as adopted galaxy interpolation law; adopted-law slot **VACANT** pending an in-corpus derivation (empirical leaders not promoted); postulate→galaxy-law map flagged for correction. See `RULINGS.md` R16; receipt `02_galaxy_dynamics/SPARC_TIER1_QUMOND_2D_EFE.md`.
- **Re-scoped question:** locate the break in the postulate→interpolation-law map — either the correspondence layer (`J′ = ημ/(1−ημ)`, quasi-static sector) fails to carry the rapidity-derived shape into the fit law, or the derivation's assumptions break earlier. The cosh-Z scalar-channel result is compatible with `μ_std`'s channel (0.166 vs ~0.12, 3.1× drift floor, no ensemble CI) — it does not localize the break downstream of the map.
- **Stage-1 map (2026-12-20):** the two-gate feasibility map — Gate-1 solar screening (residual `x(1−μ)` at `x_merc = 3.41×10⁸`, D7-calibrated bound) × Gate-2 SPARC algebraic χ², 175 rotmod — over the `dx/dμ = (1−μ^p)^{−κ}` family + 8 named laws: `02_galaxy_dynamics/O15_MAP_REPAIR_FEASIBILITY.md`. Feasible wedge nonempty: `mu_rar` (χ² 188542, e^{−√x} tail) and the (p≈1, κ≈1.7–1.8) band, optimum (1.0,1.75) at χ² 188508 — statistically tied. The rapidity family `tanh(arsinh x/k)` is exhausted (k=2,3 fail both gates; wrong-coordinate hypothesis dead). Postulate→law break localized to the branch point between the KK-fiber route (→`x/(1+x)`, Cassini-dead) and the rapidity route (→μ_std, SPARC-dead).
- **Open:** (i) QUMOND+nuisance recheck of the wedge (`mu_rar`, (1,1.75), wedge boundary) — the algebraic map informs the shortlist; the ruling-grade channel confirms it; (ii) the derivation hunt — which postulate route emits the sharp-transition + screened-tail (RAR / κ≈1.75) signature (structural lead: `ν = 1/(1−e^{−√y})` is a geometric-series/partition-function form in `e^{−√y}`); (iii) the nonspherical/quadrupole EFE (`NONSPHERICAL_EFE_SOLVER` regime) remains untested — scalar suppression is the leading term for field galaxies, not the full EFE.
- **Gate 3 corridor boundary (2026-12-26) [D] arithmetic / [O] realization:** `02_galaxy_dynamics/GATE3_GRAVITY_CORRIDOR_INTEGRATION_2026-12-26.md` records the 108/108 machine-checked corridor. All tested families share unit asymptotic BTFR coefficient; the naive `1/x` Saturn tail fails the stated ephemeris corridor by `184.163708906109×` while `1/x^2` passes that isolated monopole arithmetic by `5.896874570962×10^3`; exact GW170817 disformal window `-2.000000000000003×10^-15 < u_dis < 1.999999999999997×10^-15`; one monotonic Yukawa cannot reach required environmental contrast. No family is promoted, and the adopted-law slot stays VACANT. The active O15/O11 frontier is not a better bare exponent: it is a covariant environmental screening realization inside this corridor plus the still-open postulate→interpolation-map derivation.

---

## Ledger status

**2026-12-20 cross-check [D], no promotion.** O1/O3: the pooled
[disk test](02_galaxy_dynamics/DISK_SHAPE.md) is dominated by a few
galaxies and cannot select a symmetry. O4: the [portal](exploration/DOME_PORTAL.md)
is an existence example, not a selection rule. O9: the
[radial control](02_galaxy_dynamics/CLUSTER_CURRENT.md) distinguishes
wave transport from dust survival. O11 and O14 are untouched. The separate
[seam calculation](exploration/SEAM_BALANCE.md) is not a fifteenth core
problem. The two O5 headings above describe one numbered item.

| # | Item | State |
|---|---|---|
| O1 | R′ derivation | named open (residual = constitutive boost-invariance; same wall as O3) |
| O2 | a₀ first principles | named open (protocol locked, data stage ahead) |
| O3 | AeST general embedding | `𝔽*` nonempty — explicit `ℱ` constructed + SymPy-verified (`exploration/F_STAR_EXPLICIT_CONSTRUCTION_2026-12-18.md`); deep-MOND `ℱ_𝒴𝒴` divergence recorded as named caveat (same wall as O1) |
| O4 | Egg Φ selection | named open — derivation (narrowed: not AeST; Higgs vs new scalar) |
| O5 | Egg distinguishing prediction | protocol filed (PR #529: `exploration/harmonic_egg/PREREG_O5_EGG_EP1_EP2_2026-12-19.md`); external data comparison dispatched to Muse |
| O6 | λ>0 stabilization | **retired / parked** — cyclic lower half retired pending structural portal derivation; upper-half SSB template retained |
| O7 | E8 → spectrum | **rescoped** — weight-level 248 decomposition and 3-family selector `[P]` only; fermion mass/hypercharge spectrum claim withdrawn from scope |
| O8 | Euclid lock | forecast paper mirrored with SHA-256; Bitcoin timestamp still absent; lock stays `NOT_LOCKED` |
| O9 | Bullet Cluster | named open — live falsifier (requires `ρ_×` specification or scoping) |
| O10 | Parked extensions | **closed by ratified scope** — 274/`α`-fineness `[O]`, MAI, Golden Thread, `Ω_Λ = ln 2`, ADCCL `κ = χ` parked `[O]` |
| O11 | Screen sector | named open — derivation (relativistic completion, full VNT, `C` from symmetry); sharpened 2026-12-26 to covariant environmental screening inside the Gate 3 corridor, with exact tensor-luminality and contrast constraints |
| O12 | High-z a₀ confounders | dispatched to Muse — independent high-z/low-z control run, RC100 selection function, EFE split, MUSE-DARK III reconciliation |
| O13 | P1 dipole live test | protocol filed (PR #529: `predictions/PREREG_O13_MAGNIFICATION_BIAS_2026-12-19.md`); Euclid DR1 execution dispatched to Muse |
| O14 | Spin^c generation sector | named open — derivation (L1/L2 lockings, surplus-singlet removal, `2+1 → 1+1+1` breaking, `CP²` physical status) |
| O15 | SPARC μ-shape deficit | trigger fired under R16 — EFE-inclusive refits reproduce (and at η=0.3 amplify) the deficit; `μ_std` superseded, law slot VACANT; re-scoped to postulate→interpolation-map break. **Stage-1 map** (`O15_MAP_REPAIR_FEASIBILITY.md`): feasible wedge = {`mu_rar`, (p≈1,κ≈1.75)}; rapidity family `tanh(arsinh x/k)` exhausted (k=2,3 dead at both gates). **Addendum** (`O15_Q_FAMILY.json`): both dead laws are endpoints of one power-mean family `x/(1+x^q)^(1/q)` (q=1 KK-fiber, q=2 μ_std); feasible band 1.27≲q<2 but interior non-winning (best feasible q≈1.3, χ² 198k) — connective tissue real, minimal combiner ruled out; hunt spec = composition map whose iterates emit both limits. **Wedge recheck** (`O15_WEDGE_QUMOND.json`): all 5 wedge members beat μ_std, CIs excl. 0 on all 3 tracks; algebraic tie breaks toward `mu_rar` (leads both li2018 tracks, ~15–50 Δχ² inside CI width) — hunt brief carries one primary target: the RAR partition-function form. **Kernel scan** (`O15_RUNNING_KERNEL.json`): 4 running-kernel resolvent families — every winner wins by spending the BTFR pole; the pole-preserving subspace ties RAR at best (F4 w=0.9 β=0.5 renorm 187,932 vs RAR 188,542). Constant kernel `K=e^{−√y}` is the pole-preserving fixed point; running-quotient CFs cure KK's Cassini death but not Gate-2 shape; no multi-loop advantage. Signal: early-return attenuation (ignition structure). **Kernel QUMOND recheck** (`O15_KERNEL_QUMOND.json`): ignition signal SURVIVES nuisance marginalization — F2 (c=−0.25,ρ=⅓) and F4 (w=0.9,β=2) beat mu_rar on all 3 tracks (+17…+246 Δχ²); F1 leads canon (+397) but ordering tracks pole-spending there while inverting on the independent-photometry tracks (F4 best — shape preference, not normalization artifact). Empirical leader is now the attenuated-ignition resolvent, not the bare constant kernel. **Mechanism found** (`O15_CAPACITY_RELAXATION.md`): first corpus-derived kernel — fiber capacity `σ²` (ars_magna Eq. 18's *instantaneous*-capacity assumption = the frozen return kernel) relaxes per return-order, `K_j=e^{−√y}(1−e^{−λj})`; algebraic λ\*≈2.5–3 (95% capacity first return). QUMOND ruling-grade: BOTH λ members beat mu_rar on all 3 tracks (+61…+207); λ=2.5 posts pipeline-best −1719.6 on li2018_545. Empirical leader = one-parameter mechanism-named resolvent. Owed: microscopic relaxation variable (what relaxes? — substrate sector); optional η>0 EFE check. **Update 2026-12-22:** the [P]-rung landed — `ITActionOrbitResummation.lean` proves the constant-ratio obstruction, the gap identity `q(1−q)²`, and strict positivity for `0<q<1` (algebraic core only; no kernel adoption under R16). Scale-matched QUMOND control (`O15_SCALE_CONTROL.json`): matched-track paired 95% CIs all include zero — mechanism advantage is largely scale, not shape. |

**Rule:** every item above carries its own closure condition. The monograph is complete *as a research framework* when this ledger exists and is cited — per the joint title ceiling, "unresolved conjectural extensions" is a category the document owns, not hides.

## Addendum 2026-12-18 — boost-invariance wall: attempted fourth derivation route (Devin)
Route tried: derive constitutive boost-invariance from the substrate's condensate structure — if the vacuum sector's excitations are exactly the Lorentz-covariant SM fields (the wrap's condensate content), the response function inheriting the boost group is *suggested* by condensate structure, not postulated.
**Honest verdict: insufficient.** The condensate's SM content gives the *matter* sector's Lorentz invariance; whether the substrate's own constitutive law (the μ-map) respects the same group is exactly the gap — a preferred-frame medium generically does not. The wall stands with its sharpest known statement: O1/O3 close iff substrate constitutive law respects the emergent Lorentz group. No fourth route survived contact.
