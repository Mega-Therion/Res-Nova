import Mathlib
import NavierStokesDomain

/-!
# Fourier representation of the periodic Green and Biot–Savart kernels

The unit torus is represented by `Fin 3 → AddCircle 1`. For a Fourier mode
`k : Fin 3 → ℤ`, the nonzero Laplacian eigenvalue is
`4 * π^2 * ‖k‖²`. This file records the exact Fourier multipliers.

The infinite Fourier series and its pointwise kernel estimates require analytic
convergence and are recorded as explicit predicates. This module does not
silently turn those obligations into Lean theorems.
-/

namespace NavierStokesGreenKernel

open NavierStokesDomain

abbrev FourierIndex := Fin 3 → ℤ

/-- The squared Euclidean frequency of an integer Fourier mode. -/
def frequencySq (k : FourierIndex) : ℝ :=
  ∑ i : Fin 3, (k i : ℝ) ^ 2

/-- Fourier multiplier for the mean-zero Green operator of `-Δ`. -/
noncomputable def greenMultiplier (k : FourierIndex) : ℝ :=
  if frequencySq k = 0 then 0 else (4 * Real.pi ^ 2 * frequencySq k)⁻¹

/-- Fourier multiplier for the periodic Biot–Savart operator
`curl (-Δ)⁻¹` at a nonzero mode. The cross product is left as a named
interface because the repository's vector representation is `Fin 3`-indexed. -/
noncomputable def biotSavartScalarMultiplier (k : FourierIndex) : ℝ :=
  if frequencySq k = 0 then 0 else (2 * Real.pi * Real.sqrt (frequencySq k))⁻¹

/-- Formal Fourier series for the zero-mean Green kernel. This is a coefficient
assignment, not yet a pointwise-convergent function on the torus. -/
noncomputable def greenFourierCoefficient (k : FourierIndex) : ℂ :=
  greenMultiplier k

/-- The zero Fourier coefficient is removed, fixing the Green-kernel constant. -/
theorem greenFourierCoefficient_zero :
    greenFourierCoefficient (fun _ => 0) = 0 := by
  simp [greenFourierCoefficient, greenMultiplier, frequencySq]

/-- The Biot–Savart multiplier has no zero mode. -/
theorem biotSavartScalarMultiplier_zero :
    biotSavartScalarMultiplier (fun _ => 0) = 0 := by
  simp [biotSavartScalarMultiplier, frequencySq]

/-- Analytic obligation for identifying the Fourier series with a periodic Green
function solving `-Δ G = δ₀ - 1` in distributions. -/
abbrev GreenKernelEquation := Prop

/-- Analytic obligation for the local singularity and periodic smooth remainder:
`G(x) = -1/(4π|x|) + smooth remainder` near the origin, with the selected
period-one normalization. -/
abbrev GreenKernelLocalExpansion := Prop

/-- Analytic obligation for the periodic Calderón–Zygmund derivative bounds.
The fields are propositions rather than proofs because the required harmonic
analysis is not present in this module. -/
structure GreenKernelAnalyticObligations
    (equation : Prop) (local_expansion : Prop) : Prop where
  equation_holds : equation
  local_expansion_holds : local_expansion

end NavierStokesGreenKernel
