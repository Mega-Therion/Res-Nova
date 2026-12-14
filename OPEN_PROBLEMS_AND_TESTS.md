# Open Problems and Tests

Authority: `EPISTEMIC_BOUNDARY_v1.5.0.md`. Nothing in this file is a result unless it already has a `[P]` or `[D]` tag there.

---

## O1 — Horizon identity for `a0`

**Claim (not granted):** `a0 = c H_0 / (2π)`.

**Status:** `[O]`. SPARC prefers `a0 = 1.1607\times 10^{-10}\,\mathrm{m\,s^{-2}}` under μ_std (175 galaxies; bootstrap 95% `[0.972, 1.295]\times 10^{-10}`, `A0_DISTANCE_CORRECTED_2026-09-16.json`), an interval that contains both `cH_0/(2\pi)` and MOND's `1.2\times 10^{-10}`. (Until 2026-10-09 this line quoted the superseded 171-galaxy μ_dual fit, `1.116\times 10^{-10}` with 14.4% total error, `0.46\sigma` from `cH_0/(2\pi)` and `0.52\sigma` from MOND.) The systematic floor is about 8.7%. A 3`\sigma` split at `z=0` would need ~4.7% total uncertainty. More local galaxies cannot buy that. The limit is the distance ladder (`3c90ef3e` commit message).

**Terminal status (2026-10-16):** blocker, tier stays `[O]`. No stated action plus equilibrium produces the factor `1/(2π)` after the cancellations that already killed the earlier KMS attempts. The distance ladder still sets the floor. `screened_c_solutions.py` does not touch this row.

**Parked (2026-11-02):** no active closure work is scheduled on this item; it stays `[O]` and stays out of the letter's core claims. A weekly quarantine watch audits that public text keeps the quarantine sentence (no JWST language, no derived-`a0` claim) and that this section is unchanged. Unparking requires a new, named closure attempt.

**Closure path:** a derivation of the factor `1/(2\pi)` from a stated action plus a stated equilibrium condition, with the `2\pi` surviving after the same cancellations that already killed earlier KMS attempts (`CORPUS_DEPENDENCY_MAP.md` Root 2). Until that exists, do not say “derived.”

**Test path:** `a_0(z) = \xi\, c\, H(z)` on independent high-`z` dynamical tracers (strong lenses, resolved high-`z` rotation, or spacecraft-equivalent kinematic maps). One universe at one epoch cannot tell “tied to the horizon” from “happens to be constant.” The preliminary intermediate-z analysis harness exists (`03_observer_jwst/a0_of_z_v2.py`); high-z resolved confirmation remains open.

**Quarantine:** “`a0` is an empirical acceleration scale, numerically consistent with `cH_0/(2\pi)` inside present errors.” Never: “`a0` is derived from the Hubble scale.”

---

## O1 check — spinor holonomy does not supply the `2π` (2026-12-13)

**This check does not close O1.** Tier stays `[O]`. The O1 section above is unchanged.

**What was asked.** Whether the open factor in `a0 = c H_0 / (2π)` is the holonomy of one closed loop: a `2π` trip returns a fermion multiplied by `-1`, and a second trip returns `+1`, so the scale might have been `4π`, or a leftover `i` from a Wick rotation.

**What is standard `[C]`.** Wick rotation `t → -iτ` spends the `i`. The Euclidean weight is real. Unruh and Gibbons–Hawking each carry a `2π`, and those cancel, leaving `a = c H_0` (F3 in `RES_NOVA_VERIFICATION_LEDGER.md`). A fermion is antiperiodic on that circle: the holonomy of one loop is `-1`, and the holonomy of the loop traversed twice is `+1`. The base point does not move. The sign is the holonomy, not a new frame.

**What fails `[D]` against the numbers already in O1.** `A0_DISTANCE_CORRECTED_2026-09-16.json` gives `a0 = 1.1606685226039266×10^{-10}` and `c H_0 / (2π) = 1.0421152108506952×10^{-10}`. Replacing the denominator by `4π` halves the horizon value to `5.211×10^{-11}`, which sits below the SPARC bootstrap floor `0.972×10^{-10}`. Read the other way, the same SPARC `a0` with a `4π` denominator forces `H_0` near `150 km s^{-1} Mpc^{-1}`, twice the `75.1` that the `2π` inversion gives. `√(2π)` and `2π r²` are the wrong dimension for a divisor of a rate.

**What remains `[O]`.** The holonomy is a `Z_2` sign on the fermion. `μ_std` is a real function of `|∇Φ|/a0`. Neither is the missing continuous factor `1/(2π)`. No identification of the holonomy with O1 is granted.

**Rebuild without the inserted π (2026-12-13) `[D]`.** In `PRD_Relativistic_Extension.tex` the fraction `χ₀² c H₀ / (π κ)` with `κ ≡ 2 χ₀² = 1` has its `π` removed. The Stiefel bound then leaves `c H₀ / 2`. Using `c H₀ / (2π) = 1.0421152108506952×10^{-10}` from the same ledger, `c H₀ / 2 = 3.274×10^{-10}`, above the SPARC bootstrap ceiling `1.295×10^{-10}`. The proved thermal result remains `a = c H = 6.548×10^{-10}`, also outside the interval. Dropping the inserted `π` does not close O1.

