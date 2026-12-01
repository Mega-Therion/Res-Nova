# Deposit Verification Ledger

**Generated:** 2026-08-29T13:10:15Z by `tools/vault_scripts/build_deposit_ledger.py`
**Repo HEAD:** `d54924f594ed59404f7b777f97eabc8e8a0312f1`
**Suites executed this run:** yes

Every artifact is bound to a SHA-256 of its source **and** to a verification
result. A hash of a file that does not compile is a hash of a file that does
not compile; both are recorded and neither is inferred from the other.
Anything not observed this run is written `NOT-RUN`, never assumed.

## Scope warning

The three Lean projects below have three different toolchains and three
different warrants. **Their module counts must never be summed.** Doing so is
how this corpus accumulated "17 / 18 / 19 / 24 / 25 modules" across documents.

## Res-Nova formal suite

- **Path:** `Research_and_Data/Res_Nova_Monograph/05_lean_formalization`
- **Toolchain:** `leanprover/lean4:v4.33.0-rc1`
- **Git HEAD:** `d32972705d82146fa34814ddff0b918b43790b40`
- **Files on disk:** 28
- **Gate:** `verify_all_proofs.sh` covers 28 of 31 lakefile roots -- **UNGATED: 3, mckay_generation_count, z3NetChirality**
- **`sorry` in code (comments stripped):** 0
- **`axiom` declarations:** 0  (sorry-free is *not* axiom-free)
- **Warrant:** Gated. Target list machine-enforced against lakefile roots. Per-identity warrant in GUT_TOE_CANONICAL_SCOPE.md 2.1 -- some theorems assume the step that needed checking.

| Module | Verified by | SHA-256 (first 16) | Lines | Thms | sorry | axioms |
|---|:---:|---|---:|---:|:---:|---:|
| `AXIOMS_V2` | gate | `b97956c37bb3dbcb` | 90 | 2 | no | 0 |
| `CartanTrialityGenerations` | gate | `016c91f869cb5e6d` | 62 | 4 | no | 0 |
| `ChiralCellularDuality` | gate | `cd33d10532322375` | 27 | 3 | no | 0 |
| `CosmologicalSector` | gate | `b16b3ddcd867e057` | 57 | 4 | no | 0 |
| `CovariantCompletion` | gate | `3aa5a91b59d41151` | 122 | 6 | no | 0 |
| `DeSitterExtremal` | gate | `4866e866dcc6eb66` | 81 | 4 | no | 0 |
| `DualChannelDerivation` | gate | `4ccc44d3afda1c0d` | 70 | 4 | no | 0 |
| `GODActionKinematics` | gate | `c966e191978b3103` | 54 | 3 | no | 0 |
| `GenerationIndex` | gate | `a7472bc7b8db0846` | 62 | 2 | no | 0 |
| `Hamilgrangian` | gate | `257a00acda8d2ce0` | 193 | 12 | no | 0 |
| `HorizonScale` | gate | `a245b9073794d87e` | 116 | 3 | no | 0 |
| `ITActionClosure` | gate | `baea9b44169cc72e` | 143 | 6 | no | 0 |
| `MuProjection` | gate | `6fe167f5a7d8d9f4` | 188 | 10 | no | 0 |
| `PPNLimits` | gate | `6c965c7307e7c26b` | 63 | 3 | no | 0 |
| `PrintAxioms` | gate | `7b8916c10992d241` | 25 | 0 | no | 0 |
| `PrintAxiomsD8` | gate | `16ec38941427db53` | 52 | 6 | no | 0 |
| `RamanujanModularBounds` | gate | `77827ac3feb9770e` | 20 | 2 | no | 0 |
| `RapidityEquipartition` | gate | `d811b13b5204cab3` | 60 | 4 | no | 0 |
| `RelativisticStability` | gate | `ff869e61fdd9b5ec` | 61 | 3 | no | 0 |
| `SOCasimirGenuine` | gate | `ecd765cbb7dc461b` | 124 | 8 | no | 0 |
| `SkordisZlosnikEmbedding` | gate | `f93326858dc8747a` | 105 | 6 | no | 0 |
| `SovereignRegularity` | gate | `fedae3de5174bed1` | 222 | 8 | no | 0 |
| `SovereignSemiotics` | gate | `c1027117ac6199ba` | 87 | 3 | no | 0 |
| `SovereignSpinCeiling` | gate | `2c9e7dd9a39c66ce` | 38 | 2 | no | 0 |
| `TensorSpeed` | gate | `bf067db214340983` | 138 | 10 | no | 0 |
| `TrialityFixedSubalgebra` | gate | `e4d8be251453a86f` | 102 | 6 | no | 0 |
| `TrialityG2` | gate | `fd16b1006138d170` | 93 | 7 | no | 0 |
| `YettParadigm` | gate | `f1ecdec955fa6bf0` | 73 | 5 | no | 0 |

