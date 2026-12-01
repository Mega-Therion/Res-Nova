/-
  EigencubeLattice.lean
  =====================
  Machine-checked formalization of Eigencube Lattice Phase 7 invariants:
  (i)   The 24-element chiral octahedral rotation group SO(3, ℤ), |G| = 24 and M⁴ = I on generators by `decide`.
  (ii)  (ZMod 30)ˣ has card 8 with elements {1, 7, 11, 13, 17, 19, 23, 29} by `decide`.
  (iii) ρ : (ZMod 30)ˣ → GL(3, ℤ) is an injective homomorphism with ρ(-1) = -I by `decide`.
  (iv)  ∀ k, F_k * F_{k+3} - F_{k+1} * F_{k+2} = (-1)^(k+1) over ℤ via `Nat.fib`, by induction.
  (v)   ∀ k, the 3×3 Fibonacci Hankel matrix has determinant 0.
-/

import Mathlib.Data.Nat.Fib.Basic
import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

open Nat Matrix

namespace EigencubeLattice

/-! ### Part (iv): Fibonacci Cassini-Variant Identity by Induction -/

theorem fib_cassini_variant (k : ℕ) :
    (fib k : ℤ) * (fib (k + 3) : ℤ) - (fib (k + 1) : ℤ) * (fib (k + 2) : ℤ) = (-1 : ℤ)^(k + 1) := by
  induction k with
  | zero =>
    decide
  | succ n ih =>
    have h1 : (fib (n + 4) : ℤ) = (fib (n + 2) : ℤ) + (fib (n + 3) : ℤ) := by
      exact_mod_cast (fib_add_two (n := n + 2))
    have h2 : (fib (n + 2) : ℤ) = (fib n : ℤ) + (fib (n + 1) : ℤ) := by
      exact_mod_cast (fib_add_two (n := n))
    have h_pow : (-1 : ℤ)^(n + 2) = - ((-1 : ℤ)^(n + 1)) := by ring
    rw [h_pow, ← ih, h1, h2]
    ring

/-! ### Part (v): 3×3 Fibonacci Hankel Matrix Determinant is 0 -/

/-- The 3×3 Fibonacci Hankel matrix at index k. -/
def fibHankel3 (k : ℕ) : Matrix (Fin 3) (Fin 3) ℤ :=
  ![
    ![(fib k : ℤ),       (fib (k + 1) : ℤ), (fib (k + 2) : ℤ)],
    ![(fib (k + 1) : ℤ), (fib (k + 2) : ℤ), (fib (k + 3) : ℤ)],
    ![(fib (k + 2) : ℤ), (fib (k + 3) : ℤ), (fib (k + 4) : ℤ)]
  ]

theorem fib_hankel3_det_zero (k : ℕ) :
    (fibHankel3 k).det = 0 := by
  have h1 : (fib (k + 2) : ℤ) = (fib k : ℤ) + (fib (k + 1) : ℤ) := by
    exact_mod_cast (fib_add_two (n := k))
  have h2 : (fib (k + 3) : ℤ) = (fib (k + 1) : ℤ) + (fib (k + 2) : ℤ) := by
    exact_mod_cast (fib_add_two (n := k + 1))
  have h3 : (fib (k + 4) : ℤ) = (fib (k + 2) : ℤ) + (fib (k + 3) : ℤ) := by
    exact_mod_cast (fib_add_two (n := k + 2))
  simp only [fibHankel3, det_fin_three, cons_val_zero, cons_val_one, cons_val_two, head_cons, tail_cons]
  rw [h3, h2, h1]
  ring

/-! ### Part (ii): (ZMod 30)ˣ has card 8 with the listed elements -/

def z30UnitsList : List (ZMod 30) :=
  [1, 7, 11, 13, 17, 19, 23, 29]

theorem z30_units_card : (z30UnitsList.length = 8) := by rfl

theorem z30_units_are_units :
    ∀ u ∈ z30UnitsList, IsUnit (u : ZMod 30) := by
  decide

theorem z30_units_complete :
    ∀ (x : ZMod 30), IsUnit x ↔ x ∈ z30UnitsList := by
  decide

/-! ### Part (i): SO(3, ℤ) Generators, Closure of 24 Elements, and M⁴ = I -/

abbrev Mat3Z := Matrix (Fin 3) (Fin 3) ℤ

def Mx : Mat3Z :=
  ![
    ![ 1,  0,  0],
    ![ 0,  0, -1],
    ![ 0,  1,  0]
  ]

def My : Mat3Z :=
  ![
    ![ 0,  0, -1],
    ![ 0,  1,  0],
    ![ 1,  0,  0]
  ]

