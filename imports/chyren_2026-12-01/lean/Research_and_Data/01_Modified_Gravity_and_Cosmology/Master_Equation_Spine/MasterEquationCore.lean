import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Tactic.TypeStar
import MuStdUniqueness

/-!
# MasterEquationCore: typed spine for the master equation (v0.3)

Origin: Manus, `MasterEquationSpec v0.1` (BLK-216, 2026-10-13). Repaired and adopted by Claude Code CLI on
RY's instruction the same day. v0.1 did not compile and its gates accepted any proposition; this version
compiles against Res-Nova's Lean project and a gate is passed only by supplying a proof.

This file is a scaffold. It defines interfaces and proof obligations. It does not claim a complete covariant
field theory or any physical identification. It is not a target of Res-Nova's proof gate.

What the two theorems bind:

* `aqual_std`: the constitutive contract `F′(x) = x · μ(x)` is met by Res-Nova's `mu_std` and `F_std`.
  The proof is Res-Nova's `theorem_A_constitutive`; nothing new is proved here. Its role is non-vacuity:
  the contract has a real inhabitant.
* `gates_need_proofs`: a `GatesPassed` record yields a proof of each of its six claims. The content is that
  the record cannot be built without them.

Compile from Res-Nova's Lean project: `lake env lean <this file>` in `Res-Nova/05_lean_formalization`.
-/

namespace MasterEquation

/-- The sector in which a term lives. -/
inductive Sector
  | gravity | scalar | gauge | matter | geometry | spectral | observation
  deriving DecidableEq, Repr

/-- Epistemic status, following Res-Nova's tier legend. -/
inductive Status
  | proved            -- [P] a named Lean theorem proves the claim
  | derived           -- [D] derived or computed, reproducible
  | cited             -- [C] established result from the literature
  | empiricalInput    -- [E] measured or fitted
  | modelAssumption   -- [A] adopted, not derived
  | open              -- [O] conjecture or unproved identification
  | withdrawn         -- [X] retired
  deriving DecidableEq, Repr

/-- Field identifiers for the first layer. -/
inductive FieldId
  | metric | scalar | vector | connection | matter | auxiliary
  deriving DecidableEq, Repr

/-- A term before it is given an analytic representation. -/
structure TermSpec where
  id          : String
  sector      : Sector
  status      : Status
  field       : FieldId
  description : String
  deriving Repr

variable {Config : Type*}

/-- Which fields a configuration space carries, and which configurations are admissible. -/
structure Configuration (Config : Type*) where
  fieldPresent : FieldId → Prop
  admissible   : Config → Prop

/-- A declared symmetry. It must carry a proof that it maps admissible configurations to admissible ones. -/
structure Symmetry (K : Configuration Config) where
  name : String
  acts : Config → Config
  preserves_admissible : ∀ c, K.admissible c → K.admissible (acts c)

/-- An action density. Integration and measure belong to a later layer. -/
structure ActionDensity (Config : Type*) where
  name   : String
  sector : Sector
  value  : Config → ℝ

/-- A variational contract ties a field equation to an action through a criticality predicate.
`critical c` is to be instantiated as "the first variation of the action vanishes at `c`"; the contract then
states that, under `hypotheses`, criticality is equivalent to the field equation. -/
structure VariationalContract (Config : Type*) where
  action     : ActionDensity Config
  critical   : Config → Prop
  residual   : Config → ℝ
  hypotheses : Prop
  derives    : hypotheses → ∀ c, critical c ↔ residual c = 0

/-- The AQUAL constitutive convention: `F′(x) = x · μ(x)`. -/
def AQUALConvention (μ F : ℝ → ℝ) : Prop :=
  ∀ x, HasDerivAt F (x * μ x) x

/-- The convention is met by Res-Nova's `mu_std` and `F_std` (its `theorem_A_constitutive`). -/
theorem aqual_std :
    AQUALConvention ResNova.MuStdUniqueness.mu_std ResNova.MuStdUniqueness.F_std :=
  ResNova.MuStdUniqueness.theorem_A_constitutive