## ChyrenLogic corpus

- **Path:** `Research_and_Data/03_Formal_and_Lean/formal`
- **Toolchain:** `leanprover/lean4:v4.30.0-rc2`
- **Git HEAD:** `d54924f594ed59404f7b777f97eabc8e8a0312f1`
- **Files on disk:** 58
- **UNVERIFIED files on disk:** 32. Present in the tree, seen by no compiler. **These must not be deposited as verified material.**
- **Imported by package root:** 23 of 58 files on disk. Files present are not files compiled; only the imported set is verified.
- **`sorry` in code (comments stripped):** 0
- **`axiom` declarations:** 14  (sorry-free is *not* axiom-free)
- **Warrant:** The CI gate per CLAUDE.md. `lake build ChyrenLogic`.

| Module | Verified by | SHA-256 (first 16) | Lines | Thms | sorry | axioms |
|---|:---:|---|---:|---:|:---:|---:|
| `AxiomCheck2` | **NOT VERIFIED** | `c02b4161695c2a07` | 6 | 0 | no | 0 |
| `ChyrenLogic/Basic` | root import | `1afd4050dd418bdb` | 127 | 5 | no | 0 |
| `ChyrenLogic/DeSitterExtremal` | root import | `f30450de6d9a04cd` | 62 | 4 | no | 0 |
| `ChyrenLogic/Decoherence` | root import | `9bab0826c0698e5f` | 217 | 14 | no | 0 |
| `ChyrenLogic/Fidelity_Theta_Proof` | root import | `80318182385189d4` | 75 | 5 | no | 0 |
| `ChyrenLogic/HedgehogSoldering` | root import | `46d00434ad8b38bc` | 86 | 3 | no | 0 |
| `ChyrenLogic/HolonomyCasimirCode` | root import | `4b0b453c0f7ef6c7` | 64 | 1 | no | 0 |
| `ChyrenLogic/ITActionClosure` | root import | `baea9b44169cc72e` | 143 | 6 | no | 0 |
| `ChyrenLogic/MuInterpolation` | **NOT VERIFIED** | `457df384eddc112a` | 79 | 2 | no | 0 |
| `ChyrenLogic/MuProjection` | root import | `bb3c9434baff307a` | 255 | 13 | no | 0 |
| `ChyrenLogic/MuSimpleIdentities` | root import | `25b1ad61b7a4dcb7` | 96 | 10 | no | 0 |
| `ChyrenLogic/Ordering` | root import | `a1101c64cf71a0f6` | 40 | 1 | no | 0 |
| `ChyrenLogic/Phase` | root import | `2efc90948b575c63` | 67 | 1 | no | 0 |
| `ChyrenLogic/QeffDimension` | root import | `ecd9b20b9321978f` | 73 | 3 | no | 0 |
| `ChyrenLogic/SOConnectivity` | root import | `035c21591424d4be` | 693 | 47 | no | 0 |
| `ChyrenLogic/SecondOrderTorsionEntropy` | root import | `2937bec588b82ec4` | 56 | 4 | no | 0 |
| `ChyrenLogic/SovereignConfinement` | root import | `06299a0bf68136d5` | 118 | 3 | no | 0 |
| `ChyrenLogic/SovereignRegularity` | root import | `5b1bf0ff5fec654c` | 303 | 9 | no | 0 |
| `ChyrenLogic/SpectralGap` | root import | `26ed08f3f40d59da` | 98 | 2 | no | 0 |
| `ChyrenLogic/Stiefel` | root import | `d0e23fe86cfa5d52` | 91 | 1 | no | 0 |
| `ChyrenLogic/StiefelProjector` | root import | `f37b7ca65719031b` | 62 | 2 | no | 0 |
| `ChyrenLogic/StiefelSpectralGap` | **NOT VERIFIED** | `75fbfe5be16e10cb` | 398 | 21 | no | 1 |
| `ChyrenLogic/T14Axioms` | **NOT VERIFIED** | `c818d732b18d5535` | 10 | 0 | no | 0 |
| `ChyrenLogic/T14Constructor` | **NOT VERIFIED** | `ea229150f7e2f306` | 138 | 5 | no | 0 |
| `ChyrenLogic/TensionProof` | **NOT VERIFIED** | `7ba8a439cb7e6874` | 39 | 3 | no | 0 |
| `ChyrenLogic/ThetaStar` | **NOT VERIFIED** | `a745aa1c8156ae57` | 38 | 2 | no | 0 |
| `ChyrenLogic/Threshold` | root import | `466a2fa23bdbf543` | 33 | 1 | no | 0 |
| `ChyrenLogic/TorsionfulModularHamiltonian` | root import | `1f1c8abe5d540fb9` | 177 | 11 | no | 0 |
| `ChyrenLogic/YangMillsMeters` | **NOT VERIFIED** | `c3bc5c7dc6d59874` | 56 | 5 | no | 0 |
| `ChyrenLogic/YettMillennium` | **NOT VERIFIED** | `95adfaf45869e388` | 422 | 27 | no | 0 |
| `ChyrenLogic/YettParadigm` | root import | `8e959636ae43fc13` | 29 | 10 | no | 0 |
| `ChyrenLogic/_ax_deco` | root import | `2b1ae766aa38d853` | 3 | 0 | no | 0 |
| `ChyrenLogic` | package root | `4b68115be60dba9c` | 114 | 0 | no | 0 |
| `Gods` | **NOT VERIFIED** | `54b017a22dc49abb` | 190 | 25 | no | 0 |
| `Lean4Formalizer_Master` | **NOT VERIFIED** | `4fd7360656930c01` | 54 | 4 | no | 0 |
| `LeanFormalizer_Synthesis` | **NOT VERIFIED** | `08ea150b852f4334` | 46 | 4 | no | 0 |
| `Lean_Chyren__Synthesis_Master` | **NOT VERIFIED** | `c9b95551183dcc42` | 51 | 4 | no | 0 |
| `Main4` | **NOT VERIFIED** | `65376b958555375b` | 7 | 0 | no | 0 |
| `PerfectSO` | **NOT VERIFIED** | `d9ac3e2972f90da6` | 100 | 6 | no | 0 |
| `Q5_Formal_Bridge` | **NOT VERIFIED** | `3ba9f39fb87979a1` | 81 | 2 | no | 3 |
| `YettParadigm` | root import | `0136a226296acc7b` | 73 | 1 | no | 1 |
| `omega-proofs/OmegaProofs` | **NOT VERIFIED** | `fceee39deed05d8f` | 28 | 0 | no | 0 |
| `proofs/BSD_CorrespondenceSketch` | **NOT VERIFIED** | `aa3bc7697335e46f` | 521 | 49 | no | 2 |
| `proofs/Hodge_CorrespondenceSketch` | **NOT VERIFIED** | `c0e58e6cfccf81de` | 283 | 18 | no | 0 |
| `proofs/NavierStokes_CorrespondenceSketch` | **NOT VERIFIED** | `294f30deb0672ba2` | 314 | 21 | no | 1 |
| `proofs/NavierStokes_CorrespondenceSketch_Reduced` | **NOT VERIFIED** | `f5e77b3f84942f16` | 147 | 5 | no | 1 |
| `proofs/P_vs_NP_CorrespondenceSketch` | **NOT VERIFIED** | `bc2fbc8266eb15eb` | 386 | 16 | no | 3 |
| `proofs/Poincare_Perelman_CorrespondenceSketch` | **NOT VERIFIED** | `453bbdcb7e808598` | 299 | 20 | no | 0 |
| `proofs/RiemannHypothesis_CorrespondenceSketch` | **NOT VERIFIED** | `4e4157a740b9ae7b` | 347 | 17 | no | 1 |
| `proofs/RiemannHypothesis_CorrespondenceSketch_Reduced` | **NOT VERIFIED** | `41ef4461a2cfaaf9` | 259 | 9 | no | 1 |
| `proofs/YangMills_CorrespondenceSketch` | **NOT VERIFIED** | `72ac2e8dc699136b` | 502 | 61 | no | 0 |
| `proofs/_AxiomAudit` | **NOT VERIFIED** | `f750ec294eeabd9a` | 34 | 0 | no | 0 |
| `proofs/sovereign_proof` | **NOT VERIFIED** | `b1dc7f44be4dc019` | 41 | 1 | no | 0 |
| `proofs/yang_mills_sovereign` | **NOT VERIFIED** | `99668e6e19d55a2d` | 66 | 1 | no | 0 |
| `standalone_verify/MuProjection` | root import | `20d7b7f694ec36b4` | 174 | 10 | no | 0 |
| `standalone_verify/ax_GenerationIndex` | **NOT VERIFIED** | `fb3e8b1da4f85890` | 129 | 12 | no | 0 |
| `standalone_verify/ax_MuProjection` | **NOT VERIFIED** | `384b1a093c297d44` | 178 | 10 | no | 0 |
| `standalone_verify/ax_PerfectSO` | **NOT VERIFIED** | `a74c29c4af065219` | 102 | 6 | no | 0 |

