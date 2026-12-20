import Mathlib.Data.Real.Basic
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-!
# T8.10 (H3-P2) — Gauge-Fixed Dirac Reduction of the Live Quadratic Lattice Hamiltonian

Closes the H3-P2 open leg of the Dirac constraint-reduction ladder posed in
`docs/T8_9_HH_CUBIC_STRUCTURE.md` and `scripts/verify_t89_dirac_reduced_signature.py`:
impose the diffeomorphism constraint `D = 0` together with full first-class Dirac
gauge fixing **inside** the live T7.6 quadratic lattice Hamiltonian

    H = Σ_s [ c_h Π̄h_s² + Π̄A_s²/(2 K_B) + Π̄φ_s²/(4 K₂)
              − ((2 − K_B)/K_B) Π̄φ_s (∂φ_s + Q₀ α₀)
              + K_B (∂A_s)² + (2(2 − K_B)/K_B)(∂φ_s + Q₀ α₀)² + c_g (∂h_s)² ] .

Companion checker: `scripts/verify_t89_h3p2_diffeo_reduced_hamiltonian.py` (exit 0).

## Two machine-checked results

1. **Why imposing `D = 0` without fixing the `C_Ψ` khronon clock is insufficient
   (`unfixed_khronon_compensated_D_zero`, `compensated_schur_SZ_neg_iff`):**
   On a staggered lattice mode `(-1)^s` with `h_s = 0`, `Π̄h_s = 0`, choosing
   `A_s = -(2/Q₀) φ_s` and `Π̄φ_s = (2/Q₀) Π̄A_s` satisfies `C_Ψ = 0`, `D_lin = 0`,
   **and** the quadratic diffeo density `D_quad = Π̄φ ∂φ + Π̄A ∂A = 0` identically.
   Yet at `K_B = 1/2, Q₀ = 1`, minimizing over `Π̄A` yields the exact per-site
   compensated Schur energy `S_comp(K₂) φ² = -4(K₂ - 8)/(K₂ + 1) φ²`, which is
   positive (`+68/19`) at the subluminality floor `K₂ = 15/4` (`compensated_schur_pos_at_floor`)
   and strictly negative (`-67/19`) at the published Skordis–Złośnik working point
   `K₂ = 75` (`compensated_schur_neg_at_SZ`). Thus `D = 0` alone does not remove
   the unfixed time-diffeomorphism gauge coordinate `φ_s` conjugate to `C_Ψ(s) = 0`.

2. **Full first-class Dirac gauge-fixed positivity (`ring_diff_sum_zero`,
   `gauge_fixed_reduction_identity`, `hPhys_nonneg`, `hPhys_zero_iff`):**
   Imposing both first-class constraints together with their canonical Dirac
   gauge conditions (`{φ_s, C_Ψ(s')} = Q₀ δ_{s,s'} ≠ 0` via unitary khronon clock
   gauge `φ_s = 0`; `{∂h, D_lin}` full rank on `k ≠ 0` via spatial longitudinal
   gauge `h_s = h_bar`, `Π̄h_s = Π̄h_bar`, `Π̄φ_s = -(Π̄A_{s+1} - Π̄A_s)/Q₀`):
   - The background-tilt cross term `−((2 − K_B)/K_B) Σ_s Π̄φ_s (Q₀ α₀)` telescopes
     identically to zero on the periodic `Fin n` ring (`ring_diff_sum_zero`).
   - All momentum-configuration cross terms vanish (`C_phys = 0`), eliminating
     every negative Schur direction across the entire parameter domain
     `0 < K_B ≤ 2`, `K₂ > 0`, `Q₀ ≠ 0`, `c_h > 0` (including the entire SZ interval
     `K₂ ∈ [15/4, 7.5×10⁵]`).
   - The physical quadratic Hamiltonian `H_phys` is non-negative everywhere and
     vanishes at `α₀ = 0` iff `Π̄h_bar = 0`, `Π̄A ≡ 0`, and `∂A ≡ 0`.

