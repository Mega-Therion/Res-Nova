import Lake
open Lake DSL

package «ChyrenLogic» where
  -- Settings applied to both it and its dependencies
  leanOptions := #[
    ⟨`pp.unicode.fun, true⟩ -- [pretty printer] [unicode] [functions]
  ]

lean_lib «ChyrenLogic» where
  -- add library configuration options here

-- The Millennium proof corpus. Wired into the build target so `lake build`
-- actually type-checks these files (previously they lived in proofs/ and were
-- imported by nothing, so the kernel never saw them). `sorry` yields a warning,
-- not an error, so a file builds even with open goals — `lake build` succeeding
-- means "type-checks"; the genuine truth signal is the audit: a discharged proof
-- is one with no `sorry` AND no bucket-B axiom.
@[default_target]
lean_lib «Proofs» where
  srcDir := "proofs"
  roots := #[
    `BernoulliLegendreShell, `BSD_CorrespondenceSketch, `ChiralRepetitionCode, `EuclidWeakLensingTheory,
    `Hodge_CorrespondenceSketch, `ITT_Definitions, `ITT_Lensing,
    `NavierStokes_CorrespondenceSketch, `NavierStokes_CorrespondenceSketch_Reduced,
    `NavierStokes_EnstrophyDynamics, `Poincare_Perelman_CorrespondenceSketch,
    `P_vs_NP_CorrespondenceSketch, `RiemannHypothesis_CorrespondenceSketch,
    `RiemannHypothesis_CorrespondenceSketch_Reduced, `UnifiedInvariants, `YangMills_CorrespondenceSketch,
    `AqualDispersionLandmarks, `TriScaleDynamicalFractal, `QuartetHypercomplexOperators
  ]

-- PerfectSO: dim SO(2^p) = Euclid perfect-number form (added, isolated target)
@[default_target]
lean_lib «PerfectSO» where

-- SON_Casimir: dim SO(N) and Casimir eigenvalues (added, isolated target)
@[default_target]
lean_lib «SON_Casimir» where

-- EigencubeLattice: Phase 7 formal invariants
@[default_target]
lean_lib «EigencubeLattice» where

-- ShadowLadderStreams: algorithm (coalgebra) → digit stream (final coalgebra) → real
@[default_target]
lean_lib «ShadowLadderStreams» where


require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git"

-- NOTE: the `chyren_logic` executable target was removed 2026-08-18. It declared
-- `root := `Main`, but `Main.lean` has never existed in this directory, so every
-- `lake build` failed on it and masked the real proof status. This is a proof
-- corpus; it has no executable. (`Main4.lean` is not this root — it imports the
-- separate `Q5.*` modules.) Re-add only alongside an actual `Main.lean`.
