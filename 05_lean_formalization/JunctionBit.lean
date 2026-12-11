import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Artanh
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import DeSitterGudermannianBridge
import HorizonScale
import PoincareStep

/-!
# Junction bit: three named slots, and the role of the boundary bit

The junction action is still open. This file names the three slots that
action has to carry, as scalar carriers, and classifies the boundary bit
against the KMS law `a = c H`.

* `ChiralityCarrier` is the scalar carrier of the chirality stress-energy.
  Its `exchange` field is the exchange current with the AeST/matter sector.
  Conservation is the vanishing of that current.
* `LeafBoundary` is the boundary term on a horizon or preferred-foliation
  leaf. Its `datum` is the real value fixed on that leaf.
* A bit is a bulk addend read against a boundary datum and a bulk law.
  Nonzero addend: source. Vanishing addend and a datum the law does not
  fix: constraint. Vanishing addend and a datum the law already fixes:
  redundant.

The common KMS factor `2π` is redundant for the equilibrium. Deleting it
from both temperatures leaves the predicate `a = c H` unchanged. Writing
that factor on one side only, as `a = c H / (2π)`, is a constraint: the
equilibrium does not produce it. The latitude `tanh ψ = 1/(2π)` is the
input `PoincareStep.thermalRapidity`, and against the KMS ratio `1` it is
a constraint. An integer winding `2π n` is a different constraint from
both the KMS ratio and the latitude. That is the Wallstrom peg at this
rung: single-valuedness is extra data on the leaf.

No spacetime component of `T_{μν}^{(s)}` is derived. Madelung's equations
are not in this file. A measured galactic scale is not a theorem here.
The latitude stays the input in `PoincareStep`.
-/

namespace ResNova.JunctionBit

open Classical Real
open ResNova.HorizonScale

noncomputable section

/-- Role of a boundary bit against a bulk law. -/
inductive BitRole
  | source
  | constraint
  | redundant
  deriving DecidableEq

/-- Scalar carrier of the chirality stress-energy.
`energy` is the energy-density slot. `exchange` is the divergence slot. -/
structure ChiralityCarrier where
  energy : ℝ
  exchange : ℝ

/-- Exchange current of a chirality carrier. -/
def exchangeCurrent (T : ChiralityCarrier) : ℝ :=
  T.exchange

/-- Conservation: the exchange current vanishes. -/
def conserved (T : ChiralityCarrier) : Prop :=
  exchangeCurrent T = 0

/-- Boundary term on a horizon or preferred-foliation leaf. -/
structure LeafBoundary where
  datum : ℝ

/-- The real datum fixed by a leaf boundary term. -/
def horizonBoundary (B : LeafBoundary) : ℝ :=
  B.datum

/-- A conserved carrier exists for every energy-density slot. -/
theorem exists_conserved_carrier (e : ℝ) :
    ∃ T : ChiralityCarrier, T.energy = e ∧ conserved T := by
  refine ⟨⟨e, 0⟩, rfl, ?_⟩
  rfl

/-- Classify `(bulkAdd, datum)` against `law`. -/
def bitRole (bulkAdd datum law : ℝ) : BitRole :=
  if bulkAdd ≠ 0 then BitRole.source
  else if datum ≠ law then BitRole.constraint
  else BitRole.redundant

theorem bitRole_source {bulkAdd datum law : ℝ} (h : bulkAdd ≠ 0) :
    bitRole bulkAdd datum law = BitRole.source := by
  unfold bitRole
  rw [if_pos h]

theorem bitRole_constraint {bulkAdd datum law : ℝ}
    (hb : bulkAdd = 0) (hd : datum ≠ law) :
    bitRole bulkAdd datum law = BitRole.constraint := by
  unfold bitRole
  rw [if_neg (fun hne => hne hb), if_pos hd]

theorem bitRole_redundant {bulkAdd datum law : ℝ}
    (hb : bulkAdd = 0) (hd : datum = law) :
    bitRole bulkAdd datum law = BitRole.redundant := by
  unfold bitRole
  rw [if_neg (fun hne => hne hb), if_neg (fun hne => hne hd)]

theorem bitRole_trichotomy (bulkAdd datum law : ℝ) :
    (bitRole bulkAdd datum law = BitRole.source ∧ bulkAdd ≠ 0) ∨
      (bitRole bulkAdd datum law = BitRole.constraint ∧ bulkAdd = 0 ∧ datum ≠ law) ∨
        (bitRole bulkAdd datum law = BitRole.redundant ∧ bulkAdd = 0 ∧ datum = law) := by
  by_cases hb : bulkAdd = 0
  · by_cases hd : datum = law
    · exact Or.inr (Or.inr ⟨bitRole_redundant hb hd, hb, hd⟩)
    · exact Or.inr (Or.inl ⟨bitRole_constraint hb hd, hb, hd⟩)
  · exact Or.inl ⟨bitRole_source hb, hb⟩