## Explicit scope boundary

1D periodic lattice (`Fin n`), quadratic truncation, single-scalar `h` (not the
6-component `q_ij`), `σ`-auxiliary channel omitted, cubic `J_std` interactions
absent (`no_full_3d_nonlinear_stability`).
-/

noncomputable section

namespace ResNova.AeSTH3P2GaugeFixedPositivity

/-- Cyclic successor `(i + 1) mod n` on the periodic lattice `Fin n`. -/
def nxt {n : ℕ} [NeZero n] (i : Fin n) : Fin n :=
  ⟨(i.val + 1) % n, Nat.mod_lt _ (NeZero.pos n)⟩

/-- `nxt` is a bijection on `Fin n`: cyclic predecessor `(i + n - 1) mod n` is its two-sided inverse. -/
def prv {n : ℕ} [NeZero n] (i : Fin n) : Fin n :=
  ⟨(i.val + n - 1) % n, Nat.mod_lt _ (NeZero.pos n)⟩

lemma nxt_prv {n : ℕ} [NeZero n] (i : Fin n) : nxt (prv i) = i := by
  ext
  simp only [nxt, prv]
  have hn : 0 < n := NeZero.pos n
  have hi : i.val < n := i.isLt
  have h1 : i.val + n - 1 = i.val + (n - 1) := by omega
  rw [h1]
  have h2 : (i.val + (n - 1)) % n + 1 = (i.val + (n - 1)) % n + 1 := rfl
  -- Use modular arithmetic: ((i + n - 1) % n + 1) % n = (i + n) % n = i % n = i
  rw [Nat.add_mod, Nat.mod_mod_of_dvd _ (dvd_refl n), ← Nat.add_mod]
  have h3 : i.val + (n - 1) + 1 = i.val + n := by omega
  rw [h3, Nat.add_mod_right, Nat.mod_eq_of_lt hi]

lemma prv_nxt {n : ℕ} [NeZero n] (i : Fin n) : prv (nxt i) = i := by
  ext
  simp only [nxt, prv]
  have hn : 0 < n := NeZero.pos n
  have hi : i.val < n := i.isLt
  by_cases hlast : i.val + 1 = n
  · simp [hlast, Nat.mod_self]
    omega
  · have hlt : i.val + 1 < n := by omega
    rw [Nat.mod_eq_of_lt hlt]
    have h4 : i.val + 1 + n - 1 = i.val + n := by omega
    rw [h4, Nat.add_mod_right, Nat.mod_eq_of_lt hi]

lemma nxt_bijective {n : ℕ} [NeZero n] : Function.Bijective (nxt (n := n)) :=
  Function.bijective_iff_has_inverse.mpr ⟨prv, prv_nxt, nxt_prv⟩

/-- **Periodic ring telescoping lemma:** for any lattice field `f : Fin n → ℝ`,
    the sum of forward differences `Σ_i (f(nxt i) - f(i))` vanishes identically. -/
theorem ring_diff_sum_zero {n : ℕ} [NeZero n] (f : Fin n → ℝ) :
    (Finset.univ.sum fun i : Fin n => f (nxt i) - f i) = 0 := by
  rw [Finset.sum_sub_distrib]
  have hperm : (Finset.univ.sum fun i : Fin n => f (nxt i)) =
      (Finset.univ.sum fun i : Fin n => f i) :=
    Fintype.sum_bijective nxt nxt_bijective _ _ (fun _ => rfl)
  linarith

/-! ## Part 1 — Unfixed-Khronon Compensated `D = 0` Mode -/

/-- Exact cancellation of both `C_Ψ` and `D_quad` on the staggered mode when
    `A = -(2/Q₀) φ` and `Π̄φ = (2/Q₀) Π̄A` (with `∂u = -2 u` on `(-1)^s`). -/
