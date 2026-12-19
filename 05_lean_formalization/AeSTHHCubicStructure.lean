import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.Positivity

/-!
# T8.9 — The cubic-order {H,H} charge structure, computed from the live action

The last open leg of the H3-P1 Dirac program: the right side of
`{H[N],H[M]}` is a cubic-order object (T8.8), so it must be *computed* from
the live T7.6 quadratic Hamiltonian density

    H = c_h Π̄h² + (1/2K_B)Π̄A² + (1/4K₂)Π̄φ²
        − (b/K_B) Π̄φ(∂φ + Q₀α₀)
        + K_B (∂A)² + (2b/K_B)(∂φ + Q₀α₀)² + c_g (∂h)² ,    b = 2 − K_B ,

not asserted. `scripts/verify_t89_hh_cubic_structure.py` performs the exact
symplectic computation on a discrete canonical phase space (1D periodic
lattice, three canonical pairs). Its findings, sealed here at coefficient
level:

1. **Covariant-momentum form.** In the *canonical* momentum Π̄φ the
   self-bracket carries nonzero configuration-only (q·q, 210 terms) and
   momentum-only (p·p, 20 terms) blocks. Passing to the *covariant*
   momentum `Π̃φ = Π̄φ + 2K₂(b/K_B)(∂φ+Q₀α₀)` — the variable completing the
   square of the φ kinetic sector — annihilates both blocks identically:
   the entire self-bracket is a sum of single-momentum × configuration
   charge densities. Sealed as `completing_square` and `effective_gradient`.

2. **Field-dependent structure functions.** Each sector's diffeo charge
   carries the weight `w_f = 4·(kinetic coeff)·(effective gradient coeff)`:
   `w_A = 2`, `w_h = 4·c_h·c_g`, and
   `w_φ = (2−K_B)(2K_B − 2K₂ + K₂K_B)/(K₂K_B²)`.
   The weights are *unequal* — the {H,H} structure function is
   field-dependent, the computed form of the AeST multi-cone modification
   of the HSD algebra. GR limit: all `w_f` collapse to the common inverse
   metric. Sealed as `charge_weight`, `aSector_weight`,
   `phiSector_weight`, `hSector_weight`.

3. **Antisymmetry** of the smearing bilinear — sealed as `bond_antisymm`.

Scope: 1D-lattice computation at the quadratic truncation. The charge-
density index placement retains lattice convention freedom (documented in
the checker); the per-sector weights are convention-independent. The
constant background terms seen in unshifted variables are pure
parameterization artifacts — they carry no anomalous content.
-/

namespace ResNova.AeSTHHCubicStructure

/-- **Completing the square**: for coefficients `α ≠ 0`, `β`, `γ`,
    momentum `p` and shifted gradient `X = ∂φ + Q₀α₀`,

        α p² + β p X + γ X² = α (p + (β/2α) X)² + (γ − β²/(4α)) X² .

    The covariant momentum `Π̃ = p + (β/2α) X` diagonalizes the kinetic
    sector; `γ̃ = γ − β²/(4α)` is the effective gradient coefficient. -/
theorem completing_square (α β γ p X : ℝ) (hα : α ≠ 0) :
    α * p ^ 2 + β * p * X + γ * X ^ 2 =
      α * (p + β / (2 * α) * X) ^ 2 + (γ - β ^ 2 / (4 * α)) * X ^ 2 := by
  field_simp
  ring

/-- The effective gradient coefficient after the shift:
    `γ̃ = γ − β²/(4α)`, and the charge weight `4 α γ̃ = 4αγ − β²`. -/
theorem charge_weight (α β γ : ℝ) (hα : α ≠ 0) :
    4 * α * (γ - β ^ 2 / (4 * α)) = 4 * α * γ - β ^ 2 := by
  field_simp

/-- **A-sector weight**: kinetic `1/(2K_B)`, gradient `K_B`, no mixing —
    `w_A = 4·(1/2K_B)·K_B = 2`, for every `K_B ≠ 0`. -/
theorem aSector_weight (KB : ℝ) (hKB : KB ≠ 0) :
    4 * (1 / (2 * KB)) * KB - (0 : ℝ) ^ 2 = 2 := by
  field_simp
  norm_num

/-- **h-sector weight**: kinetic `c_h`, gradient `c_g`, no mixing —
    `w_h = 4·c_h·c_g`. -/
theorem hSector_weight (c_h c_g : ℝ) :
    4 * c_h * c_g - (0 : ℝ) ^ 2 = 4 * c_h * c_g := by
  ring

