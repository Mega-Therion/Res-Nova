import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith

/-!
# Sovereign Governor — Formal State Machine, Non-Decryption & Watcher Game

Formalizes the verifiable invariants of *Untitled Essay #2* (*B.C. — A.D.*):
1. **Fail-closed §4.6 state machine:** unilateral hardware auto-halt on objective
   cryptographic faults, mandatory fail-closed `SHATTER` on `Δt_forensic` timeout/refusal,
   and no unilateral path to `CLEARED` or `RESEATED`.
2. **Empty decryption domain (§4.3):** no key role in the Governor taxonomy authorizes
   decryption (`K_dec` is absent, not shared).
3. **2-of-3 corroboration boundary (§4.1, §6):** one false accuser cannot brick a vertex,
   while two colluding vertices satisfy discretionary corroboration.
4. **Watcher Game inequality (§5):** exact equivalence
   `U_cooperate > U_defect ↔ q > (D - C) / (D + L + V + S)` under `D + L + V + S > 0`,
   plus the `C ≥ D` vacuity edge.

Admit-free with zero unfinished proof terms. Note: this checks the discrete protocol
logic and payoff algebra; equilibrium dynamics, `q_pre`, and physical all-channel
containment remain empirical/institutional boundaries outside the kernel.
-/

namespace ResNova.SovereignGovernor

/-! ## 1. Fail-Closed State Machine (§4.6) -/

inductive GovState where
  | normal
  | suspect
  | bricked
  | forensicOpen
  | twoPartyAuditShattered
  | captured
  | shattered
  | cleared
  | reseated
  deriving DecidableEq, Repr

inductive GovEvent where
  | objectiveFault
  | twoOfThreeAnomaly
  | tripartiteKeyTurn
  | forensicTimeoutOrRefusal
  | clearFinding
  | captureEvidence
  | shatterAfterCapture
  | reseatAfterShatter
  deriving DecidableEq, Repr

def step (s : GovState) (e : GovEvent) : GovState :=
  match s, e with
  | .normal, .objectiveFault => .bricked
  | .suspect, .objectiveFault => .bricked
  | .normal, .twoOfThreeAnomaly => .suspect
  | .suspect, .twoOfThreeAnomaly => .bricked
  | .bricked, .tripartiteKeyTurn => .forensicOpen
  | .bricked, .forensicTimeoutOrRefusal => .twoPartyAuditShattered
  | .forensicOpen, .clearFinding => .cleared
  | .forensicOpen, .captureEvidence => .captured
  | .captured, .shatterAfterCapture => .shattered
  | .shattered, .reseatAfterShatter => .reseated
  | _, _ => s

theorem objective_fault_fail_closed (s : GovState)
    (hs : s = .normal ∨ s = .suspect) :
    step s .objectiveFault = .bricked := by
  rcases hs with rfl | rfl <;> rfl

theorem timeout_forces_shatter :
    step .bricked .forensicTimeoutOrRefusal = .twoPartyAuditShattered := rfl

theorem no_unilateral_clear_from_bricked_or_suspect (s : GovState) (e : GovEvent)
    (hs : s = .bricked ∨ s = .suspect) :
    step s e ≠ .cleared ∧ step s e ≠ .reseated := by
  rcases hs with rfl | rfl <;> cases e <;> decide

theorem cleared_only_from_forensic_open (s : GovState) (e : GovEvent)
    (hs : s ≠ .cleared) (hnext : step s e = .cleared) :
    s = .forensicOpen ∧ e = .clearFinding := by
  cases s <;> cases e <;> simp [step] at hnext
  · exact ⟨rfl, rfl⟩
  all_goals exact absurd rfl hs

/-! ## 2. Empty Decryption Domain (§4.3) -/

inductive KeyRole where
  | ctrl
  | out
  | att
  | forensic
  | recovery
  deriving DecidableEq, Repr

def authorizesDecryption : KeyRole → Bool
  | _ => false

theorem no_decryption_role_exists (r : KeyRole) :
    authorizesDecryption r = false := by
  cases r <;> rfl

/-! ## 3. Two-of-Three Corroboration & Collusion Boundary (§4.1, §6) -/

def voteCount (vA vB vC : Bool) : ℕ :=
  (if vA then 1 else 0) + (if vB then 1 else 0) + (if vC then 1 else 0)

def discretionaryCorroborated (vA vB vC : Bool) : Prop :=
  voteCount vA vB vC ≥ 2

theorem single_accuser_cannot_brick (vA vB vC : Bool)
    (h1 : (vA = true ∧ vB = false ∧ vC = false) ∨
          (vA = false ∧ vB = true ∧ vC = false) ∨
          (vA = false ∧ vB = false ∧ vC = true)) :
    ¬ discretionaryCorroborated vA vB vC := by
  rcases h1 with ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl⟩ <;>
    simp [discretionaryCorroborated, voteCount]

theorem two_colluders_satisfy_corroboration (vA vB vC : Bool)
    (h2 : (vA = true ∧ vB = true) ∨ (vA = true ∧ vC = true) ∨ (vB = true ∧ vC = true)) :
    discretionaryCorroborated vA vB vC := by
  rcases h2 with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · cases vC <;> simp [discretionaryCorroborated, voteCount]
  · cases vB <;> simp [discretionaryCorroborated, voteCount]
  · cases vA <;> simp [discretionaryCorroborated, voteCount]

/-! ## 4. Watcher Game Threshold Inequality (§5) -/

noncomputable def U_cooperate (V S : ℝ) : ℝ := V + S

noncomputable def U_defect (D q L C V S : ℝ) : ℝ :=
  (1 - q) * (D + V + S) - q * L - C

theorem cooperation_dominates_iff (D q L C V S : ℝ)
    (hdenom : 0 < D + L + V + S) :
    U_cooperate V S > U_defect D q L C V S ↔ q > (D - C) / (D + L + V + S) := by
  unfold U_cooperate U_defect
  have hne : D + L + V + S ≠ 0 := hdenom.ne'
  constructor
  · intro h
    have hmul : q * (D + L + V + S) > D - C := by linarith
    exact (div_lt_iff₀ hdenom).mpr (by linarith)
  · intro hq
    have hmul : D - C < q * (D + L + V + S) := (div_lt_iff₀ hdenom).mp hq
    linarith

theorem vacuity_when_cost_exceeds_payoff (D q L C V S : ℝ)
    (hdenom : 0 < D + L + V + S) (hq : 0 < q) (hCD : D ≤ C) :
    U_cooperate V S > U_defect D q L C V S := by
  rw [cooperation_dominates_iff D q L C V S hdenom]
  have hnum : D - C ≤ 0 := sub_nonpos.mpr hCD
  have hdiv : (D - C) / (D + L + V + S) ≤ 0 := div_nonpos_of_nonpos_of_nonneg hnum hdenom.le
  linarith

#print axioms objective_fault_fail_closed
#print axioms timeout_forces_shatter
#print axioms no_unilateral_clear_from_bricked_or_suspect
#print axioms cleared_only_from_forensic_open
#print axioms no_decryption_role_exists
#print axioms single_accuser_cannot_brick
#print axioms two_colluders_satisfy_corroboration
#print axioms cooperation_dominates_iff
#print axioms vacuity_when_cost_exceeds_payoff

end ResNova.SovereignGovernor