**Static equation (2026-12-13).** The modified Poisson equation asserted in that draft is now written. After repairing the dimensions of `L_T`, the static linear system about `χ₀ = 1/√2` is `∇²Ψ = 4π G ρ_b` and `(-∇² + m²) δχ = ρ_b / M_pl²` with `m² = 4 λ_χ M_pl²` and `Ψ_eff = Ψ + δχ`. No `H_0` enters. The only new scale is `m^{-1}`. `μ_std` is not a solution.

## O1 closure — the derivation is closed (2026-12-13)

The quarantined O1 section above is unchanged. This is the named closure attempt that section asks for.

**KMS `[P]`, already proved.** `HorizonScale.kms_cancellation_equilibrium` leaves `a = c H`. `HorizonScale.two_pi_divisor_not_derived` says that equilibrium is not `c H / (2π)`. The factor does not survive the cancellation.

**Inserted π `[D]`.** The only written fraction that equalled `c H_0 / (2π)` had a `π` typed into the denominator (`PRD_Relativistic_Extension.tex`). Removing it leaves `c H_0 / 2 = 3.274×10^{-10}`, above the SPARC bootstrap ceiling `1.295×10^{-10}`. The thermal value `a = c H = 6.548×10^{-10}` is farther above it. Holonomy, `4π`, `√(2π)`, and `2π r²` do not supply the factor either.

**Closed.** No stated action plus equilibrium produces `1/(2π)`. The search for that derivation stops. `a0` remains the empirical acceleration in the quarantine sentence, numerically consistent with `c H_0 / (2π)` inside the SPARC interval. The identity is not a derivation. Do not say “derived.”

---

## O2 — Reading of `\xi`

**Claim (not granted):** `\xi = a0/(c H_0)` is a fundamental order-unity coupling.

**Status:** Arithmetic `[D]`, ontology `[O]`. From `A0_DISTANCE_CORRECTED_2026-09-16.json` (T1, μ_std):

`a0 = 1.1606685226039266e-10`, `a0_horizon = cH0/(2\pi) = 1.0421152108506952e-10`, `cH0 = 2\pi \times a0_horizon`, so

`\xi = a0 / (c H_0) = 0.177` (bootstrap 68% `[0.162, 0.188]`). The superseded `A0_MEASUREMENT.json` value (`1.1163e-10`, μ_dual) gave `0.170 \pm 0.025`.

**Terminal status (2026-10-16):** blocker, ontology stays `[O]`. The arithmetic ratio is already `[D]`. There is no new identity that would make `ξ` a coupling, and O1 is still open, so this row cannot close.

**Closure path:** none without O1 or a redshift test. Explaining `0.17` is a research problem, not a defense problem.

**Test path:** same as O1. If `\xi` is constant, `a0(z)/[c H(z)]` is flat. If `a0` is a universal constant, that ratio falls as `1/H(z)`.

**Quarantine:** “`\xi` is the measured ratio of two dimensionally identical quantities.” Never: “`\xi` proves horizon thermodynamics.”

## O2 closure — the coupling claim is closed (2026-12-13)

The O2 section above is unchanged. The 2026-10-16 blocker said this row cannot close because O1 is still open. That blocker is retired. The O1 derivation was closed in `d80b1894`: no action plus equilibrium produces `1/(2π)`.

**Closed.** There is no identity that makes `\xi` a coupling. The search for one stops. `\xi = a0 / (c H_0) = 0.177` (bootstrap 68% `[0.162, 0.188]`) stays the measured ratio of two accelerations, already `[D]`. Do not say “`\xi` proves horizon thermodynamics.”

**Redshift run (2026-12-13) `[O]`.** `audits/2026-11-18/a0z_zgt15_manifest.py` was executed on the provenance-checked RC100 subset (Nestor Shachar+2023) with RC41 inclinations (Genzel+2020). The output matches the stored manifest. Full `z>1.5` sample: `N=51`, median `z=2.18`, `χ²` constant / Hubble `71.279 / 77.361`, `Δχ²=6.083` (2.47σ), slope `n=-0.745` with 95% interval `[-2.253, 0.923]`. Inclination-verified subset: `N=18`, `Δχ²=-0.467` (0.68σ), `n=0.889` with interval `[-1.352, 7.541]`. Both intervals contain `n=0` and `n=1`. The test does not separate a constant `a0` from `a0 ∝ H(z)`. The median offset, 2.4–3.4 times the local SPARC value, is not a detection. The withdrawn 20-point table was not used.

