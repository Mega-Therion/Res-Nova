import Mathlib.RingTheory.MvPowerSeries.Basic
import Mathlib.RingTheory.MvPowerSeries.Equiv
import Mathlib.RingTheory.MvPowerSeries.Order
import Mathlib.RingTheory.MvPowerSeries.NoZeroDivisors
import Mathlib.RingTheory.MvPowerSeries.Trunc
import Mathlib.RingTheory.PowerSeries.Basic
import Mathlib.RingTheory.PowerSeries.Order
import Mathlib.Algebra.Field.ZMod
import Mathlib.Data.Finsupp.Fin
import Mathlib.Data.Finsupp.Weight
import Mathlib.Data.Finsupp.Single

/-!
# Cellular automaton carrier — the `ZMod 3⟦X,Y⟧` candidate construction [P]

Follow-up rung to BLK-1930 (balanced arithmetic). The carrier-candidate
analysis (`docs/CARRIER_CANDIDATE_ANALYSIS_2026-12-04.md`) identified discrete
local-rule systems — lattice configurations over a finite `Z/3` alphabet — as
the class the `k[[X]]` slot map most naturally selects. This module formalizes
the *candidate construction itself*: a two-dimensional `(space × time)`
lattice of `ZMod 3` cells is **definitionally** a bivariate power series ring,
and `MvPowerSeries.finSuccEquiv` splits it as an iterated series — formal
power series in *space* whose coefficients are formal power series in *time*.

Slot map — every entry below is a proved fact `[P]`; the *identification*
with any named physical or computational system stays `[I]`/`[O]`:

| candidate slot                  | `MvPowerSeries (Fin 2) (ZMod 3)`            |
|---------------------------------|--------------------------------------------|
| lattice cell `(i, j)`           | `coeff (single 0 i + single 1 j)`          |
| CA trajectory (time → space)    | `trajSeries`, injective encoding           |
| generation-`j` profile          | `genProfile`, recovers `T j` exactly       |
| resolution → boundary column    | `boundaryColumn : _ →+* MvPowerSeries (Fin 1) _` |
| resolution → initial condition  | `initialProfile : _ →+* (ZMod 3)⟦X⟧` — lands in the BLK-1930 template ring |
| station (total degree)          | `MvPowerSeries.order`, `order_mul` additive |
| tropical min-law                | `min_order_le_add`, `order_add_of_order_ne` |
| bounded counter / finite window | `truncTotal n`, faithful below degree `n`  |

Non-claims `[O]`: that any physical system IS this carrier; any CA update
rule or dynamics (bookkeeping only — time is a lattice coordinate, not
physical time); the `μ₁₂`-grading; `τ` closed form; whether the charge-ring /
amplitude-series reading (Block BLK-2022) supersedes this state-space reading.
-/

namespace CellularAutomatonCarrier

open MvPowerSeries PowerSeries Finsupp
open scoped PowerSeries

set_option linter.unusedSectionVars false

/-- Two-dimensional `(space × time)` lattice configurations over `𝔽₃`.
Index `0 : Fin 2` is space, index `1 : Fin 2` is time. -/
abbrev LatticeConf := MvPowerSeries (Fin 2) (ZMod 3)

/-- Inner (time-direction) series ring. -/
abbrev TimeSeries := MvPowerSeries (Fin 1) (ZMod 3)

/-- One-dimensional three-state CA trajectories: generation `j` ↦ spatial
profile `ℕ → ZMod 3`. -/
abbrev Trajectory := ℕ → ℕ → ZMod 3

/-- The cell value at space `i`, time `j`. -/
noncomputable def cell (f : LatticeConf) (i j : ℕ) : ZMod 3 :=
  MvPowerSeries.coeff (Finsupp.single (0 : Fin 2) i + Finsupp.single (1 : Fin 2) j) f

/-- The spatial profile at generation `j`. -/
noncomputable def genProfile (f : LatticeConf) (j : ℕ) : ℕ → ZMod 3 := fun i => cell f i j

