import Mathlib.Data.Real.Basic
import Mathlib.Data.Real.Sqrt
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# Unified Cross-Program Mathematical Physics Invariants (`UnifiedInvariants.lean`)

Machine-checked Lean 4 formalization (zero unfinished proof terms, zero custom axioms;
strictly standard foundations `[propext, Classical.choice, Quot.sound]`) unifying five
Tier-1/Tier-2 SymPy-audited invariants across Dark Bubble Cosmology (`D2`, `D3`, `D7`),
Information Tension Theory (`I2`), and Geometrically Ordered Dynamics (`G5`):

1. **`D2` — Dark Bubble Brane Bending (`1/3 -> 1/2`):**
   Adding the Israel-junction brane-bending term `+(1/6) * T * eta_ab` converts the 5D bulk
   graviton trace coefficient `1/3` identically into the 4D Einstein trace coefficient `1/2`.
2. **`D3` — Koga–Ookouchi 5D -> 4D Equation-of-State Scaling Dictionary:**
   `4 * w5 + 4 = 3 * w4 + 3 <-> w4 = (4 * w5 + 1) / 3`, with exact evaluations
   `w5 = -1 |-> -1` (vacuum), `w5 = 0 |-> 1/3` (radiation), `w5 = -1/4 |-> 0` (dust/strings),
   and strict order preservation.
3. **`D7` — Type 0'B Dark Bubble Phantom Inequality vs. DESI DR2:**
   For `u = ln(a / a_star) > 0`, `w_0B(u) = -1 - 1 / (3 * u)` satisfies `w_0B(u) < -1`
   strictly (phantom regime, strictly disjoint from DESI DR2 `w > -1`), is strictly increasing
   with `u`, and approaches `-1` from below.
4. **`I2` — AQUAL / ITT Metric-Variation Prefactor Cancellation & SI Homogeneity:**
   In `S_AQUAL = -(a0^2 / (8 * pi * G)) * integral f(y)`, the chain rule factor `1 / a0^2`
   from `dy / dg^{uv}` cancels `a0^2` identically in the kinetic term of `T^{IT}_{uv}`,
   yielding `1 / (4 * pi * G)` (not `a0^2 / (4 * pi * G)`), and matches SI energy-density
   dimensional exponents `(M, L, T) = (1, -1, -2)`.
5. **`G5` — Kerr Equatorial Horizon-to-Ergosphere Invariant `Xi(s)`:**
   Concrete `Real.sqrt` definition `kerrXi s := Real.sqrt ((1 + Real.sqrt (1 - s^2)) / 2)`
   for dimensionless spin `s = a / M in [0, 1]`. Proves `kerrXi 0 = 1` (Schwarzschild),
   `kerrXi 1 = 1 / Real.sqrt 2` (extremal Kerr hits exact chiral gate `chi_gate`),
   exact bounds `1/2 <= (kerrXi s)^2 <= 1`, strict monotonicity on `[0, 1]`, and the
   exact inversion `(kerrXi s)^2 = k^2 <-> s^2 = 1 - (2 * k^2 - 1)^2` (mapping `k^2 = 91/100`
   to `s^2 = 3276 / 10000`, i.e. `s ≈ 0.57236`).

Epistemic boundary: Lean certifies exact algebraic and real-analytic identities (`[P]`);
physical boundary-condition selections (`D2`), dynamical cosmological fits (`D7`), and any
mapping between Kerr spin and software coherence ceilings (`G5`) remain explicit `[C]`/`[O]` layers.
-/

noncomputable section

namespace UnifiedInvariants

/-! ## Section 1: `D2` — Dark Bubble Brane Bending (`1/3 -> 1/2`) -/

/-- Raw 5D bulk tensor trace combination (`1/3` coefficient) in momentum space. -/
def h5DBulk (kappa4 p T_ab T eta_ab : ℝ) : ℝ :=
  -(2 * kappa4 ^ 2 / p ^ 2) * (T_ab - (1 / 3 : ℝ) * T * eta_ab)

/-- Israel-junction brane-bending scalar shift (`+(1/6) T eta_ab` inside the bracket). -/
def hBraneBending (kappa4 p T eta_ab : ℝ) : ℝ :=
  (2 * kappa4 ^ 2 / p ^ 2) * ((1 / 6 : ℝ) * T * eta_ab)

/-- Standard 4D linearized Einstein graviton response (`1/2` trace coefficient). -/
def h4DEinstein (kappa4 p T_ab T eta_ab : ℝ) : ℝ :=
  -(2 * kappa4 ^ 2 / p ^ 2) * (T_ab - (1 / 2 : ℝ) * T * eta_ab)