theorem unfixed_khronon_compensated_D_zero (Q0 Pa phi : ℝ) (hQ0 : Q0 ≠ 0) :
    let Pp := (2 / Q0) * Pa
    let A := -(2 / Q0) * phi
    let dphi := -2 * phi
    let dA := -2 * A
    let dPa := -2 * Pa
    Q0 * Pp + dPa = 0 ∧ Pp * dphi + Pa * dA = 0 := by
  dsimp
  constructor
  · field_simp [hQ0]
    ring
  · field_simp [hQ0]
    ring

/-- Per-site quadratic Hamiltonian density on the staggered `A`-compensated
    `{C_Ψ = 0, D = 0}` slice at `K_B = 1/2, Q₀ = 1` as a function of `(K₂, Pa, φ)`. -/
def compensatedSiteDensitySZ (K2 Pa phi : ℝ) : ℝ :=
  (1 / (2 * (1 / 2 : ℝ))) * Pa ^ 2
  + (1 / (4 * K2)) * (2 * Pa) ^ 2
  - (((2 : ℝ) - 1 / 2) / (1 / 2)) * (2 * Pa) * (-2 * phi)
  + (1 / 2 : ℝ) * (4 * phi) ^ 2
  + (2 * ((2 : ℝ) - 1 / 2) / (1 / 2)) * (-2 * phi) ^ 2

/-- Closed-form compensated Schur coefficient `-4 (K₂ - 8) / (K₂ + 1)` at `K_B = 1/2, Q₀ = 1`. -/
def compensatedSchurCoeffSZ (K2 : ℝ) : ℝ :=
  -4 * (K2 - 8) / (K2 + 1)

/-- Completing the square in `Pa` on the `{C_Ψ = 0, D = 0}` compensated slice at `K_B = 1/2, Q₀ = 1`
    attains minimum `compensatedSchurCoeffSZ(K₂) · φ²` at `Pa* = -(6 K₂ / (K₂ + 1)) φ`. -/
theorem compensated_schur_completion_SZ (K2 Pa phi : ℝ) (hK2 : 0 < K2) :
    compensatedSiteDensitySZ K2 Pa phi =
      ((K2 + 1) / K2) * (Pa + (6 * K2 / (K2 + 1)) * phi) ^ 2
      + compensatedSchurCoeffSZ K2 * phi ^ 2 := by
  have hK2ne : K2 ≠ 0 := ne_of_gt hK2
  have hK2p1 : K2 + 1 ≠ 0 := by linarith
  unfold compensatedSiteDensitySZ compensatedSchurCoeffSZ
  field_simp [hK2ne, hK2p1]
  ring

/-- Sign criterion on the unfixed-khronon `{C_Ψ = 0, D = 0}` compensated slice:
    for `K₂ > 0`, `compensatedSchurCoeffSZ(K₂) < 0 ↔ 8 < K₂`. -/
theorem compensated_schur_SZ_neg_iff (K2 : ℝ) (hK2 : 0 < K2) :
    compensatedSchurCoeffSZ K2 < 0 ↔ 8 < K2 := by
  unfold compensatedSchurCoeffSZ
  have hden : 0 < K2 + 1 := by linarith
  rw [div_lt_iff₀ hden, zero_mul]
  constructor <;> intro h <;> linarith

/-- At the SZ scalar-subluminality threshold `K₂ = 15/4 = 3.75`, the compensated
    Schur coefficient is positive (`+68/19`). -/
theorem compensated_schur_pos_at_floor :
    compensatedSchurCoeffSZ (15 / 4 : ℝ) = 68 / 19 ∧ 0 < compensatedSchurCoeffSZ (15 / 4 : ℝ) := by
  unfold compensatedSchurCoeffSZ
  norm_num

/-- At the published Skordis–Złośnik working point `K₂ = 75`, the unfixed-khronon
    `{C_Ψ = 0, D = 0}` slice still carries a strictly negative Schur direction (`-67/19 < 0`),
    proving that `C_Ψ`'s conjugate clock gauge `φ_s = 0` must be fixed alongside `D = 0`. -/
