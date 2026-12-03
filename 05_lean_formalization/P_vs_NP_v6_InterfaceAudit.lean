/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/03_Formal_and_Lean/formal/proofs/P_vs_NP_v6_InterfaceAudit.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (8/8 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

def Language := List Bool → Prop

-- (1) `extensional` is provable for ANY value function (funext + propext)
theorem extensional_free (value : Language → Int) :
    ∀ {L K : Language}, (∀ x, L x ↔ K x) → value L = value K := by
  intro L K h
  have : L = K := funext fun x => propext (h x)
  rw [this]

structure LanguageObstruction (InP : Language → Prop) where
  value : Language → Int
  extensional : ∀ {L K : Language}, (∀ x, L x ↔ K x) → value L = value K
  vanishesOnP : ∀ L, InP L → value L = 0

-- (2) A LanguageObstruction exists for ANY InP, and it is nonzero on L iff ¬ InP L
noncomputable def indicator (InP : Language → Prop) (L : Language) : Int :=
  by classical exact if InP L then 0 else 1

noncomputable def trivialObstruction (InP : Language → Prop) : LanguageObstruction InP where
  value := indicator InP
  extensional := extensional_free (indicator InP)
  vanishesOnP L h := by classical simp [indicator, h]

theorem trivialObstruction_nonzero_iff (InP : Language → Prop) (L : Language) :
    (trivialObstruction InP).value L ≠ 0 ↔ ¬ InP L := by
  classical
  by_cases h : InP L <;> simp [trivialObstruction, indicator, h]

-- (3) encodeNat as written is not prefix-free: encodeNat 0 is a prefix of encodeNat 1
def encodeNat (n : Nat) : List Bool :=
  match n with
  | 0 => [false]
  | n + 1 => (n % 2 == 1) :: encodeNat (n / 2)

example : encodeNat 0 = [false] := by simp [encodeNat]
example : encodeNat 1 = [false, false] := by simp [encodeNat]
example : encodeNat 3 = [false, false, false] := by simp [encodeNat]

-- (4) MachineObstruction with `flat` as a field: the zero function satisfies it,
--     so WitnessIndependence / SemanticExtensionality hold trivially.
structure MachineObstruction (W : Language → Type) where
  value : ∀ {L : Language}, W L → Int
  flat : ∀ {L : Language} (w : W L), value w = 0

def zeroMachine (W : Language → Type) : MachineObstruction W := ⟨fun _ => 0, fun _ => rfl⟩

theorem witnessIndependence_free (W : Language → Type) (O : MachineObstruction W)
    {L : Language} (w1 w2 : W L) : O.value w1 = O.value w2 := by
  rw [O.flat w1, O.flat w2]

#print axioms trivialObstruction_nonzero_iff