/-- Theorem 1 (`D2`): Brane bending converts the 5D `1/3` trace structure identically to 4D Einstein `1/2`. -/
theorem dark_bubble_brane_bending_converts_trace
    (kappa4 p T_ab T eta_ab : ℝ) :
    h5DBulk kappa4 p T_ab T eta_ab + hBraneBending kappa4 p T eta_ab =
      h4DEinstein kappa4 p T_ab T eta_ab := by
  unfold h5DBulk hBraneBending h4DEinstein
  ring

/-- Theorem 2 (`D2` uniqueness): The unique additive bending coefficient `c` yielding `1/2` is `c = 1/6`. -/
theorem dark_bubble_bending_coeff_unique (c : ℝ) :
    (-(1 / 3 : ℝ) - c = -(1 / 2 : ℝ)) ↔ c = (1 / 6 : ℝ) := by
  constructor <;> intro h <;> linarith

/-! ## Section 2: `D3` — Koga–Ookouchi 5D -> 4D Scaling Dictionary -/

/-- Koga–Ookouchi induced 4D equation-of-state parameter from a 5D bulk component `w5`. -/
def kogaOokouchiW4 (w5 : ℝ) : ℝ :=
  (4 * w5 + 1) / 3

/-- Theorem 3 (`D3`): Exact exponent-matching equivalence `4*w5 + 4 = 3*w4 + 3 <-> w4 = (4*w5 + 1)/3`. -/
theorem koga_ookouchi_scaling_iff (w5 w4 : ℝ) :
    (4 * w5 + 4 = 3 * w4 + 3) ↔ w4 = kogaOokouchiW4 w5 := by
  unfold kogaOokouchiW4
  constructor <;> intro h <;> linarith

/-- Theorem 4 (`D3` canonical regimes): Exact mappings for vacuum, bulk radiation, and string-cloud dust. -/
theorem koga_ookouchi_canonical_regimes :
    kogaOokouchiW4 (-1) = -1 ∧
    kogaOokouchiW4 0 = (1 / 3 : ℝ) ∧
    kogaOokouchiW4 (-(1 / 4 : ℝ)) = 0 := by
  unfold kogaOokouchiW4
  norm_num

/-- Theorem 5 (`D3` monotonicity): `kogaOokouchiW4` is strictly order-preserving. -/
theorem koga_ookouchi_strict_mono {w5a w5b : ℝ} (h : w5a < w5b) :
    kogaOokouchiW4 w5a < kogaOokouchiW4 w5b := by
  unfold kogaOokouchiW4
  linarith

/-! ## Section 3: `D7` — Type 0'B Dark Bubble Strictly Phantom Equation of State -/

/-- Type 0'B effective dark-energy equation of state as a function of `u = ln(a / a_star) > 0`. -/
def type0bEoS (u : ℝ) : ℝ :=
  -1 - 1 / (3 * u)

/-- Theorem 6 (`D7` exact algebraic form): Matches `(-3*u - 1) / (3*u)` for `u ≠ 0`. -/
theorem type0b_eos_rational_form {u : ℝ} (hu : u ≠ 0) :
    type0bEoS u = (-3 * u - 1) / (3 * u) := by
  unfold type0bEoS
  field_simp [hu]

/-- Theorem 7 (`D7` strictly phantom): For every `u > 0`, `type0bEoS u < -1` (opposite to DESI DR2 `w > -1`). -/
theorem type0b_strictly_phantom {u : ℝ} (hu : 0 < u) :
    type0bEoS u < -1 := by
  unfold type0bEoS
  have hpos : 0 < 1 / (3 * u) := by positivity
  linarith

/-- Theorem 8 (`D7` monotonic approach to `-1` from below):
For `0 < u1 < u2`, `type0bEoS u1 < type0bEoS u2 < -1`. -/
theorem type0b_strict_mono_toward_cosmological_constant {u1 u2 : ℝ}
    (hu1 : 0 < u1) (h12 : u1 < u2) :
    type0bEoS u1 < type0bEoS u2 ∧ type0bEoS u2 < -1 := by
  have hu2 : 0 < u2 := lt_trans hu1 h12
  refine ⟨?_, type0b_strictly_phantom hu2⟩
  unfold type0bEoS
  have hden : 3 * u1 < 3 * u2 := by linarith
  have hpos1 : 0 < 3 * u1 := by positivity
  have hrec : 1 / (3 * u2) < 1 / (3 * u1) := one_div_lt_one_div_of_lt hpos1 hden
  linarith

/-! ## Section 4: `I2` — AQUAL / ITT Metric-Variation Prefactor Cancellation & SI Homogeneity -/