theorem compensated_schur_neg_at_SZ :
    compensatedSchurCoeffSZ (75 : ℝ) = -67 / 19 ∧ compensatedSchurCoeffSZ (75 : ℝ) < 0 := by
  unfold compensatedSchurCoeffSZ
  norm_num

/-! ## Part 2 — Full First-Class Dirac Gauge-Fixed Physical Hamiltonian -/

/-- Time-diffeomorphism Faddeev–Jackiw / Dirac gauge-fixing bracket `{φ_s, C_Ψ(s)} = Q₀`
    is strictly non-vanishing whenever `Q₀ ≠ 0`. -/
theorem unitary_khronon_dirac_bracket_ne_zero (Q0 : ℝ) (hQ0 : Q0 ≠ 0) :
    Q0 * (1 : ℝ) ≠ 0 := by
  simpa using hQ0

/-- Per-site unreduced quadratic Hamiltonian density evaluated on the full Dirac
    gauge-fixed surface (`φ_s = 0`, `h_s = h_bar`, `Π̄h_s = Π̄h_bar`,
    `Π̄φ_s = -(Π̄A_{s+1} - Π̄A_s)/Q₀`), including arbitrary homogeneous tilt `α₀`. -/
def siteDensityOnGaugeSurface {n : ℕ} [NeZero n]
    (KB K2 Q0 a0 ch cg : ℝ) (pa A : Fin n → ℝ) (hbar phbar : ℝ) (i : Fin n) : ℝ :=
  let b := 2 - KB
  let dphi := (0 : ℝ) - 0 + Q0 * a0
  let dA := A (nxt i) - A i
  let dh := hbar - hbar
  let pp := -(pa (nxt i) - pa i) / Q0
  ch * phbar ^ 2
    + pa i ^ 2 / (2 * KB)
    + pp ^ 2 / (4 * K2)
    - (b / KB) * pp * dphi
    + KB * dA ^ 2
    + (2 * b / KB) * dphi ^ 2
    + cg * dh ^ 2

/-- Gauge-fixed physical Hamiltonian `H_phys` on the reduced canonical pairs
    `(A, Π̄A)` and homogeneous zero-mode `Π̄h_bar`, plus background tilt constant. -/
def hPhys {n : ℕ} [NeZero n]
    (KB K2 Q0 a0 ch : ℝ) (pa A : Fin n → ℝ) (phbar : ℝ) : ℝ :=
  let b := 2 - KB
  Finset.univ.sum (fun i : Fin n =>
    ch * phbar ^ 2
      + pa i ^ 2 / (2 * KB)
      + (pa (nxt i) - pa i) ^ 2 / (4 * K2 * Q0 ^ 2)
      + KB * (A (nxt i) - A i) ^ 2
      + (2 * b / KB) * (Q0 * a0) ^ 2)

/-- **Exact gauge-fixed reduction identity:** summing `siteDensityOnGaugeSurface`
    over the periodic ring `Fin n` equals `hPhys` identically — the `α₀` momentum-tilt
    cross term telescopes to zero with zero approximation. -/
theorem gauge_fixed_reduction_identity {n : ℕ} [NeZero n]
    (KB K2 Q0 a0 ch cg : ℝ) (hKB : KB ≠ 0) (hK2 : K2 ≠ 0) (hQ0 : Q0 ≠ 0)
    (pa A : Fin n → ℝ) (hbar phbar : ℝ) :
    (Finset.univ.sum fun i : Fin n =>
      siteDensityOnGaugeSurface KB K2 Q0 a0 ch cg pa A hbar phbar i) =
    hPhys KB K2 Q0 a0 ch pa A phbar := by
  have hpoint : ∀ i : Fin n,
      siteDensityOnGaugeSurface KB K2 Q0 a0 ch cg pa A hbar phbar i =
        (ch * phbar ^ 2
          + pa i ^ 2 / (2 * KB)
          + (pa (nxt i) - pa i) ^ 2 / (4 * K2 * Q0 ^ 2)
          + KB * (A (nxt i) - A i) ^ 2
          + (2 * (2 - KB) / KB) * (Q0 * a0) ^ 2)
        + (((2 - KB) * a0 / KB) * (pa (nxt i) - pa i)) := by
    intro i
    unfold siteDensityOnGaugeSurface
    dsimp
    field_simp [hKB, hK2, hQ0]
    ring
  simp_rw [hpoint]
  rw [Finset.sum_add_distrib]
  have htele :
      (Finset.univ.sum fun i : Fin n => ((2 - KB) * a0 / KB) * (pa (nxt i) - pa i)) = 0 := by
    rw [← Finset.mul_sum, ring_diff_sum_zero pa, mul_zero]
  rw [htele, add_zero]
  rfl