/-- Unruh temperature with the common KMS factor deleted. -/
def strippedUnruh (hbar a c kB : ℝ) : ℝ :=
  (hbar * a) / (c * kB)

/-- Gibbons–Hawking temperature with the common KMS factor deleted. -/
def strippedGH (hbar H kB : ℝ) : ℝ :=
  (hbar * H) / kB

theorem unruh_eq_stripped_over_two_pi (hbar a c kB : ℝ) :
    unruh_temp hbar a c kB = strippedUnruh hbar a c kB / (2 * Real.pi) := by
  unfold unruh_temp strippedUnruh
  rw [div_div]
  exact congrArg (fun d => (hbar * a) / d) (by ring)

theorem gh_eq_stripped_over_two_pi (hbar H kB : ℝ) :
    gibbons_hawking_temp hbar H kB = strippedGH hbar H kB / (2 * Real.pi) := by
  unfold gibbons_hawking_temp strippedGH
  rw [div_div]
  exact congrArg (fun d => (hbar * H) / d) (by ring)

/-- A nonzero common factor does not change the zero set of a residual. -/
theorem common_factor_same_zero_set {θ u g : ℝ} (hθ : θ ≠ 0) :
    θ * u - θ * g = 0 ↔ u - g = 0 := by
  constructor
  · intro h
    have hmul : θ * (u - g) = 0 := by
      rw [mul_sub]
      exact h
    exact (mul_eq_zero.mp hmul).resolve_left hθ
  · intro h
    rw [← mul_sub, h, mul_zero]

/-- Stripped temperatures agree exactly at the KMS acceleration. -/
theorem stripped_equilibrium (hbar a c H kB : ℝ)
    (h_hbar : hbar ≠ 0) (h_c : c ≠ 0) (h_kB : kB ≠ 0) :
    strippedUnruh hbar a c kB = strippedGH hbar H kB ↔ a = c * H := by
  unfold strippedUnruh strippedGH
  constructor
  · intro h
    have hden : c * kB ≠ 0 := mul_ne_zero h_c h_kB
    have h1 : hbar * a = (hbar * H) / kB * (c * kB) := by
      have hmul := congrArg (fun t => t * (c * kB)) h
      simpa [div_mul_cancel₀ (hbar * a) hden] using hmul
    have h2 : (hbar * H) / kB * (c * kB) = hbar * (c * H) := by
      field_simp [h_kB]
    rw [h2] at h1
    exact mul_left_cancel₀ h_hbar h1
  · intro h
    rw [h]
    field_simp [h_c, h_kB]

/-- Deleting the common `2π` leaves the KMS equilibrium predicate unchanged. -/
theorem two_pi_common_factor_preserves_kms (hbar a c H kB : ℝ)
    (h_hbar : hbar > 0) (h_kB : kB > 0) (h_c : c > 0) (h_pi : Real.pi > 0) :
    unruh_temp hbar a c kB = gibbons_hawking_temp hbar H kB ↔
      strippedUnruh hbar a c kB = strippedGH hbar H kB := by
  exact
    (kms_cancellation_equilibrium hbar a c H kB h_hbar h_kB h_c h_pi).trans
      (stripped_equilibrium hbar a c H kB (ne_of_gt h_hbar) (ne_of_gt h_c)
        (ne_of_gt h_kB)).symm

/-- The shared KMS factor repeats the law `a = c H`, so that bit is redundant. -/
theorem kms_common_factor_is_redundant (c H : ℝ) :
    bitRole 0 (c * H) (c * H) = BitRole.redundant :=
  bitRole_redundant rfl rfl

/-- The one-sided divisor `c H / (2π)` is data the KMS law does not fix. -/
theorem one_sided_divisor_is_constraint {c H : ℝ} (hc : 0 < c) (hH : 0 < H) :
    bitRole 0 ((c * H) / (2 * Real.pi)) (c * H) = BitRole.constraint := by
  refine bitRole_constraint rfl ?_
  intro h
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hpos : 0 < c * H := mul_pos hc hH
  have h2 : (2 : ℝ) * Real.pi ≠ 0 := by positivity
  rw [div_eq_iff h2] at h
  have hdiff : c * H * (2 * Real.pi) - c * H = 0 := by linarith
  have hfac : c * H * (2 * Real.pi - 1) = c * H * (2 * Real.pi) - c * H := by ring
  have hzero : c * H * (2 * Real.pi - 1) = 0 := by rw [hfac, hdiff]
  have hsep : (2 : ℝ) * Real.pi - 1 ≠ 0 := by linarith
  exact hpos.ne' ((mul_eq_zero.mp hzero).resolve_right hsep)

/-- The circle latitude is the input rapidity, not a KMS output. -/
theorem latitude_is_input :
    tanh PoincareStep.thermalRapidity = (1 : ℝ) / (2 * Real.pi) := by
  simpa [PoincareStep.thermalRapidity] using
    tanh_artanh DeSitterGudermannianBridge.two_pi_latitude_mem_Ioo