/-- A Legendre contract: a primal function, its conjugate, the domain, and a proof of the duality relation
`conjugate (primal′ x) = x · primal′ x − primal x` on the domain. -/
structure LegendreContract where
  primal    : ℝ → ℝ
  primal'   : ℝ → ℝ
  conjugate : ℝ → ℝ
  domain    : Set ℝ
  deriv_ok  : ∀ x ∈ domain, HasDerivAt primal (primal' x) x
  duality   : ∀ x ∈ domain, conjugate (primal' x) = x * primal' x - primal x

/-- A typed map from configurations to one observable, with the target it is compared against. -/
structure ObservationMap (Config : Type*) where
  name             : String
  observe          : Config → ℝ
  uncertaintyModel : String
  empiricalTarget  : String

/-- A sector interface: assumptions, and a proof that inputs are carried to outputs under them. -/
structure SectorInterface (Config : Type*) where
  name        : String
  assumptions : Prop
  input       : Config → Prop
  output      : Config → Prop
  compatible  : assumptions → ∀ c, input c → output c

/-- The full specification: configuration data, terms, the action density and declared symmetries. -/
structure MasterEquationSpec (Config : Type*) where
  configuration : Configuration Config
  terms         : List TermSpec
  density       : ActionDensity Config
  symmetries    : List (Symmetry configuration)

/-- G0: no term has an empty identifier or description, and the density is named. -/
def CanonicalSpec (S : MasterEquationSpec Config) : Prop :=
  S.density.name ≠ "" ∧ ∀ t ∈ S.terms, t.id ≠ "" ∧ t.description ≠ ""

/-- G1: every retained term lives on a declared field. -/
def TypedCore (S : MasterEquationSpec Config) : Prop :=
  ∀ t ∈ S.terms, S.configuration.fieldPresent t.field

/-- G5, coverage part: every empirical target has an observation map. -/
def ObservableCoverage (maps : List (ObservationMap Config)) (targets : List String) : Prop :=
  ∀ target ∈ targets, ∃ m ∈ maps, m.empiricalTarget = target

/-- The six gate claims G0 to G5, as propositions about one specification. -/
structure GateClaims where
  g0_canonical          : Prop
  g1_typed              : Prop
  g2_variational        : Prop
  g3_stabilityCausality : Prop
  g4_limits             : Prop
  g5_observables        : Prop

/-- A gate record is passed only by supplying a proof of each claim. -/
structure GatesPassed (G : GateClaims) where
  h0 : G.g0_canonical
  h1 : G.g1_typed
  h2 : G.g2_variational
  h3 : G.g3_stabilityCausality
  h4 : G.g4_limits
  h5 : G.g5_observables

/-- The claims attached to a specification: G0 and G1 are fixed by the specification itself; G2 to G5 are
supplied as propositions by the modules that state them. -/
def gateClaims (S : MasterEquationSpec Config) (g2 g3 g4 g5 : Prop) : GateClaims :=
  { g0_canonical := CanonicalSpec S, g1_typed := TypedCore S,
    g2_variational := g2, g3_stabilityCausality := g3, g4_limits := g4, g5_observables := g5 }

/-- Passing the gates gives a proof of every claim, including G0 and G1 of the specification. -/
theorem gates_need_proofs (S : MasterEquationSpec Config) (g2 g3 g4 g5 : Prop)
    (h : GatesPassed (gateClaims S g2 g3 g4 g5)) :
    CanonicalSpec S ∧ TypedCore S ∧ g2 ∧ g3 ∧ g4 ∧ g5 :=
  ⟨h.h0, h.h1, h.h2, h.h3, h.h4, h.h5⟩


/-! ## First instance: the constitutive layer at one point (G0, G1 and a pointwise G2)

Configuration space `ℝ`: the dimensionless field strength `x`. The action is `F_std x - g * x` for a source
strength `g`. This is the algebraic layer only: no fields over spacetime, no integral, no metric. What it
binds: the contracts above have a real inhabitant, and the constitutive equation `x * mu_std x = g` is exactly
the criticality of that action. -/

section Constitutive

open ResNova.MuStdUniqueness

/-- The pointwise action `F_std x - g * x`. -/
noncomputable def pointAction (g : ℝ) : ActionDensity ℝ :=
  { name := "F_std(x) - g*x", sector := Sector.scalar, value := fun x => F_std x - g * x }

/-- Its derivative at `x` is `x * mu_std x - g`. -/
theorem pointAction_hasDerivAt (g x : ℝ) :
    HasDerivAt (pointAction g).value (x * mu_std x - g) x := by
  have h : HasDerivAt (fun y => F_std y - g * y) (x * mu_std x - g * 1) x :=
    (theorem_A_constitutive x).sub ((hasDerivAt_id' x).const_mul g)
  simpa [pointAction, mul_one] using h

/-- The variational contract of the constitutive layer: no extra hypotheses. -/
noncomputable def constitutiveContract (g : ℝ) : VariationalContract ℝ :=
  { action := pointAction g
    critical := fun x => HasDerivAt (pointAction g).value 0 x
    residual := fun x => x * mu_std x - g
    hypotheses := True
    derives := fun _ x =>
      ⟨fun h => (pointAction_hasDerivAt g x).unique h,
       fun h => by have h' := pointAction_hasDerivAt g x; rwa [h] at h'⟩ }

/-- Pointwise G2: `x` is a critical point of `F_std x - g * x` exactly when `x * mu_std x = g`. -/
theorem constitutive_critical_iff (g x : ℝ) :
    (constitutiveContract g).critical x ↔ x * mu_std x = g := by
  rw [(constitutiveContract g).derives trivial x]
  exact sub_eq_zero

/-- The configuration data: one scalar field; admissible means `0 ≤ x`. -/
def constitutiveConfiguration : Configuration ℝ :=
  { fieldPresent := fun f => f = FieldId.scalar, admissible := fun x => 0 ≤ x }

/-- The one-term specification of the constitutive layer (ledger row `ME-SCAL-002`). -/
noncomputable def constitutiveSpec (g : ℝ) : MasterEquationSpec ℝ :=
  { configuration := constitutiveConfiguration
    terms := [⟨"ME-SCAL-002", Sector.scalar, Status.proved, FieldId.scalar, "F_std'(x) = x * mu_std(x)"⟩]
    density := pointAction g
    symmetries := [] }

/-- G0 holds for the constitutive specification. -/
theorem constitutive_g0 (g : ℝ) : CanonicalSpec (constitutiveSpec g) := by
  refine ⟨?_, ?_⟩
  · show "F_std(x) - g*x" ≠ ""
    decide
  · intro t ht
    have ht' : t = ⟨"ME-SCAL-002", Sector.scalar, Status.proved, FieldId.scalar, "F_std'(x) = x * mu_std(x)"⟩ := by
      simpa [constitutiveSpec] using ht
    subst ht'
    exact ⟨by decide, by decide⟩

/-- G1 holds for the constitutive specification. -/
theorem constitutive_g1 (g : ℝ) : TypedCore (constitutiveSpec g) := by
  intro t ht
  have ht' : t = ⟨"ME-SCAL-002", Sector.scalar, Status.proved, FieldId.scalar, "F_std'(x) = x * mu_std(x)"⟩ := by
    simpa [constitutiveSpec] using ht
  subst ht'
  rfl

end Constitutive

end MasterEquation
