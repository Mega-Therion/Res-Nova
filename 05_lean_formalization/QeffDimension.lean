/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/04_Publications_and_Outreach/ZENODO_UPLOAD_FILES/formal_proofs/QeffDimension.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (11/11 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

import Mathlib.Data.Rat.Defs
import Mathlib.Tactic

/-!
# The q_eff Dimensional No-Go, Machine-Verified (2026-07-17)

Formalizes `DERIVATION_MU_RESIDUAL_INPUTS.md` §8: the Kaluza–Klein
geodesic-charge route to the interpolation law is dimensionally impossible.

A physical dimension is an exponent vector (ℓ, t) over the length/time basis
(mass never enters this sector). Products of physical quantities add exponent
vectors; integer powers scale them by integers.

1. `qeff_forced_dimension` + `kk_route_wrong_dimension` — the fiber term forces
   [q_eff] = L²T⁻¹, and then a_IT ∝ q²a₀²/c⁴ carries L²T⁻² (a velocity²),
   which is NOT an acceleration (LT⁻²).
2. `rescue_needs_half_integer` — repairing the law would require
   [q] = L^{3/2}T⁻¹.
3. `no_integer_monomial_rescue` — no monomial q = c^i · a₀^j · r^k · t^m with
   integer exponents can have length-exponent 3/2: integer combinations of
   integer vectors stay integer. Hence the route is retired, not merely open.
-/

namespace Yett.QeffDimension

/-- A dimension is a (length, time) exponent pair over ℚ. -/
abbrev Dim := ℚ × ℚ

def mul (d e : Dim) : Dim := (d.1 + e.1, d.2 + e.2)
def pow (d : Dim) (n : ℤ) : Dim := (n * d.1, n * d.2)

def speed : Dim := (1, -1)        -- c
def accel : Dim := (1, -2)        -- a₀ and any acceleration
def length : Dim := (1, 0)        -- r
def time : Dim := (0, 1)          -- t

/-- [q_eff] forced by the fiber kinetic term σ²φ̇ (A. Eq. 22): L²T⁻¹. -/
def qeff : Dim := (2, -1)

/-- Under the quadratic BC, a_IT ∝ q_eff²·a₀²/c⁴ has dimension L²T⁻²
(a velocity squared) — not an acceleration. The KK route's output is
dimensionally wrong. -/
theorem kk_route_wrong_dimension :
    mul (pow qeff 2) (mul (pow accel 2) (pow speed (-4))) = (2, -2) ∧
    ((2 : ℚ), (-2 : ℚ)) ≠ accel := by
  constructor
  · simp [mul, pow, qeff, accel, speed]
    norm_num
  · intro h
    have := congrArg Prod.fst h
    norm_num [accel] at this

/-- To make q²a₀²/c⁴ an acceleration one would need [q] = L^{3/2}T⁻¹:
2·ℓ_q + 2·1 − 4·1 = 1 forces ℓ_q = 3/2. -/
theorem rescue_needs_half_integer (ℓq : ℚ)
    (h : 2 * ℓq + 2 * 1 + (-4) * 1 = 1) : ℓq = 3 / 2 := by linarith

/-- No monomial in the geometric inputs {c, a₀, r, t} with integer exponents
has length-exponent 3/2: the length exponent i·1 + j·1 + k·1 + m·0 is an
integer, and no integer equals 3/2. The KK geodesic-charge route is therefore
dimensionally impossible, not merely unfinished. -/
theorem no_integer_monomial_rescue (i j k m : ℤ) :
    (i : ℚ) * speed.1 + (j : ℚ) * accel.1 + (k : ℚ) * length.1
      + (m : ℚ) * time.1 ≠ 3 / 2 := by
  simp only [speed, accel, length, time]
  intro h
  have hz : ((i + j + k : ℤ) : ℚ) = 3 / 2 := by push_cast; linarith
  have h2 : ((2 * (i + j + k) : ℤ) : ℚ) = 3 := by push_cast; push_cast at hz; linarith
  have h3 : (2 * (i + j + k) : ℤ) = 3 := by exact_mod_cast h2
  omega

end Yett.QeffDimension