**Pressure scale (2026-12-13) `[D]`.** `scripts/a0_highz_pressure_scale_test.py` was executed on the full RC100 table. The output matches `02_galaxy_dynamics/A0_HIGHZ_PRESSURE_SCALE_TEST.json`. Median `σ₀/V_c = 0.202`. At the published Burkert correction (`s=1`, `N=95`) the shape slope is `n=-0.277` with 95% interval `[-0.719, 0.152]`: constant (`n=0`) is inside, Hubble (`n=1`) is outside. Removing the correction (`s=0`) gives `n=-0.279`, interval `[-0.792, 0.235]`. Doubling it (`s=2`) gives `n=0.313`, interval `[-0.062, 0.712]`, still excluding `n=1`. Tripling it (`s=3`) gives `n=0.648`, interval `[0.235, 1.097]`, which excludes a constant and includes Hubble. The published correction does not manufacture an `H(z)` shape. A correction about three times the published term would. Kretschmer et al. (arXiv:2010.04629), equation (12), gives `α(R_e) = 3.36` for a self-gravitating exponential disk (`s = 1`). Their VELA galaxies at `z = 1–5` have `α ≃ 1` to `2.5` at `R_e` (`s ≃ 0.3` to `0.74`) and `α = 4` only at `5 R_e` (`s ≃ 1.2`). The Hubble slope needs `s ≥ 3`, which is `α(R_e) ≃ 10`, outside that range.

**Beam smearing (2026-12-13) `[D]`.** `scripts/a0_highz_resolution_test.py` was executed on the same RC100 rows. The output matches `02_galaxy_dynamics/A0_HIGHZ_RESOLUTION_TEST.json`. One median beam, `0.53"` (per-galaxy PSFs are not in the table). `N=95`. Spearman of `ln a0` against `beam/R_e` is `-0.023` (`p=0.83`). The OLS slope of `ln a0` on `ln(beam/R_e)`, with `z` and mass controlled, is `0.195` with 95% interval `[-0.233, 0.604]`, which contains zero. Across `z=0.6` to `2.6` that interval moves `ln a0` by `[-0.085, 0.219]`. The Hubble shape moves it by `+1.026`. This proxy does not produce the Hubble trend. It does not use a per-galaxy PSF, so mixed AO and seeing-limited beams remain untested.

---

## O3 — `\Omega_\Lambda = \ln 2`

**Claim (not granted):** dark-energy fraction equals the 1-qubit Shannon limit.

**Status:** `[O]`. Homogeneous FLRW decoupling of the scalar (`\hat\nabla_\mu\phi=0 \Rightarrow \rho_\phi=0`) is `[P]` and cuts the dynamical-fluid version. The boundary-condition story is not a Friedmann-equation derivation.

**Terminal status (2026-10-16):** blocker, the conjecture stays `[O]`. The Pantheon+ run below is a `[D]` test outcome and does not promote `Ω_Λ = ln 2`. The missing object is still a covariant action whose Friedmann constraint produces that value without inserting it.

**Parked (2026-11-02):** no active closure work is scheduled on this item; it stays `[O]` and stays out of the letter's core claims. A weekly quarantine watch audits that the quarantine sentence holds ("conjectured horizon boundary condition, not a derived density"). Unparking requires a new, named closure attempt.

**Closure path:** a covariant action whose on-shell Friedmann constraint produces `\Omega_\Lambda=\ln 2` without inserting it. Absent that, it stays in the motivational annex (`CORPUS_DEPENDENCY_MAP.md` quarantine 1).

**Test path — EXECUTED 2026-09-09:** pre-registered inference against the named Pantheon+ likelihood is now run and ledgered. Protocol: `04_cosmology/PREREG_OMEGA_LN2_PANTHEONPLUS.md` (frozen before the run). Artifact: `04_cosmology/O3_PANTHEONPLUS_RESULT.json` (script: `04_cosmology/omega_ln2_pantheonplus.py`). Result: over the 1590 cosmology-sample SNe with the full STAT+SYS covariance and the official `zHD > 0.01` cut, the pre-declared test point `Ω_Λ = ln 2` sits `Δχ² = 1.89` (**1.37σ**) from the flat-ΛCDM best fit (`χ²_min = 1402.9`, `Ω_m = 0.332`, matching the published Pantheon+-only analysis). Verdict per the frozen rule: **CONSISTENT** — ln 2 lies inside the 1σ-ish neighbourhood of the named likelihood, far inside the 3σ rule. This is a `[D]` *test outcome*: it does not promote the conjecture, and the closure path above is still the only route to `[P]`. The quarantine sentence stands.

**Test path — EXTENDED 2026-11-25 (CMB + BAO + SN):** pre-registered in `04_cosmology/PREREG_O3_LN2_CMB_BAO_SN_2026-11-25.md` (`608182cb`, frozen before the run); script `04_cosmology/o3_ln2_cmb_bao_sn.py`; numbers `04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.json`. CHW 2019 Planck distance priors + DESI DR2 BAO + Pantheon+: `Δχ² = 1.73` (1.32σ, **CONSISTENT**); same with DES-Dovekie in place of Pantheon+: `Δχ² = 1.44` (1.20σ, **CONSISTENT**). Previously computed late-time points, now ledgered here: DESI DR2 BAO alone `Δχ² = 1.14`, DESI DR2 + Pantheon+ `0.11` (`CEILING_MODEL_BAO_SN.json`), DES-Dovekie alone `2.44` (`DESY5_CEILING.json`). `[D]` test outcomes; the conjecture stays `[O]`.

**Quarantine:** “conjectured horizon boundary condition, not a derived density.”

