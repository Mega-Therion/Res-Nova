import Mathlib.Analysis.Complex.Basic

/-!
# The outward Mandelbrot boundary, named

The corpus note writes `Zₖ₊₁ = Zₖ² + C` and the set of `C` whose iterates
stay finite. It does not fix the seed. This file completes that formula
with the classical seed `Z₀ = 0`. It does not claim vacuum stability,
hyperbolicity, or a tachyon bound.

The orbit map returns the whole sequence. From an arbitrary seed the
inverse of the first step is `C = Z₁ - Z₀ * Z₀`. At seed `0` this is
`C = Z₁`. The parameter set contains more than one point, so the set
itself does not return a single parameter. The boundary is the frontier
of that set.

The two fixed points of one step meet at `C = 1/4`. That parameter is
not the lean `1/2` where the odds meet.

A parameter is labeled finite, escaping, or on the frontier. `0` and
`-1` are finite. `2` escapes, and its escape height is `2`: the first
index whose norm exceeds `2`. One iterate past norm `2` forces the later
norms to be unbounded, so a finite orbit never enters an escape level.
-/

namespace MandelbrotBoundary

open Complex

/-- One step of the note's iteration. -/
def step (z c : ℂ) : ℂ :=
  z * z + c

/-- The orbit of the classical seed `0` under `z ↦ z² + c`. -/
def orbit (c : ℂ) : ℕ → ℂ
  | 0 => 0
  | k + 1 => step (orbit c k) c

/-- The parameter set: orbits that stay finite. -/
def orbitBounded (c : ℂ) : Prop :=
  ∃ B : ℝ, ∀ k, ‖orbit c k‖ ≤ B

def mandelbrotSet : Set ℂ :=
  {c | orbitBounded c}

/-- The boundary named by the note, once the seed is fixed at `0`. -/
def mandelbrotBoundary : Set ℂ :=
  frontier mandelbrotSet

theorem orbit_zero (k : ℕ) : orbit 0 k = 0 := by
  induction k with
  | zero => rfl
  | succ k ih => simp [orbit, step, ih]

theorem orbit_neg_one (k : ℕ) : orbit (-1) k = if Even k then 0 else -1 := by
  induction k with
  | zero => simp [orbit]
  | succ k ih =>
    by_cases hk : Even k
    · have hsucc : ¬ Even (k + 1) := by
        simpa [Nat.even_add_one] using hk
      simp [orbit, step, ih, hk, hsucc]
    · have hsucc : Even (k + 1) := by
        simpa [Nat.even_add_one] using hk
      simp [orbit, step, ih, hk, hsucc]

theorem zero_is_bounded : orbitBounded 0 :=
  ⟨0, fun k => by rw [orbit_zero]; simp⟩

theorem neg_one_is_bounded : orbitBounded (-1) :=
  ⟨1, fun k => by
    rw [orbit_neg_one]
    by_cases hk : Even k
    · simp [hk]
    · simp [hk]⟩

theorem parameter_set_holds_two_points :
    (0 : ℂ) ∈ mandelbrotSet ∧ (-1 : ℂ) ∈ mandelbrotSet ∧ (0 : ℂ) ≠ -1 := by
  refine ⟨zero_is_bounded, neg_one_is_bounded, ?_⟩
  norm_num

/-- Reading the first step returns the parameter. That is the inverse of the orbit map. -/
theorem orbit_inverse_is_the_parameter (c : ℂ) : orbit c 1 = c := by
  simp [orbit, step]

/-- Orbit from a seed the note left free. -/
def orbitFrom (z0 c : ℂ) : ℕ → ℂ
  | 0 => z0
  | k + 1 => step (orbitFrom z0 c k) c

theorem orbit_eq_orbitFrom_zero (c : ℂ) (k : ℕ) : orbit c k = orbitFrom 0 c k := by
  induction k with
  | zero => simp [orbit, orbitFrom]
  | succ k ih => simp [orbit, orbitFrom, step, ih]

theorem orbit_inverse_from_seed (z0 c : ℂ) :
    orbitFrom z0 c 1 - z0 * z0 = c := by
  simp [orbitFrom, step]

/-- A fixed point of one step at parameter `c`. -/
def IsFixed (z c : ℂ) : Prop :=
  step z c = z

