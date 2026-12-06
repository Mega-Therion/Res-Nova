# [O]-list burndown log — branch olist/burndown

Worktree: `/tmp/resnova-o-list`, based on `07b3dd96`. All writes inside the worktree.

## Inventory (first pass)

`grep -rn '\[O\]' --include='*.md'` hits ~261 files. After triage, the bulk fall
into: interpretive/ontology readings ([I]-grade, not computable), items needing
external data absent from the repo (Gaia DR4, `eb21_cols.npz`, Planck/CAMB chains,
literature), items already run with recorded verdicts, and items owned by other
agents (excluded). Computable-and-unrun items found so far: 1.

### Inventory detail (surveyed 2026-12-06)

- **PREREG sweep:** all 58 `PREREG*.md` files checked. Every executable one has a
  result JSON/record except: wide-binary orientation + tidal wide-binary (need
  `eb21_cols.npz`, absent), mass-stratified DIP (waits on Gaia DR4), FREE_CEILING
  E4–E7 (needs cobaya + full Planck likelihood; neither installed nor fetched),
  D5 MG evolution (needs N-body sim pipeline verdict already recorded), and the
  sm_from_itt set (excluded/other agent).
- **"Not done"/"stopped" sweep:** the only stopped computation in the tree was
  the DynPop Salpeter refit (done above). Other "not done" notes are heavy
  integrations (Vokrouhlický comet torque, disk W solve — actually later run as
  `ngc5055_disk_w.py`), xAct/Cadabra perturbation checks, or items explicitly
  deferred to RY (D7 box continuation).
- **Script-without-output sweep:** remaining unpaired `.py` files are scratch
  probes inside `exploration/d3_alpha`, `ctc_holonomy`, etc., whose results were
  folded into parent TARGET docs under different output names; no named [O]
  item maps to a rerun.
- **Ledger sweep:** CANON/RULINGS/BASELINE_TRIAGE/AXIOM/OPEN_PROBLEMS/RESULTS
  [O] rows are all parked-with-obstruction, ontology, or need new named attempts.

## Items attempted

### 1. DynPop route-B direct Salpeter refit — DONE [D]

- **Source:** `04_cosmology/o4_dynpop_anchor_2026-12-03/RECORD.md`, post-hoc
  addendum "Not done: a direct refit of route B with Salpeter masses. It was
  started and then stopped, because the machine ran low on memory."
- **What:** route B (`run_dynpop_anchor.route_B`) with `dimf = 0.0` — the observed
  `logMLobs_Re_SPS_Salp` enters unconverted (Salpeter M/L) instead of the frozen
  Chabrier conversion `dimf = 0.24`. Same 500-galaxy RC100-matched sample
  (same seed), same JAM (`PLcyl`) and gas (`mu_gas_late = 0.10`) settings, same
  `JointA0Likelihood` estimator and grid. Post-hoc diagnostic; O4 verdict
  unchanged.
- **Script:** `salpeter_refit_routeB.py` → `SALPETER_REFIT_ROUTE_B.json`.
- **Command:** `python3 salpeter_refit_routeB.py` (system python3, numpy 2.4.6 /
  scipy; the chyren_venv has neither). Exit 0.
- **Results:**
  - Salpeter, PLcyl, μ_gas = 0.10: â₀/A0_REF = **1.919**, φ = 0.751, HIGH, n_fit 464
  - Salpeter, PLcyl, μ_gas = 0.00: â₀/A0_REF = **2.262**, φ = 0.940, HIGH, n_fit 479
  - Salpeter, PLsph, μ_gas = 0.10: â₀/A0_REF = **1.909**, φ = 0.744, HIGH, n_fit 463
  - Chabrier check (dimf = 0.24): â₀/A0_REF = **4.408** — reproduces the frozen
    primary 4.41 ×, validating the harness.
- **Outcome:** the direct fit lands inside the shift-trace bracket (1.36–2.69 ×)
  and confirms it: no standard IMF closes the route-B gap; category stays HIGH.
  Recorded as a [D] addendum in `RECORD.md` (2026-12-06 section). The underlying
  [O] — modelling residual vs departure from μ_std at R_e — stays [O]; it needs
  a modelling decision, not more computation on this sample.

## Skipped (with reason)

- Wide-binary orientation test (`02_galaxy_dynamics/PREREG_WIDE_BINARY_ORIENTATION_2026-10-08.md`):
  needs `eb21_cols.npz` (El-Badry 2021 extract); not present anywhere on disk.
  Skipped: needs external catalogue.
- Mass-stratified DIP (`PREREG_MASS_STRATIFIED_DIP_2026-10-16.md`): explicitly
  waits on Gaia DR4 (~Dec 2026). Skipped: data not released.
- Tidal wide-binary R(s) test (`PREREG_TIDAL_WIDE_BINARY_2026-10-15.md`): same
  `eb21_cols.npz` dependency. Skipped: needs external catalogue.
- O3 Ω_Λ = ln 2, O1 2π, O4 a₀(z) normalization: parked/blocked with documented
  obstructions in `OPEN_PROBLEMS_AND_TESTS.md`; remaining steps are derivations
  or new named attempts, not reruns. Skipped: needs new physics/derivation.
- D7 branch selection (`exploration/d7_stage2/`): five committed box attempts,
  documented obstruction, joint decision with RY. Skipped: needs RY judgment.
- sm_from_itt Q_top/Q_mu items: owned by another agent (excluded list).
- 05_lean_formalization: excluded (grok).
- Cosmology PREREGs (FREE_CEILING, D5 MG evolution, HDE/phantom, Ω_ln2
  Pantheon+): all already executed with result JSONs present, or require
  CAMB/Planck chains not in repo.