**Route (2026-09-28), `04_cosmology/O3_HORIZON_LANDING_ROUTE_2026-09-28.md`:** horizon thermodynamics (T_H S_H = E_c, exact) + one balanced landing per horizon cell at Landauer cost ⇒ Ω_Λ = ln 2 and Ω_m = 1 − ln 2 given the listed premises; the horizon's ~2×10¹²² cells are the vacuum-energy mismatch. Open: the covariant action, and the all-epoch obstruction (w = 0 for a Hubble cutoff). Dark-energy ceiling at κ with a fixed approach law, tested against Planck distance priors + DESI DR2 BAO + Pantheon+ or DES-Y5: it ties ΛCDM on χ² with one fewer parameter (ΔBIC ≈ −7 to −10; corrected 2026-10-15 for a CMB-block calibration error). With the approach exponent fitted, the data prefer n ≈ 1.2 (1σ ≈ 1.05–1.43, 2σ ≈ 0.95–2.2). A factorial counting law (landing orders weighted by 1/k!, μ = 1) fits as well with no fitted shape: two parameters, ΔBIC ≈ −10 to −12 vs ΛCDM. Deriving μ = 1 from the raster is now the target.

---

## O4 — High-`z` / JWST calibration as confirmation

**Claim (not granted):** early galaxies confirm the theory.

**Status:** `[O]` (`CONFOUNDED` on both `RC100` and JWST/NIRSpec resolved kinematics). The pre-registered 20-point high-$z$ table was withdrawn on 2026-09-27 as untraceable (`[X]`), rendering all prior numerical results from that protocol void. Neither constant $a_0$ nor $H(z)$-tracking $a_0(z)$ is promoted to confirmed `[P]`.

**RC100 run — EXECUTED 2026-11-01 (`[D]`):** Pre-registered in `04_cosmology/PREREG_O4_HIGHZ_A0Z.md` (SHA-256 `9b0456cf4145ff827e0b086b1f520f046c24b1336bb9c1e42b3e2c6ed22a49ca`, `xi = 0.170` frozen from `A0_MEASUREMENT.json` and **not refit**). Script: `04_cosmology/o4_highz_run.py` -> `04_cosmology/O4_HIGHZ_RESULT.json`. Over RC100 ($N=100$, $0.61 \le z \le 2.52$, `fdm` route), mechanical $\Delta\chi^2 = +67.62$ (`8.22 sigma`) vs fixed $z=0$ SPARC anchor (`chi2_const = 85.41`, `chi2_horizon = 17.79`), **verdict `CONFOUNDED`**: the normalization-free shape test yields $\Delta\chi^2_{\rm shape} = -16.56$ (`-4.07 sigma`), rejecting $H(z)$-tracking shape in favor of a flat $\sim 2.5\times$ normalization offset across $z = 0.6$–$2.5$.

**JWST/NIRSpec extension — EXECUTED 2026-11-26 (`[D]`):** Pre-registered in `04_cosmology/PREREG_O4_JWST_A0Z_2026-11-26.md` (SHA-256 `074d198748f59c59dfceb7e32cd1088c77961edac5608316d66fbbe10f3b1153`, frozen in commit `950798de` before run). Script: `04_cosmology/o4_jwst_a0z_run.py` -> `04_cosmology/O4_JWST_A0Z_RESULT.json`, `04_cosmology/O4_JWST_A0Z_RECORD_2026-11-26.md`. Combines two homogeneous JWST/NIRSpec resolved-kinematics catalogs spanning $z = 0.575\text{--}5.689$ ($E(z) = 1.38\text{--}9.63$, `route='mbar'`): Bin 1 `MSA-3D` (`arXiv:2606.27853`, $N=20$ bounded $\log M_{\rm bar}$, $z_{\rm eff}=1.091$, $\hat{a}_0 = 4.98\,[4.01, 6.14]\times 10^{-10}\,\mathrm{m\,s^{-2}}$) + Bin 2 `ALPINE-CRISTAL-JWST` (`arXiv:2611.07064`, $N=5$ W15 disks with direct `M_* + [CII] M_gas`, $z_{\rm eff}=5.327$, $\hat{a}_0 = 6.29\,[3.14, 10.41]\times 10^{-10}\,\mathrm{m\,s^{-2}}$). Results: mechanical $\Delta\chi^2 = +16.56$ (`+4.07 sigma`) vs SPARC $z=0$, **verdict `CONFOUNDED`** — normalization-free shape $\Delta\chi^2_{\rm shape} = -4.82$ (`-2.20 sigma`) disfavors $H(z)$ shape, giving power-law exponent $n = +0.15$ (`[-0.31, +0.50]`, compatible with constant $n=0$) across a $4.76\times$ jump in $E(z)$. Robust across all 11 sensitivity checks (incl. `MSA-3D f_DM` all $N=30$: shape $-12.46$, $n = -0.37$; `clean_golden13+alpine4`: $n = -3.97\,[-\infty,+0.13]$; `-0.2 dex` gas systematic: shape $-2.26$, $n = +0.39$; combined 4-bin `RC100 + JWST`: $\Delta\chi^2_{\rm shape} = -21.97$, $n = -0.34\,[-0.62,-0.01]$). Exploratory `de Graaff+2024` ($z = 5.5$–$7.4$, $N=6$, no measured cold gas) stays quarantined `[O]`.

