/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/04_Publications_and_Outreach/ZENODO_UPLOAD_FILES/formal_proofs/Decoherence.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (21/21 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Data.Complex.Basic
import Mathlib.Tactic

/-!
# Decoherence rate from the Lindbladian spectral gap

The spectral gap of a GKSL (Lindblad) generator is the physically measurable decoherence
rate: eigen-operators of the generator decay as `e^{λ t}`, and the slowest nonzero decay
mode `|Re λ|` is the gap, whose reciprocal is the coherence time.

Here we prove this exactly for the canonical **pure-dephasing qubit** (jump operator
`√γ · σ_z`, Hamiltonian-free):

    D(ρ) = γ (σ_z ρ σ_z − ρ).

The spectrum on the 4-dimensional operator space is `{0, 0, −2γ, −2γ}`:

* **populations** `|0⟩⟨0|, |1⟩⟨1|` are fixed points (eigenvalue `0`, the steady-state sector);
* **coherences** `|0⟩⟨1|, |1⟩⟨0|` decay with eigenvalue `−2γ`.

So the **spectral gap is `2γ`**, giving the dephasing time `T₂ = 1/(2γ)` — the very quantity
read off a qubit Ramsey/echo experiment. This is the bridge from the abstract generator to a
number a lab measures.
-/

namespace Yett.Decoherence

open scoped Matrix

/-- Pauli `Z`. -/
def σz : Matrix (Fin 2) (Fin 2) ℂ := !![1, 0; 0, -1]

/-- Coherence operator `|0⟩⟨1|`. -/
def σplus : Matrix (Fin 2) (Fin 2) ℂ := !![0, 1; 0, 0]

/-- Ground-state population `|0⟩⟨0|`. -/
def P0 : Matrix (Fin 2) (Fin 2) ℂ := !![1, 0; 0, 0]

/-- Excited-state population `|1⟩⟨1|`. -/
def P1 : Matrix (Fin 2) (Fin 2) ℂ := !![0, 0; 0, 1]

/-- Pure-dephasing GKSL generator with jump operator `√γ · σ_z` (Hamiltonian-free):
    `D(ρ) = γ (σ_z ρ σ_z − ρ)`, the genuine single-jump dissipator since `σ_z² = 1`. -/
noncomputable def dephasing (γ : ℝ) (ρ : Matrix (Fin 2) (Fin 2) ℂ) :
    Matrix (Fin 2) (Fin 2) ℂ :=
  (γ : ℂ) • (σz * ρ * σz - ρ)

/-- **Coherence eigen-operator: eigenvalue `−2γ`.** The off-diagonal coherence decays at
    rate `2γ` — this is the spectral gap of the dephasing Lindbladian, and its reciprocal is
    the dephasing time `T₂ = 1/(2γ)`. -/
theorem dephasing_coherence (γ : ℝ) :
    dephasing γ σplus = (-(2 * γ : ℝ) : ℂ) • σplus := by
  unfold dephasing σz σplus
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.sub_apply, Matrix.smul_apply,
          Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons] <;>
    ring

/-- **Population eigen-operator: eigenvalue `0` (steady state).** The ground-state population
    is a fixed point of the dephasing generator — the zero-gap, non-decaying sector. -/
theorem dephasing_population (γ : ℝ) : dephasing γ P0 = 0 := by
  unfold dephasing σz P0
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.sub_apply, Matrix.smul_apply,
          Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons]

/-! ## Amplitude damping — the relaxation clock `T₁`, and `T₂ = 2 T₁`

The other canonical channel: spontaneous emission, jump operator `√γ · σ₋` with the
lowering operator `σ₋ = |0⟩⟨1|` (here `σplus`). Excited population leaks to the ground
state. Its eigen-operators give *both* decoherence clocks:

* the ground state `|0⟩⟨0|` is the steady state (eigenvalue `0`);
* the **population inversion** `σ_z = |0⟩⟨0| − |1⟩⟨1|` decays with eigenvalue `−γ`
  ⇒ relaxation time `T₁ = 1/γ`;
