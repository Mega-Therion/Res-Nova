/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/03_Formal_and_Lean/formal/proofs/P_vs_NP_HolonomyNoGo.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (6/6 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

/-!
# Computational holonomy: two no-go lemmas (2026-10-08)

(A) Deterministic route. A halting deterministic run visits configurations
c₀ → c₁ → … → cₙ, all distinct, so its configuration graph is the path
0 — 1 — … — n (after indexing configurations in visit order). On that graph,
every closed walk has zero holonomy for every antisymmetric integer cochain.
This holds for EVERY halting deterministic machine, polynomial-time or not,
including exponential-time SAT deciders. So "holonomy vanishes on
deterministic deciders" carries no information about polynomial time, and an
invariant read off deterministic configuration graphs cannot separate SAT.

(B) Nondeterministic route. If the witnesses for a language are closed under a
padding operation that shifts the invariant by a fixed k ≠ 0 (for example,
splicing in a reconverging branch with a non-exact cochain, which any machine
for any language admits), the invariant cannot be witness-independent.
-/

namespace HolonomyNoGo

/-- Holonomy of a walk: sum of edge weights along consecutive vertices. -/
def integrate (ω : Nat → Nat → Int) : List Nat → Int
  | [] => 0
  | [_] => 0
  | u :: v :: t => ω u v + integrate ω (v :: t)

/-- A walk on the path graph: consecutive vertices differ by exactly 1. -/
def PathWalk : List Nat → Prop
  | [] => True
  | [_] => True
  | u :: v :: t => (v = u + 1 ∨ u = v + 1) ∧ PathWalk (v :: t)

/-- Potential along the path: φ(i) = Σ_{j<i} ω(j, j+1). -/
def φ (ω : Nat → Nat → Int) : Nat → Int
  | 0 => 0
  | i + 1 => φ ω i + ω i (i + 1)

theorem edge_exact (ω : Nat → Nat → Int) (anti : ∀ u v, ω u v = - ω v u)
    (u v : Nat) (h : v = u + 1 ∨ u = v + 1) : ω u v = φ ω v - φ ω u := by
  rcases h with h | h
  · subst h; simp only [φ]; omega
  · subst h; rw [anti]; simp only [φ]; omega

/-- On the path graph, every antisymmetric cochain is exact: holonomy of a walk
    is φ(last) − φ(first). -/
theorem integrate_eq (ω : Nat → Nat → Int) (anti : ∀ u v, ω u v = - ω v u) :
    ∀ (u : Nat) (t : List Nat), PathWalk (u :: t) →
      integrate ω (u :: t) = φ ω ((u :: t).getLast (by simp)) - φ ω u
  | u, [], _ => by simp [integrate]
  | u, v :: t, ⟨hstep, hrest⟩ => by
      have ih := integrate_eq ω anti v t hrest
      have he := edge_exact ω anti u v hstep
      simp only [integrate, List.getLast_cons_cons] at *
      rw [ih, he]; omega

/-- (A) Every closed walk on a deterministic run's path graph has zero holonomy,
    for every antisymmetric cochain. No time bound is used. -/
theorem deterministic_holonomy_zero (ω : Nat → Nat → Int)
    (anti : ∀ u v, ω u v = - ω v u) (u : Nat) (t : List Nat)
    (hw : PathWalk (u :: t)) (hclosed : (u :: t).getLast (by simp) = u) :
    integrate ω (u :: t) = 0 := by
  rw [integrate_eq ω anti u t hw, hclosed]; omega

/-- (B) Padding no-go: an invariant on witnesses that a padding operation shifts
    by k ≠ 0 is not witness-independent. -/
theorem padding_nogo {W : Type} (value : W → Int) (pad : W → W) (k : Int)
    (hk : k ≠ 0) (hshift : ∀ w, value (pad w) = value w + k) (w : W) :
    ¬ (∀ w₁ w₂ : W, value w₁ = value w₂) := by
  intro hind
  have := hind (pad w) w
  rw [hshift] at this
  omega

end HolonomyNoGo

#print axioms HolonomyNoGo.deterministic_holonomy_zero
#print axioms HolonomyNoGo.padding_nogo
