import Lake
open Lake DSL

package gods where
  leanOptions := #[⟨`autoImplicit, false⟩]

-- Intentionally mathlib-free. All 24 obligations in Gods.lean are decided
-- numerically over ℕ (decide/omega/simp/rfl), keeping `lake build` under a
-- few seconds with zero external dependencies. Re-add the mathlib require
-- here only when a future obligation genuinely needs it.

@[default_target]
lean_lib Gods where
  roots := #[`Gods]