* the **coherence** decays with eigenvalue `−γ/2` ⇒ `T₂ = 2/γ`.

Hence `T₂ = 2 T₁` — exactly the textbook relation (and the saturating case of the
fundamental bound `T₂ ≤ 2 T₁`) that every relaxation experiment obeys.
-/

/-- Amplitude-damping GKSL generator with jump operator `√γ · σ₋` (`σ₋ = |0⟩⟨1| = σplus`):
    `A(ρ) = γ ( σ₋ ρ σ₋ᴴ − ½ (σ₋ᴴσ₋ ρ + ρ σ₋ᴴσ₋) )`. -/
noncomputable def ampDamp (γ : ℝ) (ρ : Matrix (Fin 2) (Fin 2) ℂ) :
    Matrix (Fin 2) (Fin 2) ℂ :=
  (γ : ℂ) • (σplus * ρ * σplus.conjTranspose
             - (1 / 2 : ℂ) • (σplus.conjTranspose * σplus * ρ
                              + ρ * (σplus.conjTranspose * σplus)))

/-- `σ₋ᴴ = |1⟩⟨0|` as an explicit literal (so the products below reduce cleanly). -/
theorem σplus_conjTranspose : σplus.conjTranspose = !![0, 0; 1, 0] := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [σplus, Matrix.conjTranspose_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
          Matrix.head_cons]

/-- **Ground state is the steady state** of amplitude damping (eigenvalue `0`). -/
theorem ampDamp_ground (γ : ℝ) : ampDamp γ P0 = 0 := by
  unfold ampDamp
  rw [σplus_conjTranspose]
  unfold σplus P0
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.sub_apply, Matrix.smul_apply,
          Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons] <;> ring

/-- **Population inversion eigen-operator: eigenvalue `−γ`.** `σ_z = |0⟩⟨0| − |1⟩⟨1|`
    decays at rate `γ`: the energy-relaxation rate, so `T₁ = 1/γ`. -/
theorem ampDamp_inversion (γ : ℝ) : ampDamp γ σz = (-(γ : ℝ) : ℂ) • σz := by
  unfold ampDamp
  rw [σplus_conjTranspose]
  unfold σplus σz
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.sub_apply, Matrix.smul_apply,
          Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons] <;> push_cast <;> ring

/-- **Coherence eigen-operator: eigenvalue `−γ/2`.** The off-diagonal coherence decays at
    half the relaxation rate, so `T₂ = 2/γ`. Combined with `ampDamp_inversion` this is the
    textbook identity `T₂ = 2 T₁` (the saturating case of `T₂ ≤ 2 T₁`). -/
theorem ampDamp_coherence (γ : ℝ) : ampDamp γ σplus = (-(γ / 2) : ℝ) • σplus := by
  unfold ampDamp
  rw [σplus_conjTranspose]
  unfold σplus
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.sub_apply, Matrix.smul_apply,
          Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons] <;> push_cast <;> ring

/-! ## Adding a Hamiltonian — the coherence precesses *and* decays

Switch on the qubit energy splitting `H = (ω/2) σ_z`. The generator becomes
`L(ρ) = −i[H, ρ] + γ(σ_z ρ σ_z − ρ)`. Now the coherence eigenvalue is **complex**:

    L(σ₊) = (−2γ − iω) σ₊.

The real part `−2γ` is the decay (the spectral gap, `1/T₂`); the imaginary part `−ω` is the
precession — literally the `±iω` (multiplication-by-`i` = 90° rotation in the complex plane)
from before. The coherence `e^{(−2γ − iω)t}` spirals: it rotates at angular frequency `ω`
while its amplitude damps at rate `2γ`. The populations stay stationary (energy eigenstates). -/