theorem fixed_points_at_quarter (z : ℂ) :
    IsFixed z (1 / 4) ↔ z = 1 / 2 := by
  constructor
  · intro h
    have hsq : (z - 1 / 2) * (z - 1 / 2) = 0 := by
      simp only [IsFixed, step] at h
      linear_combination h
    have hz : z - 1 / 2 = 0 := mul_self_eq_zero.mp hsq
    exact sub_eq_zero.mp hz
  · intro h
    simp [IsFixed, step, h]
    ring

theorem fixed_points_meet_iff (c : ℂ) :
    (∃ z, IsFixed z c ∧ ∀ w, IsFixed w c → w = z) ↔ c = 1 / 4 := by
  constructor
  · intro ⟨z, hz, huniq⟩
    have hc : c = z - z * z := by
      simp only [IsFixed, step] at hz
      linear_combination hz
    have hzhalf : z = 1 / 2 := by
      by_contra hne
      let w := 1 - z
      have hwne : w ≠ z := by
        intro h
        apply hne
        have hsum : (1 : ℂ) = z + z := by
          simpa [w] using congrArg (fun t => t + z) h
        have htwo : (2 : ℂ) * z = 1 := by
          simpa [two_mul, add_comm] using hsum.symm
        have hhalf : (2 : ℂ) * (1 / 2) = 1 := by norm_num
        exact mul_left_cancel₀ (by norm_num : (2 : ℂ) ≠ 0) (htwo.trans hhalf.symm)
      have hw : IsFixed w c := by
        simp only [IsFixed, step, w, hc]
        ring
      exact hwne (huniq w hw)
    simp [hc, hzhalf]
    ring
  · intro hc
    refine ⟨1 / 2, ?_, ?_⟩
    · rw [hc]
      exact (fixed_points_at_quarter (1 / 2)).2 rfl
    · intro w hw
      rw [hc] at hw
      exact (fixed_points_at_quarter w).1 hw

theorem fixed_point_meeting_is_not_the_lean_half :
    (1 / 4 : ℝ) ≠ 1 / 2 := by
  norm_num

def staysFinite (c : ℂ) : Prop :=
  orbitBounded c

def orbitEscapes (c : ℂ) : Prop :=
  ∀ B : ℝ, ∃ k, B < ‖orbit c k‖

def onFrontier (c : ℂ) : Prop :=
  c ∈ mandelbrotBoundary

theorem stays_not_escapes (c : ℂ) (h : staysFinite c) : ¬ orbitEscapes c := by
  intro he
  obtain ⟨B, hB⟩ := h
  obtain ⟨k, hk⟩ := he B
  exact (not_lt_of_ge (hB k)) hk

theorem zero_stays : staysFinite 0 :=
  zero_is_bounded

theorem neg_one_stays : staysFinite (-1) :=
  neg_one_is_bounded

lemma norm_step_two (z : ℂ) : ‖z‖ * ‖z‖ - 2 ≤ ‖step z 2‖ := by
  have h := norm_add_le (z * z + 2) (-(2 : ℂ))
  have heq : z * z + 2 + (-(2 : ℂ)) = z * z := by ring
  rw [heq] at h
  have hmul : ‖z * z‖ = ‖z‖ * ‖z‖ := norm_mul z z
  have h2 : ‖(-(2 : ℂ))‖ = 2 := by simp
  have hs : step z 2 = z * z + 2 := rfl
  rw [hs]
  linarith

lemma grow_past_three (z : ℂ) (h : (3 : ℝ) ≤ ‖z‖) : ‖z‖ + 1 ≤ ‖step z 2‖ := by
  have hlow := norm_step_two z
  have hpoly : ‖z‖ + 1 ≤ ‖z‖ * ‖z‖ - 2 := by
    nlinarith
  linarith

theorem orbit_two_two : orbit 2 2 = 6 := by
  simp [orbit, step]
  norm_num

theorem two_grows (n : ℕ) : (6 + n : ℝ) ≤ ‖orbit 2 (n + 2)‖ := by
  induction n with
  | zero =>
    simp [orbit_two_two]
  | succ n ih =>
    have h3 : (3 : ℝ) ≤ ‖orbit 2 (n + 2)‖ := by
      have h6 : (6 : ℝ) ≤ ‖orbit 2 (n + 2)‖ := by
        have := ih
        linarith
      linarith
    have hnext := grow_past_three (orbit 2 (n + 2)) h3
    have hstep : orbit 2 (n + 3) = step (orbit 2 (n + 2)) 2 := by
      simp [orbit]
    rw [hstep]
    have hcast : (6 + (n + 1 : ℕ) : ℝ) = 6 + (n : ℝ) + 1 := by
      push_cast
      ring
    linarith [hcast]