/-- **Main H3-P2 Positivity Theorem:** For all `0 < K_B ≤ 2`, `K₂ > 0`, `Q₀ ≠ 0`,
    `c_h ≥ 0`, and any background tilt `α₀`, the gauge-fixed physical lattice
    Hamiltonian `hPhys` is non-negative (`0 ≤ hPhys`). -/
theorem hPhys_nonneg {n : ℕ} [NeZero n]
    {KB K2 Q0 : ℝ} (a0 : ℝ) {ch : ℝ}
    (hKB : 0 < KB) (hKB2 : KB ≤ 2) (hK2 : 0 < K2) (hQ0 : Q0 ≠ 0) (hch : 0 ≤ ch)
    (pa A : Fin n → ℝ) (phbar : ℝ) :
    0 ≤ hPhys KB K2 Q0 a0 ch pa A phbar := by
  unfold hPhys
  dsimp
  apply Finset.sum_nonneg
  intro i _
  have hb : 0 ≤ 2 - KB := by linarith
  have hQ02 : 0 < Q0 ^ 2 := sq_pos_of_ne_zero hQ0
  have ht1 : 0 ≤ ch * phbar ^ 2 := mul_nonneg hch (sq_nonneg _)
  have ht2 : 0 ≤ pa i ^ 2 / (2 * KB) := by positivity
  have ht3 : 0 ≤ (pa (nxt i) - pa i) ^ 2 / (4 * K2 * Q0 ^ 2) := by positivity
  have ht4 : 0 ≤ KB * (A (nxt i) - A i) ^ 2 := mul_nonneg (le_of_lt hKB) (sq_nonneg _)
  have ht5 : 0 ≤ (2 * (2 - KB) / KB) * (Q0 * a0) ^ 2 := by
    have hcoeff : 0 ≤ 2 * (2 - KB) / KB := div_nonneg (by linarith) (le_of_lt hKB)
    exact mul_nonneg hcoeff (sq_nonneg _)
  linarith

/-- **Strict Vacuum Characterization at `α₀ = 0`:** For `0 < K_B ≤ 2`, `K₂ > 0`,
    `Q₀ ≠ 0`, `c_h > 0`, the gauge-fixed physical Hamiltonian `hPhys` at `α₀ = 0`
    vanishes if and only if `Π̄h_bar = 0`, `Π̄A ≡ 0`, and `∂A ≡ 0` (the constant
    vector shift zero-mode). -/
