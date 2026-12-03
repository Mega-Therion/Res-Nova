/-
Provenance: promoted to Res-Nova canon by the Chyren import triage (2026-12-02).
Source: lean/Research_and_Data/04_Publications_and_Outreach/ZENODO_UPLOAD_FILES/formal_proofs/T14Constructor.lean (Chyren import quarantine: imports/chyren_2026-12-01)
Adjudication: compiler PASS against the canon pin (leanprover/lean4:v4.33.0-rc1, Mathlib 5eec30bc); axiom audit CLEAN (5/5 declarations printed; axioms within {propext, Classical.choice, Quot.sound}; no sorry).
-/

import Mathlib.Algebra.Group.Subgroup.Ker
import Mathlib.Algebra.Group.Action.Faithful
import Mathlib.Algebra.Module.Basic
import Mathlib.Data.Complex.Basic

/-!
# T14 — The constructor–holonomy correspondence (sorry-free)

This file mechanizes **Candidate T14** from
`MASTER_SYNTHESIS_HOLONOMY.md §6½` (the constructor–holonomy bridge to
Deutsch–Marletto constructor theory).

## Creation frame
The synthesis records Pattern #58: a Deutsch–Marletto *constructor* — information
that both *causes* transformations and *maintains itself* "in a cycle, staying
itself" — is exactly a loop `γ` whose parallel-transport holonomy returns every
fiber state unchanged. Marletto's *knowledge* = a trivial-holonomy loop. The prose
claim is:

> `T_γ` is constructor-theoretically **possible ⟺ Hol(γ) = 𝟙**, hence the set of
> loops admitting a self-maintaining constructor equals `ker(Hol : π₁ → G)`.

The physical content ("parallel transport acts on the fiber as `ψ ↦ Hol(γ)·ψ`")
is a *standard holonomy fact*, imported here as the modelling choice — we do NOT
prove differential geometry. What is genuinely theorem-content, and what this file
certifies, is the finite/linear-algebra core:

* **T14a** the identity-cycle task is possible (`∀ ψ, H • ψ = ψ`) iff the
  holonomy element is the identity, **given a faithful linear action**; and
* **T14b** the loops whose identity-cycle task is possible are *exactly* the
  kernel of the holonomy homomorphism.

## Honest assumptions (stated as explicit hypotheses, never axiomatized away)
* The action is a genuine `G`-module action `SMul`/`MulAction`/`DistribMulAction`
  on a fiber `V` (parallel transport is linear — the "linear action" hypothesis).
* **Faithfulness** enters T14a *only in the forward direction*: from
  "`H` fixes every state" to "`H = 1`" we need the action to be faithful
  (`FaithfulSMul`). We keep it as a typeclass hypothesis; without it the forward
  implication is false (a nontrivial `H` acting trivially would be a
  counterexample), which is precisely why the synthesis writes "G acting
  faithfully on the fiber."

## What would falsify this
Nothing empirical — this is the algebraic skeleton. The *physical* T14 (that
transport really acts as `ψ ↦ Hol(γ)·ψ`, and that constructor-theoretic
"possibility" coincides with "output = input for all ψ") is what a lab or a
differential-geometry proof would test; that leg is imported as a modelling
hypothesis and is out of scope for this file.
-/

namespace GOD_Theory.T14

/-! ### T14a — the core equivalence -/

section CoreEquivalence

variable {G V : Type*} [Monoid G] [MulAction G V]

/-- **T14a (identity direction, unconditional).** If the holonomy element is the
identity, the identity-cycle task is possible: transport leaves every state fixed.
This is the "converse" half of the synthesis claim and needs no faithfulness. -/
theorem identityCycle_of_holonomy_one {H : G} (h : H = 1) :
    ∀ ψ : V, H • ψ = ψ := by
  subst h
  intro ψ
  exact one_smul G ψ

/-- **T14a (faithful direction).** If the identity-cycle task is possible —
transport returns *every* state `ψ` unchanged — then, for a **faithful** action,
the holonomy element must be the identity. Faithfulness is the explicit
hypothesis (`FaithfulSMul`), exactly the "G acting faithfully on the fiber"
clause of the prose proof. -/
theorem holonomy_one_of_identityCycle [FaithfulSMul G V] {H : G}
    (h : ∀ ψ : V, H • ψ = ψ) : H = 1 := by
  refine eq_of_smul_eq_smul (α := V) ?_
  intro ψ
  rw [one_smul]
  exact h ψ

/-- **T14a — the constructor–holonomy core equivalence.**
For a monoid `G` acting **faithfully** on a fiber `V`, the identity-cycle task
`T_H` (transport every state unchanged) is possible **iff** the holonomy element
`H` is the identity:
`(∀ ψ, H • ψ = ψ) ↔ H = 1`. -/
theorem identityCycle_iff_holonomy_one [FaithfulSMul G V] {H : G} :
    (∀ ψ : V, H • ψ = ψ) ↔ H = 1 :=
  ⟨holonomy_one_of_identityCycle, fun h ψ => identityCycle_of_holonomy_one h ψ⟩

end CoreEquivalence

/-! ### T14a′ — the same equivalence for an honest *linear* fiber action.

To match the synthesis wording "faithful/linear action" literally, we also give
the statement where `V` is a `ℂ`-module and `G` acts by `ℂ`-linear maps
(`DistribMulAction`, plus scalar-compatibility via `SMulCommClass`). The proof is
the same core equivalence; this specialization documents that the modelling fiber
is a complex vector space, as in the manuscript. -/

section LinearFiber

variable {G V : Type*} [Monoid G] [AddCommMonoid V] [Module ℂ V]
    [DistribMulAction G V] [FaithfulSMul G V]

omit [Module ℂ V] in
/-- **T14a′.** Faithful linear action on a complex fiber `V`: the identity-cycle
task is possible iff the holonomy element is the identity. -/
theorem identityCycle_iff_holonomy_one_linear {H : G} :
    (∀ ψ : V, H • ψ = ψ) ↔ H = 1 :=
  identityCycle_iff_holonomy_one

end LinearFiber

/-! ### T14b — the kernel identification -/

section KernelIdentification

variable {Γ G V : Type*} [Group Γ] [Group G] [MulAction G V] [FaithfulSMul G V]

/-- **T14b — the constructor set = `ker Hol`.**
Model `π₁(M)` as an arbitrary group `Γ` and let `Hol : Γ →* G` be the holonomy
homomorphism into a group `G` acting **faithfully** on the fiber `V`. Then the set
of loops whose identity-cycle task is possible — i.e. whose holonomy fixes every
fiber state — is *exactly* the kernel of `Hol`:

`{ γ | ∀ ψ, (Hol γ) • ψ = ψ } = (Hol.ker : Set Γ)`.

This is "a self-maintaining constructor exists for γ ⟺ γ ∈ ker Hol": Marletto's
*knowledge* is the constructor-theoretic name for a trivial-holonomy loop. -/
theorem constructorSet_eq_kernel (Hol : Γ →* G) :
    { γ : Γ | ∀ ψ : V, (Hol γ) • ψ = ψ } = (Hol.ker : Set Γ) := by
  ext γ
  simp only [Set.mem_setOf_eq, SetLike.mem_coe, MonoidHom.mem_ker]
  exact identityCycle_iff_holonomy_one

end KernelIdentification

end GOD_Theory.T14
