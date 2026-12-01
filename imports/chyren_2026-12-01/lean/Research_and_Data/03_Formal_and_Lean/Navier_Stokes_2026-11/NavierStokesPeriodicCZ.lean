import Mathlib
import NavierStokesBiotSavart

/-!
# Periodic Calderón–Zygmund specification interface

This file records the estimates required to turn the periodic Biot–Savart
multiplier into a singular-integral theorem. It does not prove those estimates.
The propositions are parameters of a structure, so downstream code cannot use
them without supplying explicit analytic proofs or an explicitly imported
instance.
-/

namespace NavierStokesPeriodicCZ

open NavierStokesBiotSavart NavierStokesDomain

/-- A named size estimate for a periodic kernel away from the diagonal. -/
abbrev KernelSizeBound (K : PeriodicBiotSavartKernel) := Prop

/-- A named smoothness estimate for a periodic kernel away from the diagonal. -/
abbrev KernelSmoothnessBound (K : PeriodicBiotSavartKernel) := Prop

/-- Cancellation of the periodic kernel against constants. -/
abbrev KernelCancellation (K : PeriodicBiotSavartKernel) := Prop

/-- Boundedness of the associated operator on a selected `Lᵖ` scale. -/
abbrev LpBound (K : PeriodicBiotSavartKernel) := Prop

/-- The analytic package needed for a periodic Calderón–Zygmund theorem. -/
structure PeriodicCZObligations
    (K : PeriodicBiotSavartKernel)
    (size_bound smoothness_bound cancellation lp_bound : Prop) : Prop where
  size_bound_holds : size_bound
  smoothness_bound_holds : smoothness_bound
  cancellation_holds : cancellation
  lp_bound_holds : lp_bound

end NavierStokesPeriodicCZ