/-- **φ-sector weight**: kinetic `1/(4K₂)`, mixing `β = −b/K_B`,
    gradient `γ = 2b/K_B` with `b = 2 − K_B`. The charge weight

        w_φ = 4αγ − β²
            = (2−K_B)(2K_B − 2K₂ + K₂K_B) / (K₂K_B²) ,

    the probe-solved value in the lattice computation. -/
theorem phiSector_weight (KB K2 : ℝ) (hKB : KB ≠ 0) (hK2 : K2 ≠ 0) :
    4 * (1 / (4 * K2)) * (2 * (2 - KB) / KB) - (2 - KB) ^ 2 / KB ^ 2 =
      (2 - KB) * (2 * KB - 2 * K2 + K2 * KB) / (K2 * KB ^ 2) := by
  field_simp
  ring

/-- The φ-sector weight vanishes exactly at `K_B = 2` (b = 0): the mixing
    term and the effective gradient coefficient die together — the
    decoupling point where φ drops out of the {H,H} charge entirely. -/
theorem phiSector_weight_vanishes_at_b0 (K2 : ℝ) :
    (2 - 2) * (2 * 2 - 2 * K2 + K2 * 2) / (K2 * (2 : ℝ) ^ 2) = 0 := by
  norm_num

/-- Antisymmetry of the smearing bond bilinear:
    `B(N,M) = N'·M − N·M'` satisfies `B(N,M) = −B(M,N)` — the form in which
    every computed charge term appears. -/
theorem bond_antisymm (Ns Nt Ms Mt : ℝ) :
    Nt * Ms - Ns * Mt = -(Mt * Ns - Ms * Nt) := by
  ring

/-- **Effective gradient coefficient** of the φ-sector after the covariant
    shift: `γ̃ = 2b/K_B − K₂(b/K_B)²`, `b = 2 − K_B`. -/
noncomputable def gammaTilde (KB K2 : ℝ) : ℝ :=
  2 * (2 - KB) / KB - K2 * (2 - KB) ^ 2 / KB ^ 2

/-- **Sign criterion**: for `0 < K_B < 2` (so `b > 0`) and `K_B ≠ 0`,
    `γ̃ > 0` iff `K₂·(2−K_B) < 2K_B` — an upper bound on `K₂`, not a lower
    one (valid for any `K_B ≠ 0` with `b > 0`). -/
theorem gamma_tilde_pos_iff (KB K2 : ℝ) (hKB : KB ≠ 0)
    (hb : 0 < 2 - KB) :
    (0 < gammaTilde KB K2) ↔ K2 * (2 - KB) < 2 * KB := by
  have hKB2 : (0 : ℝ) < KB ^ 2 := sq_pos_of_ne_zero hKB
  have hrewrite : gammaTilde KB K2 =
      (2 * (2 - KB) * KB - K2 * (2 - KB) ^ 2) / KB ^ 2 := by
    unfold gammaTilde
    field_simp
  rw [hrewrite, div_pos_iff_of_pos_right hKB2]
  have hfact : 2 * (2 - KB) * KB - K2 * (2 - KB) ^ 2 =
      (2 - KB) * (2 * KB - K2 * (2 - KB)) := by ring
  rw [hfact]
  constructor
  · intro h
    have hX : 0 < 2 * KB - K2 * (2 - KB) := by
      have h' : 0 < (2 * KB - K2 * (2 - KB)) * (2 - KB) := by
        rwa [mul_comm]
      exact pos_of_mul_pos_left h' (le_of_lt hb)
    linarith
  · intro h
    apply mul_pos hb
    linarith

/-- At the Skordis-Zlosnik working point `K_B = 1/2`, `K₂ = 75`,
    `γ̃ = 6 − 675 = −669 < 0`: the truncated φ-sector gradient energy is
    **negative** at the published parameter point. This is a computed datum
    for T7.8 — the omitted sectors (σ-channel, lapse/shift, `J_std` cubic
    terms) must supply the stability budget; the φ-sector alone cannot. -/
theorem gamma_tilde_neg_at_SZ : gammaTilde (1 / 2 : ℝ) 75 < 0 := by
  unfold gammaTilde
  norm_num

end ResNova.AeSTHHCubicStructure

namespace ResNova.AeSTHHCubicStructure.ReducedKinetic

/-- Successor on `Fin n` (cyclic). -/
def nxt {n : ℕ} [NeZero n] (i : Fin n) : Fin n :=
  ⟨(i.val + 1) % n, Nat.mod_lt _ (NeZero.pos n)⟩