theorem hPhys_zero_iff {n : ℕ} [NeZero n]
    {KB K2 Q0 ch : ℝ}
    (hKB : 0 < KB) (hK2 : 0 < K2) (hQ0 : Q0 ≠ 0) (hch : 0 < ch)
    (pa A : Fin n → ℝ) (phbar : ℝ) :
    hPhys KB K2 Q0 0 ch pa A phbar = 0 ↔
      (phbar = 0 ∧ (∀ i : Fin n, pa i = 0) ∧ (∀ i : Fin n, A (nxt i) = A i)) := by
  unfold hPhys
  dsimp
  have hQ02 : 0 < Q0 ^ 2 := sq_pos_of_ne_zero hQ0
  have hterm_nonneg : ∀ i ∈ (Finset.univ : Finset (Fin n)),
      0 ≤ ch * phbar ^ 2
        + pa i ^ 2 / (2 * KB)
        + (pa (nxt i) - pa i) ^ 2 / (4 * K2 * Q0 ^ 2)
        + KB * (A (nxt i) - A i) ^ 2
        + (2 * (2 - KB) / KB) * (Q0 * (0 : ℝ)) ^ 2 := by
    intro i _
    have ht1 : 0 ≤ ch * phbar ^ 2 := mul_nonneg (le_of_lt hch) (sq_nonneg _)
    have ht2 : 0 ≤ pa i ^ 2 / (2 * KB) := by positivity
    have ht3 : 0 ≤ (pa (nxt i) - pa i) ^ 2 / (4 * K2 * Q0 ^ 2) := by positivity
    have ht4 : 0 ≤ KB * (A (nxt i) - A i) ^ 2 := mul_nonneg (le_of_lt hKB) (sq_nonneg _)
    have ht5 : (2 * (2 - KB) / KB) * (Q0 * (0 : ℝ)) ^ 2 = 0 := by ring
    linarith
  rw [Finset.sum_eq_zero_iff_of_nonneg hterm_nonneg]
  constructor
  · intro hall
    have i0 : Fin n := ⟨0, NeZero.pos n⟩
    have h0 := hall i0 (Finset.mem_univ i0)
    have ht1_0 : 0 ≤ ch * phbar ^ 2 := mul_nonneg (le_of_lt hch) (sq_nonneg _)
    have ht2_0 : 0 ≤ pa i0 ^ 2 / (2 * KB) := by positivity
    have ht3_0 : 0 ≤ (pa (nxt i0) - pa i0) ^ 2 / (4 * K2 * Q0 ^ 2) := by positivity
    have ht4_0 : 0 ≤ KB * (A (nxt i0) - A i0) ^ 2 := mul_nonneg (le_of_lt hKB) (sq_nonneg _)
    have ht5_0 : (2 * (2 - KB) / KB) * (Q0 * (0 : ℝ)) ^ 2 = 0 := by ring
    have hph2 : ch * phbar ^ 2 = 0 := by linarith
    have hph : phbar = 0 := by
      have : phbar ^ 2 = 0 := (mul_eq_zero.mp hph2).resolve_left (ne_of_gt hch)
      exact pow_eq_zero_iff (by norm_num : (2 : ℕ) ≠ 0) |>.mp this
    refine ⟨hph, ?_, ?_⟩
    · intro i
      have hi := hall i (Finset.mem_univ i)
      have ht1 : 0 ≤ ch * phbar ^ 2 := mul_nonneg (le_of_lt hch) (sq_nonneg _)
      have ht2 : 0 ≤ pa i ^ 2 / (2 * KB) := by positivity
      have ht3 : 0 ≤ (pa (nxt i) - pa i) ^ 2 / (4 * K2 * Q0 ^ 2) := by positivity
      have ht4 : 0 ≤ KB * (A (nxt i) - A i) ^ 2 := mul_nonneg (le_of_lt hKB) (sq_nonneg _)
      have ht5 : (2 * (2 - KB) / KB) * (Q0 * (0 : ℝ)) ^ 2 = 0 := by ring
      have hpa_div : pa i ^ 2 / (2 * KB) = 0 := by linarith
      have h2KB : (2 * KB) ≠ 0 := by linarith
      have hpa2 : pa i ^ 2 = 0 := (div_eq_zero_iff.mp hpa_div).resolve_right h2KB
      exact pow_eq_zero_iff (by norm_num : (2 : ℕ) ≠ 0) |>.mp hpa2
    · intro i
      have hi := hall i (Finset.mem_univ i)
      have ht1 : 0 ≤ ch * phbar ^ 2 := mul_nonneg (le_of_lt hch) (sq_nonneg _)
      have ht2 : 0 ≤ pa i ^ 2 / (2 * KB) := by positivity
      have ht3 : 0 ≤ (pa (nxt i) - pa i) ^ 2 / (4 * K2 * Q0 ^ 2) := by positivity
      have ht4 : 0 ≤ KB * (A (nxt i) - A i) ^ 2 := mul_nonneg (le_of_lt hKB) (sq_nonneg _)
      have ht5 : (2 * (2 - KB) / KB) * (Q0 * (0 : ℝ)) ^ 2 = 0 := by ring
      have hdA_mul : KB * (A (nxt i) - A i) ^ 2 = 0 := by linarith
      have hdA2 : (A (nxt i) - A i) ^ 2 = 0 := (mul_eq_zero.mp hdA_mul).resolve_left (ne_of_gt hKB)
      have hdA : A (nxt i) - A i = 0 := pow_eq_zero_iff (by norm_num : (2 : ℕ) ≠ 0) |>.mp hdA2
      linarith
  · rintro ⟨rfl, hpa, hdA⟩ i _
    have h1 : pa i = 0 := hpa i
    have h2 : pa (nxt i) = 0 := hpa (nxt i)
    have h3 : A (nxt i) - A i = 0 := sub_eq_zero.mpr (hdA i)
    rw [h1, h2, h3]
    ring