/-- Against the KMS ratio `1`, the circle latitude is a constraint. -/
theorem circle_latitude_is_constraint :
    bitRole 0 ((1 : ℝ) / (2 * Real.pi)) 1 = BitRole.constraint := by
  refine bitRole_constraint rfl ?_
  intro h
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  rw [div_eq_iff (by positivity : (2 : ℝ) * Real.pi ≠ 0)] at h
  nlinarith

theorem circle_input_is_constraint :
    bitRole 0 (tanh PoincareStep.thermalRapidity) 1 = BitRole.constraint := by
  rw [latitude_is_input]
  exact circle_latitude_is_constraint

/-- Integer winding is a different real number from the KMS ratio `1`. -/
theorem wallstrom_peg_is_constraint (n : ℤ) :
    bitRole 0 ((2 : ℝ) * Real.pi * n) 1 = BitRole.constraint := by
  refine bitRole_constraint rfl ?_
  intro h
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  rcases lt_trichotomy n 0 with hn | hn | hn
  · have hnR : (n : ℝ) < 0 := by exact_mod_cast hn
    have hneg : (2 : ℝ) * Real.pi * n < 0 :=
      mul_neg_of_pos_of_neg (by linarith : (0 : ℝ) < 2 * Real.pi) hnR
    linarith
  · rw [hn] at h
    simp at h
  · have h1 : (1 : ℤ) ≤ n := Int.add_one_le_of_lt hn
    have h1R : (1 : ℝ) ≤ n := by exact_mod_cast h1
    have hbase : (6 : ℝ) < 2 * Real.pi := by linarith
    have hmul : (2 : ℝ) * Real.pi * 1 ≤ 2 * Real.pi * n :=
      mul_le_mul_of_nonneg_left h1R (by linarith : (0 : ℝ) ≤ 2 * Real.pi)
    linarith

/-- The latitude and an integer winding are different constraints. -/
theorem latitude_ne_winding (n : ℤ) :
    (1 : ℝ) / (2 * Real.pi) ≠ (2 : ℝ) * Real.pi * n := by
  intro h
  have hpi : (3 : ℝ) < Real.pi := pi_gt_three
  have hsmall : (1 : ℝ) / (2 * Real.pi) < 1 := by
    rw [div_lt_one (by positivity : (0 : ℝ) < 2 * Real.pi)]
    linarith
  rcases lt_trichotomy n 0 with hn | hn | hn
  · have hnR : (n : ℝ) < 0 := by exact_mod_cast hn
    have hneg : (2 : ℝ) * Real.pi * n < 0 :=
      mul_neg_of_pos_of_neg (by linarith : (0 : ℝ) < 2 * Real.pi) hnR
    have hpos : 0 < (1 : ℝ) / (2 * Real.pi) := by positivity
    linarith
  · rw [hn] at h
    simp at h
  · have h1 : (1 : ℤ) ≤ n := Int.add_one_le_of_lt hn
    have h1R : (1 : ℝ) ≤ n := by exact_mod_cast h1
    have hbase : (6 : ℝ) < 2 * Real.pi := by linarith
    have hmul : (2 : ℝ) * Real.pi * 1 ≤ 2 * Real.pi * n :=
      mul_le_mul_of_nonneg_left h1R (by linarith : (0 : ℝ) ≤ 2 * Real.pi)
    linarith

/-- The junction classification at this rung.
The common KMS factor is redundant. The one-sided divisor, the latitude,
and every integer winding are constraints. The latitude is not a winding. -/
theorem junction_bit_roles {c H : ℝ} (hc : 0 < c) (hH : 0 < H) (n : ℤ)
    (hbar a kB : ℝ) (h_hbar : hbar > 0) (h_kB : kB > 0) (h_pi : Real.pi > 0) :
    (unruh_temp hbar a c kB = gibbons_hawking_temp hbar H kB ↔
        strippedUnruh hbar a c kB = strippedGH hbar H kB) ∧
      bitRole 0 (c * H) (c * H) = BitRole.redundant ∧
        bitRole 0 ((c * H) / (2 * Real.pi)) (c * H) = BitRole.constraint ∧
          bitRole 0 (tanh PoincareStep.thermalRapidity) 1 = BitRole.constraint ∧
            bitRole 0 ((2 : ℝ) * Real.pi * n) 1 = BitRole.constraint ∧
              (1 : ℝ) / (2 * Real.pi) ≠ (2 : ℝ) * Real.pi * n :=
  ⟨two_pi_common_factor_preserves_kms hbar a c H kB h_hbar h_kB hc h_pi,
    kms_common_factor_is_redundant c H,
    one_sided_divisor_is_constraint hc hH,
    circle_input_is_constraint,
    wallstrom_peg_is_constraint n,
    latitude_ne_winding n⟩

end

end ResNova.JunctionBit