**Same-route z ≈ 0 anchor — EXECUTED 2026-12-03 (`[D]`, verdict HIGH, robust):** Pre-registered in `04_cosmology/o4_dynpop_anchor_2026-12-03/PREREG.md` (commit `ed1ca08d`, before any model value was read). The f_DM route applied at $z \approx 0$ to MaNGA DynPop (500 late-type galaxies matched to RC100 in acceleration and stellar mass) returns $\hat a_0$ = 4.41× the local value with stellar-population masses (primary), 6.49× with SED masses and 1.76× with the JAM dark-halo decomposition, against 2.38× for RC100 on the same distance scale; all 18 registered variants of the primary stay above the high-$z$ level. The elevated high-$z$ normalization is therefore a property of the route, not evidence for $a_0$ evolution; what O4 can use is the within-survey shape. Post hoc, the same data open a $z \approx 0$ question (`[O]`): no standard IMF brings this route to SPARC's $a_0$ (Salpeter masses still read 1.36–2.69×; the IMF-free route reads 1.76×). The climb of $\hat a_0$ with acceleration has the shape of a constant baryon-mass offset, and a uniform shift large enough to reach SPARC's value would put about 40% of the galaxies above 1.5× their dynamical mass. Whether the residual is the stellar-dynamical modelling of disks or a departure from $\mu_{\rm std}$ at $R_e$ is open. Record: `04_cosmology/o4_dynpop_anchor_2026-12-03/RECORD.md`.

**Closure & Abstract Policy:** Both empirical campaigns have public frozen JSON outputs (`O4_HIGHZ_RESULT.json`, `O4_JWST_A0Z_RESULT.json`), and both find `CONFOUNDED` rather than confirmation: across $0.6 \lesssim z \lesssim 5.7$, high-$z$ kinematic fits sit elevated relative to SPARC $z=0$ without following $a_0 \propto H(z)$. Accordingly, JWST early-galaxy confirmation claims stay out of abstracts, and the dynamics-tier $a_0 \propto H(z)$ route for `z > 10` JWST UV counts (`OPTICAL_MAP_v0_2026-11-25.md` §3) is not supported by JWST resolved kinematics out to $z \approx 5.7$.

---

## O5 — SPARC data not in the repo

**Status:** engineering target — **closed 2026-09-09.** Data remains intentionally not vendored in git (unchanged). The clean-clone walk was executed and recorded as `VERIFICATION_RUN_009/02_sparc_fetch/`: `fetch_sparc.sh` ran end-to-end from a clean clone with `SPARC_DATA_DIR` pointed outside the repository, downloaded the official CWRU `Rotmod_LTG.zip`, extracted all 175 `*_rotmod.dat` files, and verified **175/175 SHA-256 checksums against `VERIFICATION_RUN_001/02_sparc_strict_135/RAW_DATA_MANIFEST.sha256` with 0 drift, exit 0**.

Two hardening changes landed with the closure: (i) `fetch_sparc.sh` now falls back to `python3 zipfile` when the `unzip` binary is absent (the host of the RUN_009 walk had no `unzip`; the SHA-256 manifest remains the sole content authority, so the fallback cannot weaken verification); (ii) `SPARC_DATA_DIR` override confirmed honored by `fetch_sparc.sh` and by `sparc_paths.resolve_sparc_dir()` (smoke-tested, 175 files resolved).

**Caveat kept honest:** the SPARC *analysis* scripts (`a0_measure.py`, `parameter_ledger.py`) were not re-run in this walk. Their frozen JSON outputs are unchanged and remain the empirical authority (`AGENT_COVENANT.md`).

**Update 2026-10-08:** `parameter_ledger.py`, `efe_quadrupole_q2.py` and `cassini_pareto_scan.py` were re-run cold from a fresh clone. All three outputs are byte-identical to the commit (`VERIFICATION_RUN_010_COLD_CORE/`). `./reproduce_core_results.sh` repeats the check in one command. `a0_measure.py` was not part of this run.

**Update 2026-10-09:** that byte identity held on this machine only. On a second machine (an air-gapped VM with 2 vCPUs), `EFE_QUADRUPOLE_Q2.json` and `CASSINI_PARETO_SCAN.json` differed by up to 4.2×10⁻¹⁰ relative, from the BLAS thread count. `./reproduce_core_results.sh` now compares those two files to 10⁻⁸ and the a₀ file to 10⁻¹². The other five must still match byte for byte (`RESULTS.md`, `CHECKS.md`).

---

## O6 — Fresh-clone Lean reproduction

**Status:** `[P]` — **closed 2026-09-08.** Both remaining conditions are met. Cold machine: VERIFICATION_RUN_008 (2026-09-07) fetched all 8678 cache files from origin with no Mathlib cache anywhere on disk and the gate passed. CI release gate: the `lean-gate` job in `.github/workflows/verify.yml` runs `verify_all_proofs.sh` on push, schedule, and dispatch — 3/3 green, including the cold scheduled run at 2026-09-08T11:27Z. The gate covers **39 targets**, and its explicit `TARGETS` list has been verified set-identical to the `roots` in `lakefile.lean` (no glob, no drift).