/-- A `ℕ`-indexed `ZMod 3` profile as a `Fin 1`-series: coefficient `j` is
`s j`. -/
def timeSeries (s : ℕ → ZMod 3) : TimeSeries := fun d => s (d 0)

/-- A trajectory as an iterated series: outer variable = space, inner
variable = time. -/
def trajIter (T : Trajectory) : PowerSeries TimeSeries :=
  PowerSeries.mk fun i => timeSeries fun j => T j i

/-- A trajectory as a lattice configuration via `finSuccEquiv`. -/
noncomputable def trajSeries (T : Trajectory) : LatticeConf :=
  (MvPowerSeries.finSuccEquiv (R := ZMod 3) (n := 1)).symm (trajIter T)

/-! ## Exponent bookkeeping -/

/-- `cons` on `Fin 2` exponents splits as space-single plus time-single. -/
theorem cons_eq_single_add (i j : ℕ) :
    Finsupp.cons i (Finsupp.single (0 : Fin 1) j) =
      Finsupp.single (0 : Fin 2) i + Finsupp.single (1 : Fin 2) j := by
  ext a
  induction a using Fin.cases with
  | zero =>
      simp [Finsupp.cons_zero, Finsupp.single_eq_same, Finsupp.single_eq_of_ne,
        Finsupp.add_apply]
  | succ b =>
      have hb : b = 0 := Fin.eq_zero b
      subst hb
      rw [Finsupp.cons_succ, Fin.succ_zero_eq_one']
      simp [Finsupp.single_eq_same, Finsupp.single_eq_of_ne,
        Finsupp.add_apply]

/-- Coefficient of a time series at exponent `single 0 j` is `s j`. -/
theorem coeff_timeSeries (s : ℕ → ZMod 3) (j : ℕ) :
    MvPowerSeries.coeff (Finsupp.single (0 : Fin 1) j) (timeSeries s) = s j := by
  rw [MvPowerSeries.coeff_apply]
  show s ((Finsupp.single (0 : Fin 1) j) 0) = s j
  rw [Finsupp.single_eq_same]

/-- Coefficient of a time series at the zero exponent is `s 0`. -/
theorem coeff_timeSeries_zero (s : ℕ → ZMod 3) :
    MvPowerSeries.coeff (0 : Fin 1 →₀ ℕ) (timeSeries s) = s 0 := by
  rw [MvPowerSeries.coeff_apply]
  show s ((0 : Fin 1 →₀ ℕ) (0 : Fin 1)) = s 0
  rw [Finsupp.zero_apply]

/-! ## The trajectory embedding -/

/-- **Cell extraction.** The coefficient of `trajSeries T` at `(i, j)` is
`T j i`: every lattice cell of the encoding reads back the trajectory. [P] -/
theorem coeff_trajSeries (T : Trajectory) (i j : ℕ) :
    cell (trajSeries T) i j = T j i := by
  unfold cell trajSeries
  have h := MvPowerSeries.coeff_coeff_finSuccEquiv
    (R := ZMod 3) (n := 1)
    ((MvPowerSeries.finSuccEquiv (R := ZMod 3) (n := 1)).symm (trajIter T))
    (k := i) (x := Finsupp.single (0 : Fin 1) j)
  rw [AlgEquiv.apply_symm_apply] at h
  rw [cons_eq_single_add i j] at h
  rw [← h]
  show MvPowerSeries.coeff (Finsupp.single (0 : Fin 1) j)
      (PowerSeries.coeff i (PowerSeries.mk fun i => timeSeries fun j => T j i)) = T j i
  rw [PowerSeries.coeff_mk]
  show MvPowerSeries.coeff (Finsupp.single (0 : Fin 1) j)
      (timeSeries fun j => T j i) = T j i
  rw [coeff_timeSeries]

/-- **Every generation is recoverable.** The generation-`j` profile of the
encoded trajectory is exactly `T j`. [P] -/
theorem genProfile_trajSeries (T : Trajectory) (j : ℕ) :
    genProfile (trajSeries T) j = T j := by
  funext i
  exact coeff_trajSeries T i j

/-- **Faithful encoding.** Distinct trajectories give distinct lattice
configurations. [P] -/
theorem trajSeries_injective : Function.Injective trajSeries := by
  intro T S h
  funext j i
  calc T j i = cell (trajSeries T) i j := (coeff_trajSeries T i j).symm
    _ = cell (trajSeries S) i j := by rw [h]
    _ = S j i := coeff_trajSeries S i j

/-! ## Resolution maps -/

/-- **Boundary-column resolution.** Restriction to the space-`0` column,
packaged as a ring homomorphism onto the inner time-series ring: the
coefficient of outer degree `k` is the time series at space `k`, and
`constantCoeff` keeps only space `0`. [P] -/
noncomputable def boundaryColumn : LatticeConf →+* TimeSeries :=
  PowerSeries.constantCoeff.comp (MvPowerSeries.finSuccEquiv (R := ZMod 3) (n := 1)).toRingHom

/-- On trajectories, boundary-column resolution reads the space-`0` column
across all generations. [P] -/
theorem boundaryColumn_trajSeries (T : Trajectory) :
    boundaryColumn (trajSeries T) = timeSeries fun j => T j 0 := by
  have hE : (MvPowerSeries.finSuccEquiv (R := ZMod 3) (n := 1)) (trajSeries T)
      = trajIter T := by
    rw [trajSeries]; exact AlgEquiv.apply_symm_apply _ _
  show PowerSeries.constantCoeff
      ((MvPowerSeries.finSuccEquiv (R := ZMod 3) (n := 1)) (trajSeries T)) = _
  rw [hE]
  unfold trajIter
  rw [← PowerSeries.coeff_zero_eq_constantCoeff_apply, PowerSeries.coeff_mk]

/-- **Initial-condition resolution.** Apply the inner `constantCoeff`
coefficientwise to the outer series: the result is a univariate
`(ZMod 3)⟦X⟧` — the BLK-1930 template ring itself — whose coefficient at
space `i` is the generation-`0` cell `(i, 0)`. [P] -/
noncomputable def initialProfile : LatticeConf →+* PowerSeries (ZMod 3) :=
  (PowerSeries.map MvPowerSeries.constantCoeff).comp
    (MvPowerSeries.finSuccEquiv (R := ZMod 3) (n := 1)).toRingHom

/-- On trajectories, initial-condition resolution recovers the generation-`0`
spatial profile as an element of `(ZMod 3)⟦X⟧`. [P] -/
theorem initialProfile_trajSeries (T : Trajectory) :
    initialProfile (trajSeries T) = PowerSeries.mk fun i => T 0 i := by
  apply PowerSeries.ext
  intro n
  have hE : (MvPowerSeries.finSuccEquiv (R := ZMod 3) (n := 1)) (trajSeries T)
      = trajIter T := by
    rw [trajSeries]; exact AlgEquiv.apply_symm_apply _ _
  show PowerSeries.coeff n ((PowerSeries.map MvPowerSeries.constantCoeff)
      ((MvPowerSeries.finSuccEquiv (R := ZMod 3) (n := 1)) (trajSeries T))) = _
  rw [hE]
  unfold trajIter
  rw [PowerSeries.coeff_map, PowerSeries.coeff_mk, PowerSeries.coeff_mk]
  show MvPowerSeries.constantCoeff (timeSeries fun j => T j n) = T 0 n
  rw [← MvPowerSeries.coeff_zero_eq_constantCoeff_apply, coeff_timeSeries_zero]

/-! ## Order: the station slot on the lattice -/

/-- **Stations add under composition.** Total-degree order is additive on
the lattice ring: `ZMod 3` is a field, so `MvPowerSeries (Fin 2) (ZMod 3)`
has no zero divisors and `order_mul` is an equality. [P] -/
theorem lattice_order_mul (f g : LatticeConf) :
    (f * g).order = f.order + g.order := by
  haveI : Fact (Nat.Prime 3) := ⟨by decide⟩
  exact MvPowerSeries.order_mul f g

/-- **Tropical min-law on addition.** The order of a sum is bounded below by
the minimum of the orders — interference on the lattice obeys the tropical
law, exactly as on the univariate template. [P] -/
theorem lattice_min_order_le_add (f g : LatticeConf) :
    min f.order g.order ≤ (f + g).order :=
  MvPowerSeries.min_order_le_add

/-- When the orders differ, the sum's order is the minimum exactly. [P] -/
theorem lattice_order_add_of_order_ne (f g : LatticeConf)
    (h : f.order ≠ g.order) : (f + g).order = min f.order g.order :=
  MvPowerSeries.order_add_of_order_ne h

/-- A nonzero cell at `(i, j)` bounds the total-degree order: the first
nonzero cell sits at causal depth `≤ i + j`. [P] -/
theorem order_le_of_cell_ne_zero {f : LatticeConf} {i j : ℕ}
    (h : cell f i j ≠ 0) : f.order ≤ ((i + j : ℕ) : ℕ∞) := by
  have hd : (Finsupp.single (0 : Fin 2) i + Finsupp.single (1 : Fin 2) j).degree = i + j := by
    rw [Finsupp.degree_eq_sum, Fin.sum_univ_two]
    simp [Finsupp.add_apply, Finsupp.single_eq_same, Finsupp.single_eq_of_ne]
  have hle := MvPowerSeries.order_le h
  rw [hd] at hle
  exact hle

/-- The zero configuration sits at infinite station. [P] -/
theorem lattice_order_eq_top (f : LatticeConf) : f.order = ⊤ ↔ f = 0 :=
  MvPowerSeries.order_eq_top_iff

/-! ## Bounded counter: the finite space-time window -/

/-- **Truncation is faithful below the cutoff.** The total-degree truncation
of a lattice configuration agrees with it on every exponent of degree `< n`.
This is the bounded-counter slot: finite-horizon observability with an exact
information-loss floor at total degree `n`. [P] -/
theorem truncTotal_coeff_eq (f : LatticeConf) {d : Fin 2 →₀ ℕ} {n : ℕ}
    (h : d.degree < n) :
    MvPolynomial.coeff d (f.truncTotal n) = MvPowerSeries.coeff d f :=
  MvPowerSeries.coeff_truncTotal _ h

/-- Above the cutoff the truncation vanishes. [P] -/
theorem truncTotal_coeff_eq_zero (f : LatticeConf) {d : Fin 2 →₀ ℕ} {n : ℕ}
    (h : n ≤ d.degree) :
    MvPolynomial.coeff d (f.truncTotal n) = 0 :=
  MvPowerSeries.coeff_truncTotal_eq_zero _ h

/-- **Finite-window determinacy.** Two lattice configurations agreeing on all
exponents of total degree `< n` have identical truncations — the window
`{i + j < n}` is a complete finite observation up to degree `n`. [P] -/
theorem truncTotal_eq_of_forall_degree_lt {f g : LatticeConf} {n : ℕ}
    (h : ∀ d : Fin 2 →₀ ℕ, d.degree < n →
      MvPowerSeries.coeff d f = MvPowerSeries.coeff d g) :
    f.truncTotal n = g.truncTotal n := by
  apply MvPolynomial.ext
  intro d
  by_cases hd : d.degree < n
  · rw [truncTotal_coeff_eq _ hd, truncTotal_coeff_eq _ hd, h d hd]
  · rw [truncTotal_coeff_eq_zero _ (not_lt.mp hd),
      truncTotal_coeff_eq_zero _ (not_lt.mp hd)]

#print axioms cons_eq_single_add
#print axioms coeff_timeSeries
#print axioms coeff_timeSeries_zero
#print axioms coeff_trajSeries
#print axioms genProfile_trajSeries
#print axioms trajSeries_injective
#print axioms boundaryColumn_trajSeries
#print axioms initialProfile_trajSeries
#print axioms lattice_order_mul
#print axioms lattice_min_order_le_add
#print axioms lattice_order_add_of_order_ne
#print axioms order_le_of_cell_ne_zero
#print axioms lattice_order_eq_top
#print axioms truncTotal_coeff_eq
#print axioms truncTotal_coeff_eq_zero
#print axioms truncTotal_eq_of_forall_degree_lt

end CellularAutomatonCarrier