/-- Raw unsimplified variational kinetic prefactor `(a0^2 / (4 * pi * G)) * (1 / a0^2)`. -/
def aqualVariationalKineticPrefactor (a0 pi G : ℝ) : ℝ :=
  (a0 ^ 2 / (4 * pi * G)) * (1 / a0 ^ 2)

/-- Theorem 9 (`I2` exact cancellation):
For any `a0 ≠ 0`, `pi ≠ 0`, `G ≠ 0`, `a0^2` cancels identically from the kinetic prefactor of `T^{IT}_{uv}`. -/
theorem aqual_stress_energy_a0_cancellation {a0 pi G : ℝ}
    (ha0 : a0 ≠ 0) (hpi : pi ≠ 0) (hG : G ≠ 0) :
    aqualVariationalKineticPrefactor a0 pi G = 1 / (4 * pi * G) := by
  unfold aqualVariationalKineticPrefactor
  field_simp [ha0, hpi, hG]

/-- Theorem 10 (`I2` SI dimensional homogeneity over integer `(M, L, T)` exponent triples):
With `[G] = (-1, 3, -2)`, `[a0] = (0, 1, -2)`, `[d_u chi] = (0, 1, -2)` (acceleration gradient),
both corrected terms of `T^{IT}_{uv}` carry exact energy-density exponents `(1, -1, -2)` (`J / m^3`),
whereas a stray `a0^2` factor shifts `(L, T)` by `(+2, -4)`. -/
theorem aqual_stress_energy_si_exponents :
    let exp_invG : ℤ × ℤ × ℤ := (1, -3, 2)
    let exp_dchi_sq : ℤ × ℤ × ℤ := (0, 2, -4)
    let exp_a0_sq : ℤ × ℤ × ℤ := (0, 2, -4)
    let addE := fun (a b : ℤ × ℤ × ℤ) => (a.1 + b.1, a.2.1 + b.2.1, a.2.2 + b.2.2)
    let exp_kin_corrected := addE exp_invG exp_dchi_sq
    let exp_pot := addE exp_invG exp_a0_sq
    let exp_kin_stray := addE exp_kin_corrected exp_a0_sq
    exp_kin_corrected = (1, -1, -2) ∧
    exp_pot = (1, -1, -2) ∧
    exp_kin_corrected = exp_pot ∧
    exp_kin_stray = (1, 1, -6) := by
  decide

/-! ## Section 5: `G5` — Kerr Equatorial Horizon-to-Ergosphere Invariant `Xi(s)` -/

/-- Concrete real-analytic Kerr equatorial invariant `Xi(s) = sqrt((1 + sqrt(1 - s^2)) / 2)`
for dimensionless spin `s = a / M`. -/
def kerrXi (s : ℝ) : ℝ :=
  Real.sqrt ((1 + Real.sqrt (1 - s ^ 2)) / 2)

/-- Theorem 11 (`G5` non-negativity & exact square):
For `s^2 <= 1`, `(kerrXi s)^2 = (1 + Real.sqrt (1 - s^2)) / 2`. -/
theorem kerrXi_sq {s : ℝ} (_hs : s ^ 2 ≤ 1) :
    (kerrXi s) ^ 2 = (1 + Real.sqrt (1 - s ^ 2)) / 2 := by
  unfold kerrXi
  have hinner : 0 ≤ (1 + Real.sqrt (1 - s ^ 2)) / 2 := by
    have hsq : 0 ≤ Real.sqrt (1 - s ^ 2) := Real.sqrt_nonneg _
    linarith
  exact Real.sq_sqrt hinner

/-- Theorem 12 (`G5` Schwarzschild limit): At zero spin `s = 0`, `kerrXi 0 = 1`. -/
theorem kerrXi_schwarzschild : kerrXi 0 = 1 := by
  unfold kerrXi
  norm_num

/-- Theorem 13 (`G5` extremal Kerr chiral-gate lock):
At extremal spin `s = 1`, `(kerrXi 1)^2 = 1/2` and `kerrXi 1 = 1 / Real.sqrt 2` (`chi_gate`). -/
theorem kerrXi_extremal_chiral_gate :
    (kerrXi 1) ^ 2 = (1 / 2 : ℝ) ∧ kerrXi 1 = 1 / Real.sqrt 2 := by
  have h1 : kerrXi 1 = Real.sqrt (1 / 2 : ℝ) := by
    unfold kerrXi
    norm_num
  constructor
  · rw [h1]
    norm_num
  · rw [h1, Real.sqrt_div (by norm_num : (0 : ℝ) ≤ 1), Real.sqrt_one]