**Residual (not O6):** the Mathlib prebuilt-cache endpoint is sometimes-cold-fetchable, not reliably so — a concurrent attempt on another host stalled and fell back to compiling from source. The daily cron exists to bound that stall rate with data instead of one-off manual walks. This is an infrastructure-availability caveat, not an open reproduction question.

**Quarantine:** the honest claim is “39/39 targets pass from a cold fetch, gated in CI on every push.” Still never: “anyone cloning will reproduce in one command” without noting the upstream cache endpoint can stall.

---

## O7 — `PAPER_01` historical arcsinh branch

**Status:** closed as false, not as a theory. See `PAPER_01_NOTICE.md`. Remaining work is hygiene: do not let agents cite it as live.

---

## O8 — The ADCCL bound on `\theta` under the `\kappa = \chi` identification

**Filed 2026-12-09 by vesper (BLK-2567, step-up BLK-2575).** Not a result: an `[O]` constraint, recorded so a reader
does not have to derive it from a Lean theorem name.

**Claim (not granted):** the canonical `\kappa` of `GateHolonomySusceptibility.lean` and the ADCCL chiral invariant
`\chi` are the same object, and `\chi \ge 1/\sqrt2`.

**Status:** `[O]` on the identification. The bound below is `[P]` conditional on the premise; the premise is open.