/-- **Mode-by-mode dispersion positivity across the SZ interval `[15/4, 7.5×10⁵]`:**
    On the 1D ring with lattice wavevector weight `kap = 4 sin²(k/2) > 0`,
    `ω²(kap) = 4 · (1/(2 K_B) + kap/(4 K₂ Q₀²)) · (K_B kap) = 2 kap + K_B kap²/(K₂ Q₀²) > 0`. -/
theorem sz_gauge_fixed_mode_omega_sq_pos
    {KB K2 Q0 kap : ℝ} (hKB : 0 < KB) (hK2 : 0 < K2) (hQ0 : Q0 ≠ 0) (hkap : 0 < kap) :
    let kEff := 1 / (2 * KB) + kap / (4 * K2 * Q0 ^ 2)
    let vEff := KB * kap
    4 * kEff * vEff = 2 * kap + (KB * kap ^ 2) / (K2 * Q0 ^ 2) ∧ 0 < 4 * kEff * vEff := by
  dsimp
  have hKBne : KB ≠ 0 := ne_of_gt hKB
  have hK2ne : K2 ≠ 0 := ne_of_gt hK2
  have hQ02 : 0 < Q0 ^ 2 := sq_pos_of_ne_zero hQ0
  have eq_form : 4 * (1 / (2 * KB) + kap / (4 * K2 * Q0 ^ 2)) * (KB * kap) =
      2 * kap + KB * kap ^ 2 / (K2 * Q0 ^ 2) := by
    field_simp [hKBne, hK2ne, hQ0]
    ring
  refine ⟨eq_form, ?_⟩
  rw [eq_form]
  have ht1 : 0 < 2 * kap := by linarith
  have ht2 : 0 < KB * kap ^ 2 / (K2 * Q0 ^ 2) := by positivity
  linarith

/-- Explicit scope boundary: 3D 6-component `q_ij`, `σ`-auxiliary channel, and
    full nonlinear `J_std` global stability are NOT claimed by this module. -/
def full_3d_nonlinear_stability_claimed : Prop := False

theorem no_full_3d_nonlinear_stability : ¬ full_3d_nonlinear_stability_claimed :=
  fun h => nomatch h

#print axioms ring_diff_sum_zero
#print axioms unfixed_khronon_compensated_D_zero
#print axioms compensated_schur_completion_SZ
#print axioms compensated_schur_SZ_neg_iff
#print axioms compensated_schur_pos_at_floor
#print axioms compensated_schur_neg_at_SZ
#print axioms unitary_khronon_dirac_bracket_ne_zero
#print axioms gauge_fixed_reduction_identity
#print axioms hPhys_nonneg
#print axioms hPhys_zero_iff
#print axioms sz_gauge_fixed_mode_omega_sq_pos
#print axioms no_full_3d_nonlinear_stability

end ResNova.AeSTH3P2GaugeFixedPositivity
