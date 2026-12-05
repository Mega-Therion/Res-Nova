# O6: Lean 4 Fresh-Clone Reproduction Guide

## Prerequisites

1. **Install Elan** (Lean toolchain manager):
   ```bash
   curl https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh -sSf | sh
   ```
   This installs `lean`, `lake`, and the `elan` version manager.

2. **Verify the pinned toolchain** (from `05_lean_formalization/lakefile.lean`):
   ```bash
   cd 05_lean_formalization
   cat lean-toolchain && lake --version && lean --version
   ```
   The toolchain is pinned in `lean-toolchain`. Elan will auto-download the exact
   version when the project is first used.

## Fresh-Clone Reproduction Steps

```bash
# 1. Clone the repository
git clone https://github.com/Mega-Therion/Res-Nova.git
cd Res-Nova

# 2. Enter the Lean formalization directory
cd 05_lean_formalization

# 3. Download Mathlib build cache (saves ~30 min compile time)
lake exe cache get

# 4. Build all 30 declared targets
lake build

# 5. Verify axiom hygiene (no sorry, no admit, standard axioms only)
./verify_all_proofs.sh
```

## Expected Output

All 30 declared targets should compile with `exit code 0`. The axiom check should show
exclusive dependence on `[propext, Classical.choice, Quot.sound]` — the standard
foundational axioms of Lean 4's type theory.

## Modules

| Module | Theorem | Status |
|--------|---------|--------|
| GODActionKinematics.lean | Dual-channel polynomial identity | [P] |
| MuProjection.lean | μ(x) cosine geometry, quadratic law root | [P] |
| DualChannelDerivation.lean | F(x) = x²/2 - x + ln(1+x), F'(x) = x/(1+x) (the retired μ_dual branch; true as mathematics) | [P] |
| ITActionClosure.lean | Information tension action closure | [P] |
| CovariantCompletion.lean | RAQUAL superluminal failure | [P] |
| TensorSpeed.lean | c_T = c constraint | [P] |
| PPNLimits.lean | γ_PPN = 1, Newtonian recovery | [P] |
| DeSitterExtremal.lean | Horizon lapse vanishes | [P] |
| SOCasimirGenuine.lean | so(n) Casimir eigenvalues | [P] |
| SkordisZlosnikEmbedding.lean | Covariant embedding properties | [P] |
| RelativisticStability.lean | Stability conditions | [P] |
| YettParadigm.lean | Ramanujan-Yett spectral gap (conditional on assumed gap bound; no operator/domain) | [P-cond] |
| CosmologicalSector.lean | Cosmological sector definitions | [P] |
| HorizonScale.lean | KMS 2π cancellation, ξ = 1 | [P] |
| AXIOMS_V2.lean | Axiom inventory | [P] |
| PrintAxioms.lean / PrintAxiomsD8.lean | Axiom reporting utilities | [P] |

## Known Issues

- **Mathlib is multi-GB.** `lake exe cache get` downloads pre-built `.olean` files
  from the Mathlib CI cache. Without it, `lake build` compiles all of Mathlib
  from source (~30-60 min depending on hardware).
- **First `lake build` on a cold machine** (no host cache) has been demonstrated
  in the current pinned sandbox with Mathlib fetched (30/30 PASS). It is not yet a
  CI release gate — see OPEN_PROBLEMS_AND_TESTS.md O6.
- **Not a CI release gate.** Running Lean in CI requires multi-GB Mathlib
  download. The recorded PASS was local. Do not pretend CI runs Lean until
  someone walks `lake exe cache get` on a blank GitHub Actions runner.

## O6 result (2026-12-05)

Run by Vesper on a sandbox host from a blank project state (no `.lake` present before the run),
against `main` at `fafd01f7`.

```
git clone https://github.com/Mega-Therion/Res-Nova.git
cd Res-Nova/05_lean_formalization
lake exe cache get          # exit 0, Mathlib 5eec30bc, 6.8 GB
lake build                  # exit 0, 8,893 jobs, "Build completed successfully"
bash verify_all_proofs.sh   # exit 0
```

- `verify_all_proofs.sh`: `TARGETS == lakefile roots (199 modules)`, 199 `OK`, 0 failures, exit 0.
- Axioms: every reported theorem depends only on `[propext, Classical.choice, Quot.sound]`.
- Toolchain `leanprover/lean4:v4.33.0-rc1`; Mathlib `5eec30bc56ed5a23be2e27c544a949ba0bceddeb`.

What this establishes: the pinned project reproduces from a fresh clone with `lake exe cache get`
and `lake build`, and the gate passes with standard axioms only.

What it does not establish: a GitHub Actions runner. The run was on a sandbox host with network
access to the Mathlib cache. Making Lean a CI release gate still requires a workflow that walks
the same steps on a blank runner. That remains the CI half of O6.