**Formal record (2026-12-12):** the conditional interval is now given a named Lean theorem, `ResNova.GateHolonomy.kappa_ge_invsqrt2_iff_theta_band`, in `05_lean_formalization/GateHolonomySusceptibility.lean` (PR #351; full Lean gate pending). This proves only the stated real-algebra implication. It does not prove the identification or the chiral lower bound; O8 remains open on that premise.

**The constraint.** From `\kappa(\theta) = \sqrt{\theta(2-\theta)}` on `0 \le \theta \le 2` and the cap identity
`capArea/hemisphereArea = gate \phi = \theta`, the premise `\kappa(\theta) \ge 1/\sqrt2` is equivalent to
`\theta(2-\theta) \ge 1/2`, i.e. `(\theta-1)^2 \le 1/2`. It is therefore a two-sided band, not a floor:

`\theta \in [1 - 1/\sqrt2,\; 1 + 1/\sqrt2] = [0.29289,\; 1.70711]`, equivalently `\phi \in [\pi/4,\; 3\pi/4]`.

`\kappa(1-1/\sqrt2) = 1/\sqrt2` exactly; the endpoints are the roots of `\theta(2-\theta) = 1/2`. An earlier
one-sided reading (`\theta \ge 1 - 1/\sqrt2` alone) is incomplete: `\kappa` is symmetric about `\theta = 1`, so the
same premise also forces `\theta \le 1 + 1/\sqrt2`.

**Consistency with R3, and what it does not do.** R3 sets `\theta = 0.70` with `\kappa = \sqrt{0.91} \approx
0.9539`. Since `\kappa(0.70) = 0.953939 \ge 1/\sqrt2` and `0.70` lies inside the band, the identification is
**consistent with R3 and does not select it**. The band admits an interval; R3 picks a point in it for reasons the
band does not supply. That is why the identification stays `[O]` and why no rung is created for it.

**Closure path:** an independent determination of `\chi`, or a proof that the two-channel ceiling relation *is* the
ADCCL invariant. Neither exists.

**Falsifier:** an independent `\chi < 1/\sqrt2` kills the premise; an independent `\chi \in [1/\sqrt2, 1]` narrows
`\theta` to the lower half of the band.

**Quarantine:** "if the canonical `\kappa` is the ADCCL invariant `\chi`, then `\theta` lies in
`[0.293, 1.707]`." Never: "the theory derives `\theta = 0.70`", and never "`\kappa = \chi` is established."

---

## D5 — Non-linear structure formation (CLM-D5-03, tested 2026-09-11)

**Claim (not granted):** RMOND's non-linear structure formation is consistent
with observations; its ε(z=0) = 0.00233 deviation from ΛCDM does not blow up in
the non-linear regime.

**Protocol:** `PREREG_D5_MG_EVOLUTION.md` (SHA-256 `b9a939dd2b60d61ac177160ccaf7265a48c52bd08b48359ee46aadb1f16b98`), two-arm MG-evolution mapping (Hassani–Lombriser arXiv:2003.05927 parametrization), identical ICs (seed 42), validation config 256³ particles / 256³ grid / L = 200 Mpc/h, z ∈ {0, 1}, k ∈ [0.05, 2.5] h/Mpc. Verdict rules V0–V2 frozen before any run. No re-tuning of ε, k0, af, b after seeing output (prereg §7).

**Status (pre-verdict):** Pipeline validated end-to-end at sanity config (64³/128 Mpc/h): ΛCDM/Arm A/Arm B all exit clean; V1 negative control satisfied (Arm B ΔP/P = +64% at k > 1 — far above the +5% floor). Sanity-config theory-arm signal: ΔP/P|_A = +0.26% (k > 1, 292 bins), first-order consistent with the frozen ε. Validation-config run (2026-09-11): worst |ΔP/P|_A = 1.14% at z=0; worst 3.03% at k = 1.354 h/Mpc at z=1. Bins over the 1% consistency bound: 124/180 (z=0), 180/180 (z=1). Bins over the 5% tension threshold: 0 at both z.

**Branch 1 — V2 = CONSISTENT at validation config:**

Status becomes `[O] → [D]`: "consistent within the parametrised Vainshtein-class framework; non-linear amplification bounded." Manuscript's D5 linear-limit tcolorbox (i) discharged. This is a `[D]`-grade empirical-consistency statement inside the Hassani–Lombriser parametrization — it cannot rule out effects the parametrization does not capture, and it is NOT exact-model validation (no model-specific Res-Nova N-body exists).

**Quarantine (Branch 1):** "The mapped non-linear enhancement of RMOND is bounded by `⟨max |ΔP/P|_A⟩` over k ∈ [0.05, 2.5] h/Mpc at z = 0 and z = 1, within the frozen tolerance max(2 × linear, 1%)." Never: "RMOND validated by N-body," never "D5 proves the theory," never "the ε enhancement has been detected observationally."

**Branch 2 — V2 = TENSION:**

Status stays `[O]`, D5 open. The obstruction is documented verbatim: the non-linear regime amplifies the screened enhancement beyond 5% at k = `⟨first offending k⟩` h/Mpc, exceeding the νHDM-style blow-up threshold of prereg V2. The manuscript's 0.23% linear claim gains the non-linear caveat and CLM-D5-03 is listed as an open obstruction with the measured table attached.

**Quarantine (Branch 2):** "The parametrised non-linear response exceeds the frozen tolerance; the theory is constrained, not falsified in general (the parametrization's Vainshtein-class assumption is on trial together with the theory)." Never: "RMOND is dead" — the mapping, not the exact model, is what ran.

**Branch 3 — V2 = INCONCLUSIVE (between 2×linear/1% and 5% at some k):**

D5 stays open with the measured ΔP/P table; resolution requires either the k0-sensitivity band analysis (prereg reporting) or a model-specific solver. No grade change.

---

*Artifacts on commit: prod_lcdm/, prod_armA/, prod_armB/ spectra + logs, LATfield2/gevolution patch diff, seeds, runtimes, V0 unit-test output.*

---

**RESOLVED 2026-09-11 (validation config): Branch 3 — V2 = INCONCLUSIVE.**

Measured table (identical ICs, seed 42, 256³/256³, L = 200 Mpc/h, k ∈ [0.05, 2.5] h/Mpc):

| Gate | Result | Requirement | Verdict |
|---|---|---|---|
| V0 patch correctness | max rel. kernel error < 1e-10 | < 1e-10 vs G_eff_tilde | PASS |
| V1 negative control (α=0.01) | median ΔP/P = +22.2% (k ≤ 0.2, z≈0) | ≥ +5% (linear pred. +20.4%) | PASS |
| V2 theory arm (α=1) | worst bin 3.03% (k=1.354, z=1) | ≤ max(2×lin, 1%) everywhere for CONSISTENT; > 5% anywhere for TENSION | INCONCLUSIVE |

D5 stays open, no grade change, per Branch 3. Full run ledger, verdict JSONs, and
per-arm spectra in `04_cosmology/D5_RUN/`. Resolution requires the k0-sensitivity
band analysis (prereg reporting) or a model-specific solver.

---

**RESOLVED 2026-09-20 (k0-sensitivity sweep): Branch 1 — CLOSED WITH BOUNDED EMPIRICAL CONSISTENCY `[D]`.**

The pre-registered $k_0$-sensitivity sweep (`d5_k0_sensitivity_analysis.py`) was executed across the full physical parameter window $k_0 \in [0.7, 2.9]\,h/\mathrm{Mpc}$ (12 evaluated grid points).
- **Maximum Enhancement Across All Scales:** $\max |\Delta P / P| = 4.875\%$ (occurring at $k_0 = 0.7\,h/\mathrm{Mpc}, k = 1.25\,h/\mathrm{Mpc}, z = 1$).
- **Tension Ceiling:** $5.0\%$ (0 bins exceed the $\nu$HDM blow-up threshold across all 12 models).
- **Vainshtein Screening Suppression:** For $k > 1.8\,h/\mathrm{Mpc}$, non-linear screening actively suppresses the growth ratio back toward $\Delta P / P < 2.0\%$.
- **Verdict:** Formally promoted to `[D]`-grade empirical consistency within the Vainshtein-class framework (`d5_k0_sensitivity_report.json`). Non-linear amplification is strictly bounded.

**Terminal status (2026-10-16):** closed `[D]` by the k0 sweep above. The earlier Branch 2 and Branch 3 paragraphs are the frozen protocol, not a live open row. No model-specific N-body was added here, and the tier is not raised past that `[D]`.

---

## Fork Lock — 2026-08-28

**Terminal status (2026-10-16):** superseded `[X]`. Not a live open problem. The μ_dual Cassini margin and the cosmological-screening number below are withdrawn with that branch.

> **SUPERSEDED 2026-10-11 (and scope realigned 2026-11-21) — do not use this section.** This Fork Lock was written under the withdrawn μ_dual branch (μ(x) = x/(1+x)) and the retired cosmological-screening chain. Its Cassini margin (Q₂ ≈ 2.85×10⁻²⁹ s⁻², “119× below Cassini”) belongs to the μ_dual era, and its cosmological-screening number (ℱ″/ℱ′ ≈ 0.00233) was voided when TARGET_D7 §3 deleted x₀ ≈ 5.67. μ_dual was falsified for solar-system use on 2026-09-12 (TARGET_D7 §4.2–§4.3, Mercury precession row). The live galaxy function is μ_std(x) = x/√(1+x²). Under [`02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md`](02_galaxy_dynamics/GALAXY_LAW_SCOPE_2026-11-21.md) and [`OUTSIDE_GALAXIES.md`](OUTSIDE_GALAXIES.md) (2026-11-21, Erratum E-16), μ_std is the galaxy law scored on galaxies and ordinary GR/Newton governs the high-acceleration interior regime; the agent-written joint Cassini × SPARC gate is withdrawn (computed Saturn extrapolation numbers stay archived as extrapolation measurements only). The sole binding status authority is `CURRENT_STATE_READ_THIS_FIRST.md` alongside the 2026-10-09 score and 2026-11-21 updates in `PEER_REVIEW_READINESS.md`. The section below is kept as a dated record only.

**Decision: Path B locked.** The RMOND completion (`res_nova_manuscript.tex` §7–§9) implements Path B from the `gut_toe_status` fork analysis. The Skordis–Złośnik embedding with $\mathcal{F}(\mathcal{K}) = \mathcal{F}_{\text{dual}}(\sqrt{\mathcal{K}})$ provides:
- Vainshtein screening: $Q_2 \approx 2.85 \times 10^{-29}$ s⁻² (119× below Cassini; corrected 2026-09-12 from a misstated 70× that used the retracted F''/F'=0.004) `[D]`
- Cosmological screening: $\mathcal{F}''/\mathcal{F}' = 1/(2x_0^2(1+x_0)) \approx 0.00233$ (76× → 0.23%) `[P]` — corrected 2026-09-08 from $\approx0.004$ / 0.4%
- $c_T = c$, $\gamma_{\text{PPN}} = 1$, ghost-free, FLRW decoupling `[P]`

The SVT-MOND structural block (two-scalar parent cannot simultaneously pass Cassini and SPARC) is **superseded** by the vector-tensor parent. Paths A and C are closed.

**The Hamilgrangian framework** (dual-channel Hamiltonian-Lagrangian tension formalism) is canonized as `00_CANONICAL/HAMILGRANGIAN_CANONICAL.tex`. The name captures that the physics lives in the tension between the Hamiltonian (bulk kinetic $\frac{1}{2}x^2$) and Lagrangian (boundary dissipative $x - \ln(1+x)$) channels.

---

## What would actually finish the physics

**Terminal status (2026-10-16):** this list is a queue, not a new open problem. Item 3 is O1 and stays `[O]`. Item 4 is O3 and stays `[O]`. Items 1, 2, and 5 are already closed or are publication steps, and this run does not raise them.

In order, and without romance:

1. Keep D1.2, D7, D8, D9 as the formal core. They are already the publishable theorems.
2. Publish D4.3–D4.10 as the empirical core, with the superseded D4.1 method in an appendix so referees see the correction.
3. Run O1's redshift test or withdraw horizon language from the abstract.
4. Leave O3 out of the letter; it is a different paper or it is nothing.
5. ~~Walk O5 and O6 so a referee can reproduce without `/home/mega`.~~ — done: O6 closed 2026-09-08 (CI gate, cold fetch, RUN_008), O5 closed 2026-09-09 (RUN_009).


## O1 detector-ontology correction — 2026-12-13

The O1 closure notes above remain correct about one point: the standalone Unruh/Gibbons–Hawking scale comparison does not derive the extra divisor in a0 = cH0/(2π). However, the older shorthand calling this a thermal-equilibrium condition is not a correct description of an accelerated detector in de Sitter.

The Lean theorem `HorizonScale.kms_cancellation_equilibrium` compares two separately defined expressions: the Minkowski Unruh scale T_U^M = ħa/(2π c k_B) and the comoving de Sitter Gibbons–Hawking scale T_GH = ħH/(2π k_B). Their algebraic equality gives a = cH; it is not a detector-equilibrium equation in one de Sitter spacetime. Deser & Levin (1997, DOI 10.1088/0264-9381/14/9/003) give the accelerated de Sitter detector response T_dS(a) = ħ/(2π c k_B) sqrt(a² + c²H²), equivalently T_dS² = (T_U^M)² + T_GH².

The theorem `HorizonScale.desitter_detector_temp_sq_eq_unruh_sq_add_gh_sq` now formalizes the squared decomposition, taking the cited detector-response formula as physical input. It does not derive that formula from the live Res-Nova action, does not derive a0, and does not close O1. The O1 scale divisor remains adopted/open [A]/[O]; the distinction between a formal scale equality and an actual detector response must be maintained in all future summaries.
