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
    `BSD_Complete, `Hodge_Complete, `NavierStokes_Complete, `NavierStokes_Reduced, `Poincare_Perelman,
    `P_vs_NP_Complete, `RiemannHypothesis_Complete, `RiemannHypothesis_Reduced,
    `YangMills_Complete
  ]

require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git"

@[default_target]
lean_exe «chyren_logic» where
  root := `Main