theorem two_escapes : orbitEscapes 2 := by
  intro B
  obtain ⟨n, hn⟩ := exists_nat_gt (B - 6)
  refine ⟨n + 2, ?_⟩
  have h := two_grows n
  exact lt_of_lt_of_le (by linarith) h

/-- The layer of parameters whose orbit first exceeds norm `2` at index `k`. -/
def escapeLevel (k : ℕ) : Set ℂ :=
  {c | 2 < ‖orbit c k‖ ∧ ∀ j, j < k → ‖orbit c j‖ ≤ 2}

theorem two_in_escape_level_two : (2 : ℂ) ∈ escapeLevel 2 := by
  refine ⟨?_, ?_⟩
  · rw [orbit_two_two]
    have h6 : ‖(6 : ℂ)‖ = 6 := by norm_num
    linarith
  · intro j hj
    cases j with
    | zero =>
      simp [orbit]
    | succ j =>
      cases j with
      | zero =>
        simp [orbit, step]
      | succ j =>
        omega

theorem zero_has_no_escape_level (k : ℕ) : (0 : ℂ) ∉ escapeLevel k := by
  intro h
  have hlt : (2 : ℝ) < ‖orbit 0 k‖ := h.1
  rw [orbit_zero] at hlt
  norm_num at hlt

lemma norm_step_past_two {z c : ℂ} (hc : ‖c‖ ≤ ‖z‖) :
    ‖z‖ * ‖z‖ - ‖c‖ ≤ ‖step z c‖ := by
  have h := norm_add_le (z * z + c) (-c)
  have heq : z * z + c + -c = z * z := by ring
  rw [heq] at h
  have hmul : ‖z * z‖ = ‖z‖ * ‖z‖ := norm_mul z z
  have hneg : ‖-c‖ = ‖c‖ := norm_neg c
  have hs : step z c = z * z + c := rfl
  rw [hs]
  linarith

lemma step_grows {z c : ℂ} (hz : 2 < ‖z‖) (hc : ‖c‖ ≤ ‖z‖) : ‖z‖ < ‖step z c‖ := by
  have hlow := norm_step_past_two hc
  have hmul : ‖z‖ < ‖z‖ * ‖z‖ - ‖c‖ := by
    nlinarith
  linarith

theorem exists_least_exceed (c : ℂ) :
    ∀ k, 2 < ‖orbit c k‖ →
      ∃ m, m ≤ k ∧ 2 < ‖orbit c m‖ ∧ ∀ j, j < m → ‖orbit c j‖ ≤ 2 := by
  intro k
  induction k using Nat.strong_induction_on with
  | _ k ih =>
    intro hk
    by_cases hall : ∀ j < k, ‖orbit c j‖ ≤ 2
    · exact ⟨k, le_rfl, hk, hall⟩
    · push Not at hall
      obtain ⟨j, hj, hjl⟩ := hall
      obtain ⟨m, hm, hgt, hleast⟩ := ih j hj hjl
      exact ⟨m, hm.trans (Nat.le_of_lt hj), hgt, hleast⟩

theorem least_exceed_controls_parameter (c : ℂ) (m : ℕ)
    (hm : 2 < ‖orbit c m‖) (hleast : ∀ j, j < m → ‖orbit c j‖ ≤ 2) :
    ‖c‖ ≤ ‖orbit c m‖ := by
  cases m with
  | zero =>
    simp [orbit] at hm
    norm_num at hm
  | succ m =>
    cases m with
    | zero =>
      simp [orbit, step]
    | succ m =>
      have h1 : ‖orbit c 1‖ ≤ 2 := hleast 1 (by omega)
      simp [orbit, step] at h1
      linarith

lemma one_le_pow_real {r : ℝ} (hr : 1 ≤ r) (n : ℕ) : 1 ≤ r ^ n := by
  induction n with
  | zero => simp
  | succ n ih =>
    calc
      (1 : ℝ) ≤ r ^ n := ih
      _ ≤ r ^ n * r := by nlinarith
      _ = r ^ (n + 1) := by rw [pow_succ]