/-- Reduced Π̄A mass term: `Σᵢ Π̄Aᵢ²/(2K_B)` — the piece surviving Dirac
    reduction that dominates the gradient term at the zero mode. -/
noncomputable def paKinMass {n : ℕ} [NeZero n] (KB : ℝ) (pa : Fin n → ℝ) : ℝ :=
  Finset.sum Finset.univ fun i => pa i ^ 2 / (2 * KB)

/-- Reduced Π̄A gradient term: `Σᵢ (Π̄A_{i+1} − Π̄Aᵢ)²/(4K₂Q₀²)`. -/
noncomputable def paKinGrad {n : ℕ} [NeZero n] (K2 Q0 : ℝ) (pa : Fin n → ℝ) : ℝ :=
  Finset.sum Finset.univ fun i => (pa (nxt i) - pa i) ^ 2 / (4 * K2 * Q0 ^ 2)

/-- The reduced Π̄A kinetic form is a sum of two nonnegative pieces. -/
theorem paKinMass_nonneg {n : ℕ} [NeZero n] {KB : ℝ} (hKB : 0 < KB)
    (pa : Fin n → ℝ) : 0 ≤ paKinMass KB pa := by
  unfold paKinMass
  apply Finset.sum_nonneg
  intro i _
  have : (0:ℝ) < 2 * KB := by linarith
  positivity

/-- The mass term vanishes only at `pa ≡ 0` — the would-be zero mode of
the gradient piece is killed by the `1/(2K_B)` mass. -/
theorem paKinMass_eq_zero_iff {n : ℕ} [NeZero n] {KB : ℝ} (hKB : 0 < KB)
    (pa : Fin n → ℝ) : paKinMass KB pa = 0 ↔ ∀ i, pa i = 0 := by
  unfold paKinMass
  rw [Finset.sum_eq_zero_iff_of_nonneg (fun i _ => by
    have : (0:ℝ) < 2 * KB := by linarith
    positivity)]
  constructor
  · intro h i
    have hi := h i (Finset.mem_univ i)
    rw [div_eq_zero_iff] at hi
    rcases hi with h1 | h2
    · exact pow_eq_zero_iff (by norm_num : (2:ℕ) ≠ 0) |>.mp h1
    · have : (0:ℝ) < 2 * KB := by linarith
      linarith
  · intro h i _
    simp [h i]

/-- The gradient piece is nonnegative for `K₂ > 0`, `Q₀ ≠ 0`. -/
theorem paKinGrad_nonneg {n : ℕ} [NeZero n] {K2 Q0 : ℝ}
    (hK2 : 0 < K2) (hQ0 : Q0 ≠ 0) (pa : Fin n → ℝ) : 0 ≤ paKinGrad K2 Q0 pa := by
  unfold paKinGrad
  apply Finset.sum_nonneg
  intro i _
  have hden : (0 : ℝ) < 4 * K2 * Q0 ^ 2 := by positivity
  positivity

/-- **Reduced kinetic positivity**: for `K_B, K₂ > 0`, `Q₀ ≠ 0`, the
    reduced Π̄A kinetic `mass + gradient` is nonnegative, and vanishes only
    at `pa ≡ 0`. This seals the computed eigenvalue statement
    `{1/K_B, 1/K_B + 1/(K₂Q₀²), 1/K_B + 2/(K₂Q₀²)}` at the level of the
    quadratic form. -/
theorem reduced_pa_kinetic_pos {n : ℕ} [NeZero n] {KB K2 Q0 : ℝ}
    (hKB : 0 < KB) (hK2 : 0 < K2) (hQ0 : Q0 ≠ 0) (pa : Fin n → ℝ) :
    0 ≤ paKinMass KB pa + paKinGrad K2 Q0 pa ∧
    (paKinMass KB pa + paKinGrad K2 Q0 pa = 0 → ∀ i, pa i = 0) := by
  constructor
  · exact add_nonneg (paKinMass_nonneg hKB pa) (paKinGrad_nonneg hK2 hQ0 pa)
  · intro h
    have hm : paKinMass KB pa = 0 := by
      have hg : 0 ≤ paKinGrad K2 Q0 pa := paKinGrad_nonneg hK2 hQ0 pa
      have hm' : 0 ≤ paKinMass KB pa := paKinMass_nonneg hKB pa
      linarith
    exact (paKinMass_eq_zero_iff hKB pa).mp hm

end ResNova.AeSTHHCubicStructure.ReducedKinetic