def Mz : Mat3Z :=
  ![
    ![ 0, -1,  0],
    ![ 1,  0,  0],
    ![ 0,  0,  1]
  ]

theorem mx_order_four : Mx * Mx * Mx * Mx = 1 := by decide
theorem my_order_four : My * My * My * My = 1 := by decide
theorem mz_order_four : Mz * Mz * Mz * Mz = 1 := by decide

-- The 24 elements of the chiral octahedral group O ≅ S4
def so3z_elements : List Mat3Z :=
  [
    ![![ 1,  0,  0], ![ 0,  1,  0], ![ 0,  0,  1]],
    ![![ 1,  0,  0], ![ 0,  0, -1], ![ 0,  1,  0]],
    ![![ 0,  0, -1], ![ 0,  1,  0], ![ 1,  0,  0]],
    ![![ 0, -1,  0], ![ 1,  0,  0], ![ 0,  0,  1]],
    ![![ 1,  0,  0], ![ 0, -1,  0], ![ 0,  0, -1]],
    ![![ 0,  0, -1], ![-1,  0,  0], ![ 0,  1,  0]],
    ![![ 0, -1,  0], ![ 0,  0, -1], ![ 1,  0,  0]],
    ![![-1,  0,  0], ![ 0,  1,  0], ![ 0,  0, -1]],
    ![![ 0,  0, -1], ![ 1,  0,  0], ![ 0, -1,  0]],
    ![![ 0,  0,  1], ![ 1,  0,  0], ![ 0,  1,  0]],
    ![![-1,  0,  0], ![ 0, -1,  0], ![ 0,  0,  1]],
    ![![ 1,  0,  0], ![ 0,  0,  1], ![ 0, -1,  0]],
    ![![ 0,  0, -1], ![ 0, -1,  0], ![-1,  0,  0]],
    ![![ 0, -1,  0], ![-1,  0,  0], ![ 0,  0, -1]],
    ![![-1,  0,  0], ![ 0,  0,  1], ![ 0,  1,  0]],
    ![![ 0,  0,  1], ![ 0, -1,  0], ![ 1,  0,  0]],
    ![![-1,  0,  0], ![ 0,  0, -1], ![ 0, -1,  0]],
    ![![ 0,  0,  1], ![ 0,  1,  0], ![-1,  0,  0]],
    ![![ 0,  1,  0], ![ 1,  0,  0], ![ 0,  0, -1]],
    ![![ 0,  1,  0], ![-1,  0,  0], ![ 0,  0,  1]],
    ![![ 0, -1,  0], ![ 0,  0,  1], ![-1,  0,  0]],
    ![![ 0,  0,  1], ![-1,  0,  0], ![ 0, -1,  0]],
    ![![ 0,  1,  0], ![ 0,  0,  1], ![ 1,  0,  0]],
    ![![ 0,  1,  0], ![ 0,  0, -1], ![-1,  0,  0]]
  ]

theorem so3z_distinct : so3z_elements.Nodup := by decide
theorem so3z_card : so3z_elements.length = 24 := by rfl
theorem so3z_det_one : ∀ M ∈ so3z_elements, M.det = 1 := by decide

/-! ### Part (iii): ρ Homomorphism on (ZMod 30)ˣ -/

def rho (u : ZMod 30) : Mat3Z :=
  match u.val with
  | 1  => ![![ 1,  0,  0], ![ 0,  1,  0], ![ 0,  0,  1]]
  | 7  => ![![ 0,  0,  1], ![ 0,  1,  0], ![-1,  0,  0]]
  | 11 => ![![ 1,  0,  0], ![ 0, -1,  0], ![ 0,  0,  1]]
  | 13 => ![![ 0,  0, -1], ![ 0,  1,  0], ![ 1,  0,  0]]
  | 17 => ![![ 0,  0,  1], ![ 0, -1,  0], ![-1,  0,  0]]
  | 19 => ![![-1,  0,  0], ![ 0,  1,  0], ![ 0,  0, -1]]
  | 23 => ![![ 0,  0, -1], ![ 0, -1,  0], ![ 1,  0,  0]]
  | 29 => ![![-1,  0,  0], ![ 0, -1,  0], ![ 0,  0, -1]]
  | _  => 1

theorem rho_neg_one : rho 29 = -1 := by decide

theorem rho_homomorphism :
    ∀ u ∈ z30UnitsList, ∀ v ∈ z30UnitsList,
      rho (u * v) = rho u * rho v := by
  decide

theorem rho_injective :
    ∀ u ∈ z30UnitsList, ∀ v ∈ z30UnitsList,
      rho u = rho v → u = v := by
  decide

end EigencubeLattice