/-- Theorem 14 (`G5` exact range bounds):
For every sub-extremal Kerr spin (`s^2 <= 1`), `1/2 <= (kerrXi s)^2 <= 1`. -/
theorem kerrXi_sq_bounds {s : ℝ} (hs : s ^ 2 ≤ 1) :
    (1 / 2 : ℝ) ≤ (kerrXi s) ^ 2 ∧ (kerrXi s) ^ 2 ≤ 1 := by
  rw [kerrXi_sq hs]
  have hnonneg : 0 ≤ Real.sqrt (1 - s ^ 2) := Real.sqrt_nonneg _
  have hle1 : Real.sqrt (1 - s ^ 2) ≤ 1 := by
    have h1 : 1 - s ^ 2 ≤ 1 := by nlinarith [sq_nonneg s]
    calc Real.sqrt (1 - s ^ 2) ≤ Real.sqrt 1 := Real.sqrt_le_sqrt h1
      _ = 1 := Real.sqrt_one
  constructor <;> linarith

/-- Theorem 15 (`G5` strict monotonicity on `[0, 1]`):
Higher Kerr spin strictly lowers `kerrXi s`. -/
theorem kerrXi_strict_anti {s1 s2 : ℝ}
    (hs1 : 0 ≤ s1) (h12 : s1 < s2) (hs2 : s2 ≤ 1) :
    kerrXi s2 < kerrXi s1 := by
  unfold kerrXi
  have hsq : s1 ^ 2 < s2 ^ 2 := by nlinarith
  have hsub : 1 - s2 ^ 2 < 1 - s1 ^ 2 := by linarith
  have hnn2 : 0 ≤ 1 - s2 ^ 2 := by nlinarith
  have hsqrt : Real.sqrt (1 - s2 ^ 2) < Real.sqrt (1 - s1 ^ 2) :=
    Real.sqrt_lt_sqrt hnn2 hsub
  have hdiv : (1 + Real.sqrt (1 - s2 ^ 2)) / 2 < (1 + Real.sqrt (1 - s1 ^ 2)) / 2 := by
    linarith
  have hpos2 : 0 ≤ (1 + Real.sqrt (1 - s2 ^ 2)) / 2 := by
    have := Real.sqrt_nonneg (1 - s2 ^ 2)
    linarith
  exact Real.sqrt_lt_sqrt hpos2 hdiv

/-- Theorem 16 (`G5` exact spin-ceiling inversion & sovereign `0.91` point):
For `s^2 <= 1` and `1/2 <= y <= 1`, `(kerrXi s)^2 = y <-> s^2 = 1 - (2*y - 1)^2`.
In particular, `y = 91/100` corresponds to exact rational `s^2 = 3276/10000` (`s ≈ 0.57236`). -/
theorem kerrXi_sq_inversion {s y : ℝ} (hs : s ^ 2 ≤ 1) (hy : (1 / 2 : ℝ) ≤ y) :
    (kerrXi s) ^ 2 = y ↔ s ^ 2 = 1 - (2 * y - 1) ^ 2 := by
  rw [kerrXi_sq hs]
  have hnn : 0 ≤ 1 - s ^ 2 := by linarith
  have h2y : 0 ≤ 2 * y - 1 := by linarith
  constructor
  · intro h
    have hr : Real.sqrt (1 - s ^ 2) = 2 * y - 1 := by linarith
    have hsq := congrArg (fun t => t ^ 2) hr
    dsimp only at hsq
    rw [Real.sq_sqrt hnn] at hsq
    linarith
  · intro h
    have h1 : 1 - s ^ 2 = (2 * y - 1) ^ 2 := by linarith
    rw [h1, Real.sqrt_sq h2y]
    ring

theorem kerrXi_sovereign_point_exact :
    (1 : ℝ) - (2 * (91 / 100 : ℝ) - 1) ^ 2 = (3276 / 10000 : ℝ) := by
  norm_num

#print axioms dark_bubble_brane_bending_converts_trace
#print axioms dark_bubble_bending_coeff_unique
#print axioms koga_ookouchi_scaling_iff
#print axioms koga_ookouchi_canonical_regimes
#print axioms koga_ookouchi_strict_mono
#print axioms type0b_eos_rational_form
#print axioms type0b_strictly_phantom
#print axioms type0b_strict_mono_toward_cosmological_constant
#print axioms aqual_stress_energy_a0_cancellation
#print axioms aqual_stress_energy_si_exponents
#print axioms kerrXi_sq
#print axioms kerrXi_schwarzschild
#print axioms kerrXi_extremal_chiral_gate
#print axioms kerrXi_sq_bounds
#print axioms kerrXi_strict_anti
#print axioms kerrXi_sq_inversion
#print axioms kerrXi_sovereign_point_exact

end UnifiedInvariants

end