## GodClaimGraph

- **Path:** `Codebase/l2_verification/god-lean-claim-graph/proofs`
- **Toolchain:** `UNKNOWN`
- **Git HEAD:** `d54924f594ed59404f7b777f97eabc8e8a0312f1`
- **Files on disk:** 22
- **`sorry` in code (comments stripped):** 0
- **`axiom` declarations:** 4  (sorry-free is *not* axiom-free)
- **Warrant:** AUDITED: sorry-free but 15 theorems across 8 modules are VACUOUS (D44). NOT a warrant for any [thm]-grade claim without naming the theorem. Included for completeness, not as evidence.

| Module | Verified by | SHA-256 (first 16) | Lines | Thms | sorry | axioms |
|---|:---:|---|---:|---:|:---:|---:|
| `CartanTrialityGenerations` | ungated | `8c7e77064c8ed8e5` | 79 | 6 | no | 0 |
| `CellularMembrane` | ungated | `92f671e37f779bdc` | 48 | 3 | no | 0 |
| `ChiralGate` | ungated | `b1c2113846b1523b` | 26 | 1 | no | 0 |
| `ChiralHolonomy` | ungated | `39538aeb6614e084` | 60 | 5 | no | 0 |
| `CliffordMaxwell` | ungated | `a2f419c9fb41af7a` | 166 | 3 | no | 0 |
| `CosmicCoincidence` | ungated | `7811aaec5f10cba8` | 81 | 5 | no | 0 |
| `Decoherence` | ungated | `ecdcfc4ff384edd8` | 29 | 1 | no | 0 |
| `FisherInformationClosure` | ungated | `572bd6f903844976` | 73 | 4 | no | 0 |
| `GalacticAcceleration` | ungated | `afebc4a11360ad55` | 166 | 7 | no | 0 |
| `ITT_Definitions` | ungated | `7d076c41afab697f` | 26 | 1 | no | 1 |
| `ITT_Lensing` | ungated | `fee21f3ba8e2e1be` | 32 | 1 | no | 1 |
| `LagrangianScreening` | ungated | `949f51aa25478ffe` | 33 | 2 | no | 0 |
| `LensingConvergence` | ungated | `dab5e52206ad0c3c` | 72 | 6 | no | 0 |
| `MockTheta5th` | ungated | `7363b01b1c6666c2` | 48 | 1 | no | 0 |
| `RamanujanChladniAcoustics` | ungated | `3419b9582c9d2ce5` | 71 | 3 | no | 0 |
| `RamanujanMassHierarchy` | ungated | `36c748b271ce037e` | 94 | 4 | no | 0 |
| `RamanujanMockTheta` | ungated | `36684faddc4ff9d5` | 140 | 8 | no | 0 |
| `RamanujanSatakeHarmonics` | ungated | `6f4653c9363969a8` | 164 | 8 | no | 0 |
| `RamanujanYettMassGap` | ungated | `70893adfd7b96669` | 59 | 2 | no | 0 |
| `RogersRamanujan` | ungated | `c2f4f1966a4d2923` | 74 | 1 | no | 2 |
| `StiefelHolonomy` | ungated | `502f4a65f9713136` | 25 | 1 | no | 0 |
| `TritBorn` | ungated | `13fd2ca6dbedf524` | 37 | 2 | no | 0 |

## Python verification suites

`expected` is the exit code that means the script ran correctly.
`measure_rytt_compression.py` exits **1** while the 25-65% compression claim
is unmet -- that is the script working, not failing.

| Suite | SHA-256 (first 16) | Expected | Exit | Result |
|---|---|:---:|:---:|:---:|
| `Research_and_Data/05_Scripts_and_Tools/verify_hamilgrangian.py` | `f98b8a78d780f741` | 0 | 0 | **AS-EXPECTED** |
| `tools/vault_scripts/verify_physics.py` | `5fd1a54bacc75308` | 0 | 0 | **AS-EXPECTED** |
| `tools/vault_scripts/measure_rytt_compression.py` | `5c5afed883c0f7e8` | 1 | 1 | **AS-EXPECTED** |

## Reproduce

```
python3 tools/vault_scripts/build_deposit_ledger.py --run
```

Without `--run` the suites are hashed but not executed, and every result
reads `NOT-RUN`.

---
#ledger #deposit #verification #information-tension