lemma tail_geometric (c : ℂ) (k : ℕ) (hk : 2 < ‖orbit c k‖) (hc : ‖c‖ ≤ ‖orbit c k‖) (n : ℕ) :
    ‖orbit c k‖ * (‖orbit c k‖ - 1) ^ n ≤ ‖orbit c (k + n)‖ := by
  induction n with
  | zero =>
    simp
  | succ n ih =>
    have hbase : ‖orbit c k‖ ≤ ‖orbit c (k + n)‖ := by
      have hr : (1 : ℝ) ≤ ‖orbit c k‖ - 1 := by linarith
      have hpow : (1 : ℝ) ≤ (‖orbit c k‖ - 1) ^ n := one_le_pow_real hr n
      have hnn : 0 ≤ ‖orbit c k‖ := norm_nonneg _
      nlinarith [ih]
    have hcur : 2 < ‖orbit c (k + n)‖ := by linarith
    have hc' : ‖c‖ ≤ ‖orbit c (k + n)‖ := by linarith
    have hlow := norm_step_past_two (z := orbit c (k + n)) (c := c) hc'
    have hstep : orbit c (k + n + 1) = step (orbit c (k + n)) c := by simp [orbit]
    have hrle : ‖orbit c k‖ - 1 ≤ ‖orbit c (k + n)‖ - 1 := by linarith
    have hpos : 0 ≤ ‖orbit c k‖ * (‖orbit c k‖ - 1) ^ n := by
      have : 0 ≤ ‖orbit c k‖ := norm_nonneg _
      have : 0 ≤ ‖orbit c k‖ - 1 := by linarith
      positivity
    have hmul : ‖orbit c k‖ * (‖orbit c k‖ - 1) ^ n * (‖orbit c k‖ - 1) ≤
        ‖orbit c (k + n)‖ * (‖orbit c (k + n)‖ - 1) := by
      nlinarith
    have hidx : k + (n + 1) = k + n + 1 := by omega
    rw [pow_succ, hidx, hstep]
    linarith

theorem exceeds_escapes (c : ℂ) (k : ℕ) (hk : 2 < ‖orbit c k‖) : orbitEscapes c := by
  obtain ⟨m, _, hmgt, hleast⟩ := exists_least_exceed c k hk
  have hc := least_exceed_controls_parameter c m hmgt hleast
  have hr : 1 < ‖orbit c m‖ - 1 := by linarith
  have hpos : 0 < ‖orbit c m‖ := by linarith
  intro B
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (B / ‖orbit c m‖) hr
  refine ⟨m + n, ?_⟩
  have hge := tail_geometric c m hmgt hc n
  have hmul : B < ‖orbit c m‖ * (‖orbit c m‖ - 1) ^ n := by
    have hdiv : ‖orbit c m‖ * (B / ‖orbit c m‖) = B := by
      field_simp
    have := mul_lt_mul_of_pos_left hn hpos
    linarith
  exact lt_of_lt_of_le hmul hge

theorem finite_has_no_escape_level (c : ℂ) (k : ℕ) (h : staysFinite c) :
    c ∉ escapeLevel k := by
  intro hk
  exact stays_not_escapes c h (exceeds_escapes c k hk.1)

theorem escape_level_of_exceed (c : ℂ) (h : ∃ k, 2 < ‖orbit c k‖) :
    ∃ k, c ∈ escapeLevel k ∧ ∀ k', c ∈ escapeLevel k' → k' = k := by
  obtain ⟨k, hk⟩ := h
  obtain ⟨m, _, hmgt, hleast⟩ := exists_least_exceed c k hk
  refine ⟨m, ⟨hmgt, hleast⟩, ?_⟩
  intro k' hk'
  have hmk : ¬ k' < m := by
    intro hlt
    have hle := hleast k' hlt
    have hgt := hk'.1
    linarith
  have hkm : ¬ m < k' := by
    intro hlt
    have hle := hk'.2 m hlt
    linarith
  omega

#print axioms orbit_inverse_from_seed
#print axioms fixed_points_meet_iff
#print axioms fixed_point_meeting_is_not_the_lean_half
#print axioms two_escapes
#print axioms two_in_escape_level_two
#print axioms exceeds_escapes
#print axioms finite_has_no_escape_level
#print axioms escape_level_of_exceed
#print axioms orbit_inverse_is_the_parameter
#print axioms parameter_set_holds_two_points

end MandelbrotBoundary