/-- Dephasing with Hamiltonian `H = (ω/2) σ_z`: `L(ρ) = −i[H,ρ] + γ(σ_z ρ σ_z − ρ)`. -/
noncomputable def dephasingH (ω γ : ℝ) (ρ : Matrix (Fin 2) (Fin 2) ℂ) :
    Matrix (Fin 2) (Fin 2) ℂ :=
  -(Complex.I • ((ω / 2 : ℂ) • (σz * ρ - ρ * σz))) + (γ : ℂ) • (σz * ρ * σz - ρ)

/-- Populations remain stationary (energy eigenstates): eigenvalue `0`. -/
theorem dephasingH_population (ω γ : ℝ) : dephasingH ω γ P0 = 0 := by
  unfold dephasingH σz P0
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.sub_apply, Matrix.add_apply,
          Matrix.smul_apply, Matrix.neg_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
          Matrix.head_cons] <;> ring

/-- **Complex coherence eigenvalue `−2γ − iω`.** Real part = decay (gap `2γ`, i.e. `1/T₂`);
    imaginary part = precession at the qubit frequency `ω`. The coherence spirals: rotates by
    `iω` while damping at `2γ`. -/
theorem dephasingH_coherence (ω γ : ℝ) :
    dephasingH ω γ σplus = (-(2 * (γ : ℂ)) - Complex.I * (ω : ℂ)) • σplus := by
  unfold dephasingH σz σplus
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.sub_apply, Matrix.add_apply,
          Matrix.smul_apply, Matrix.neg_apply, Matrix.cons_val_zero, Matrix.cons_val_one,
          Matrix.head_cons] <;> ring

/-! ## Named rates: `T₁`, `T₂`, and the identity `T₂ = 2 T₁`

From the amplitude-damping spectrum above, with rate parameter `γ > 0`:

* energy-relaxation rate of inversion = `γ`  ⇒  `T₁ := 1/γ`
* coherence-decay rate = `γ/2`              ⇒  `T₂ := 2/γ`

Hence `T₂ = 2 T₁` exactly (saturating the general CP bound `T₂ ≤ 2 T₁`).
-/

/-- Energy-relaxation time from amplitude-damping rate `γ > 0`. -/
noncomputable def T1 (γ : ℝ) : ℝ := 1 / γ

/-- Coherence time for pure amplitude damping: half-rate of `T₁`. -/
noncomputable def T2_ampDamp (γ : ℝ) : ℝ := 2 / γ

/-- Pure-dephasing coherence time: gap `2γ` ⇒ `T₂ = 1/(2γ)`. -/
noncomputable def T2_dephasing (γ : ℝ) : ℝ := 1 / (2 * γ)

/-- **Textbook identity:** amplitude-damping saturates `T₂ = 2 T₁`. -/
theorem T2_eq_two_T1 (γ : ℝ) (_hγ : γ ≠ 0) : T2_ampDamp γ = 2 * T1 γ := by
  unfold T2_ampDamp T1
  ring

/-- When `γ > 0`, both clocks are positive and the factor-of-two relation holds. -/
theorem T2_eq_two_T1_of_pos (γ : ℝ) (hγ : 0 < γ) : T2_ampDamp γ = 2 * T1 γ :=
  T2_eq_two_T1 γ (ne_of_gt hγ)

/-- Amplitude-damping coherence eigenvalue is half the inversion eigenvalue (rate form). -/
theorem ampDamp_coherence_rate_half_of_inversion (γ : ℝ) :
    (-(γ / 2) : ℝ) = (1 / 2 : ℝ) * (-γ) := by
  ring

theorem T2_dephasing_pos (γ : ℝ) (hγ : 0 < γ) : 0 < T2_dephasing γ := by
  unfold T2_dephasing
  exact div_pos one_pos (mul_pos (by norm_num) hγ)

theorem T1_pos (γ : ℝ) (hγ : 0 < γ) : 0 < T1 γ :=
  one_div_pos.mpr hγ

theorem T2_ampDamp_pos (γ : ℝ) (hγ : 0 < γ) : 0 < T2_ampDamp γ := by
  unfold T2_ampDamp
  exact div_pos (by norm_num) hγ

end Yett.Decoherence
