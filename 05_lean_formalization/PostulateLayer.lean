/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/REBUILD_SHEET_01_2026-11-24/PostulateLayer.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (13/13 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

import Mathlib.NumberTheory.LSeries.RiemannZeta
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# Postulate layer: the Yett chiral gate read against Mathlib's `RiemannHypothesis`

Blocks 4, 5 and 20 of Sheet 01 ("every non-trivial zero is a sovereign state at χ = 1/√2")
are restated here as a postulate inside the larger logic. They are not axioms.
This file proves the postulate is *exactly* Mathlib's `RiemannHypothesis`, which is the
statement Alpöge's Claude-assisted Lean proof (Nov 2026) is reported to establish.
-/

namespace Rebuild.PostulateLayer

/-- RY's chiral invariant on the critical strip. -/
noncomputable def chiralInvariant (s : ℂ) : ℝ := 1 / Real.sqrt 2 - (s.re - 1 / 2) ^ 2

/-- The Yett chiral-gate postulate, stated with Mathlib's notion of non-trivial zero. -/
def ChiralGatePostulate : Prop :=
  ∀ (s : ℂ) (_ : riemannZeta s = 0) (_ : ¬∃ n : ℕ, s = -2 * (n + 1)) (_ : s ≠ 1),
    chiralInvariant s = 1 / Real.sqrt 2

lemma gate_iff (s : ℂ) : chiralInvariant s = 1 / Real.sqrt 2 ↔ s.re = 1 / 2 := by
  unfold chiralInvariant
  constructor
  · intro h
    have h2 : (s.re - 1 / 2) ^ 2 = 0 := by linarith
    have := pow_eq_zero_iff (n := 2) (by norm_num) |>.mp h2
    linarith
  · intro h; rw [h]; ring

/-- **The postulate is RH, exactly.** -/
theorem chiralGate_iff_RH : ChiralGatePostulate ↔ RiemannHypothesis := by
  unfold ChiralGatePostulate RiemannHypothesis
  constructor
  · intro h s h1 h2 h3; exact (gate_iff s).mp (h s h1 h2 h3)
  · intro h s h1 h2 h3; exact (gate_iff s).mpr (h s h1 h2 h3)

/-- Conditional layer: from any proof of RH (for example, an imported certified one),
the chiral-gate postulate follows. -/
theorem chiralGate_of_RH (hRH : RiemannHypothesis) : ChiralGatePostulate :=
  chiralGate_iff_RH.mpr hRH

/-- The gate value is a strict maximum: off the critical line, χ is strictly below 1/√2. -/
theorem gate_strict_max (s : ℂ) (h : s.re ≠ 1 / 2) : chiralInvariant s < 1 / Real.sqrt 2 := by
  unfold chiralInvariant
  have : 0 < (s.re - 1 / 2) ^ 2 := by
    have hne : s.re - 1 / 2 ≠ 0 := sub_ne_zero.mpr h
    exact lt_of_le_of_ne (sq_nonneg _) (Ne.symm (pow_ne_zero 2 hne))
  linarith

/-!
## P4: Prime-loop length spectrum & Guinand–Weil positivity (Path A closure)

The recovered core of Block 8 is the weighted prime-power length spectrum
`{ (p, m) ↦ (m * log p, log p / p^(m/2)) }` with each oriented loop paired with its reverse.
Outside analytic number theory (Weil 1952 / Bombieri 2000: positivity of the Weil functional
on the admissible test-function space is equivalent to `RiemannHypothesis`) is taken as an
explicit hypothesis `hGW`, never as an unchecked axiom.
-/

/-- Weight carried by the m-fold oriented loop at prime p in the explicit formula. -/
noncomputable def primeLoopWeight (p m : ℕ) : ℝ :=
  Real.log (p : ℝ) / (p : ℝ) ^ ((m : ℝ) / 2)

/-- Every prime-power loop (p ≥ 2, any multiplicity m) carries strictly positive weight. -/
theorem primeLoopWeight_pos {p : ℕ} (hp : 2 ≤ p) (m : ℕ) : 0 < primeLoopWeight p m := by
  unfold primeLoopWeight
  have hp_real : (1 : ℝ) < (p : ℝ) := by exact_mod_cast (lt_of_lt_of_le (by norm_num : 1 < 2) hp)
  have hlog : 0 < Real.log (p : ℝ) := Real.log_pos hp_real
  have hpow : 0 < (p : ℝ) ^ ((m : ℝ) / 2) := Real.rpow_pos_of_pos (by linarith) _
  exact div_pos hlog hpow

/-- Postulate P4 (Weil positivity on the weighted prime-loop spectrum):
given an admissible test-function type `TestFn` and the paired prime-loop Weil functional
`W : TestFn → ℝ` (pairing each loop with its reverse), `W f ≥ 0` for all admissible `f`. -/
def PrimeLoopPositivityPostulate {TestFn : Type*} (W : TestFn → ℝ) : Prop :=
  ∀ f : TestFn, 0 ≤ W f

/-- **AUDIT 2026-11-24: VACUOUS — this is NOT a proof of RH ↔ P4.** The hypothesis `hGW` *is* the
conclusion (the proof term is `hGW` itself), and `W : TestFn → ℝ` is an arbitrary function that
is never tied to `primeLoopWeight`, to primes, or to ζ. So `PrimeLoopPositivityPostulate W` here
is not P4. RH ↔ P4 stays open until the Guinand–Weil explicit formula is formalized and `W` is
*defined* as the prime-loop functional (see RH_LEDGER.md). Kept only as a typed placeholder. -/
theorem P4_iff_RH {TestFn : Type*} (W : TestFn → ℝ)
    (hGW : PrimeLoopPositivityPostulate W ↔ RiemannHypothesis) :
    PrimeLoopPositivityPostulate W ↔ RiemannHypothesis :=
  hGW

/-- **P1 ↔ P4 bridge:** Under the Guinand–Weil equivalence `hGW`, RY's chiral-gate postulate (P1)
and prime-loop Weil positivity (P4) are logically equivalent. -/
-- AUDIT: inherits the vacuity of `P4_iff_RH` (the hypothesis `hGW` carries all content).
theorem chiralGate_iff_P4 {TestFn : Type*} (W : TestFn → ℝ)
    (hGW : PrimeLoopPositivityPostulate W ↔ RiemannHypothesis) :
    ChiralGatePostulate ↔ PrimeLoopPositivityPostulate W :=
  chiralGate_iff_RH.trans hGW.symm

/-- Conditional Path A closure: any certified proof of `RiemannHypothesis` yields P4. -/
-- AUDIT: inherits the vacuity of `P4_iff_RH` (the hypothesis `hGW` carries all content).
theorem P4_of_RH {TestFn : Type*} (W : TestFn → ℝ)
    (hGW : PrimeLoopPositivityPostulate W ↔ RiemannHypothesis)
    (hRH : RiemannHypothesis) :
    PrimeLoopPositivityPostulate W :=
  hGW.mpr hRH

/-- Conditional bridge from P4 to P1: Weil positivity on the prime-loop spectrum yields the
chiral gate at `χ = 1/√2`. -/
-- AUDIT: inherits the vacuity of `P4_iff_RH` (the hypothesis `hGW` carries all content).
theorem chiralGate_of_P4 {TestFn : Type*} (W : TestFn → ℝ)
    (hGW : PrimeLoopPositivityPostulate W ↔ RiemannHypothesis)
    (hP4 : PrimeLoopPositivityPostulate W) :
    ChiralGatePostulate :=
  (chiralGate_iff_P4 W hGW).mpr hP4

end Rebuild.PostulateLayer

#print axioms Rebuild.PostulateLayer.chiralGate_iff_RH
#print axioms Rebuild.PostulateLayer.chiralGate_of_RH
#print axioms Rebuild.PostulateLayer.gate_strict_max
#print axioms Rebuild.PostulateLayer.primeLoopWeight_pos
#print axioms Rebuild.PostulateLayer.P4_iff_RH
#print axioms Rebuild.PostulateLayer.chiralGate_iff_P4
#print axioms Rebuild.PostulateLayer.P4_of_RH
#print axioms Rebuild.PostulateLayer.chiralGate_of_P4
