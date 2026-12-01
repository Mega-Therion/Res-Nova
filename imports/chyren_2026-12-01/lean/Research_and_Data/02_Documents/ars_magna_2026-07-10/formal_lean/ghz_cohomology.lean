/-
  GHZ Contextuality — the cohomological layer, done honestly.
  Companion to ghz_t13.lean.  Pure Lean 4 core; compiles; no fictional imports.

  STATUS LEDGER (every claim's true epistemic state — nothing faked in either direction):

    [PROVEN]      kernel-checked here, axiom-free (`decide`): the concrete ℤ/2 obstruction
                  of the GHZ model is the nontrivial class (= 1); and (in ghz_t13.lean)
                  no global section exists.  A clean Lean 4 proof IS the proof — it needs
                  no external validation.

    [CITED]       the GENERAL Abramsky–Mansfield–Barbosa equivalence
                  "nonzero Čech H¹ class  ⟺  strong contextuality"
                  is an established external theorem (arXiv:1111.3620).  It is NOT
                  re-derived here, and is deliberately NOT entered as a Lean `axiom`:
                  a faithful statement needs the sheaf apparatus (Mathlib), and stubbing
                  it with a schematic type would be a lie.  So it stays prose, cited.

    [OPEN]        a full in-Lean Čech-complex formalization over an arbitrary measurement
                  cover.  Future work; absent, not faked.  (When built, its target is to
                  DERIVE the [CITED] line above for the GHZ instance.)

    [CONJECTURE]  the Yett Field-Identity / Stiefel-V₂₄₀ holonomy reading is a PHYSICS
                  interpretation, not a mathematical theorem.  It is intentionally not
                  encoded here — a conjecture dressed as a Lean theorem would be the exact
                  dishonesty this file refuses.

  Check:  lean ghz_cohomology.lean   (exit 0; `#print axioms` → none)
-/

namespace GHZ

/-- ℤ/2 -/
abbrev Z2 := Bool

/-- ℤ/2 addition (= XOR). -/
def add2 (a b : Z2) : Z2 := (a && !b) || (!a && b)

/-- The four GHZ context parities, read off the QM eigenvalues (encode +1↦0, −1↦1;
    verified from the Pauli matrices in verify_t13_ghz.py):
      X₁X₂X₃ = +1,  X₁Y₂Y₃ = −1,  Y₁X₂Y₃ = −1,  Y₁Y₂X₃ = −1. -/
def b1 : Z2 := false
def b2 : Z2 := true
def b3 : Z2 := true
def b4 : Z2 := true

/-- [PROVEN] The concrete ℤ/2 Čech obstruction of the GHZ compatible family: the sum of
    the four context parities.  On the K₄ nerve of the cover each of the six measurements
    lies in exactly two contexts, so this sum is the reference-independent 1-cochain class
    (see verify_t13_ghz.py, which checks reference-independence over all 256 choices). -/
def obstruction : Z2 := add2 (add2 b1 b2) (add2 b3 b4)

/-- [PROVEN, axiom-free] The obstruction is the NONTRIVIAL class of ℤ/2 (= 1 = `true`).
    Concretely this is `0 ⊕ 1 ⊕ 1 ⊕ 1 = 1`.  Non-vanishing here is the machine-checked
    witness; the general "nonzero ⟺ strongly contextual" step is the [CITED] AMB theorem,
    and the no-global-section fact it certifies is proven in ghz_t13.lean. -/
theorem obstruction_nonzero : obstruction = true := by decide

/-- [PROVEN, axiom-free] The obstruction is genuinely a ℤ/2 invariant of the parities,
    not an artifact of ordering: it is symmetric in the summation. -/
theorem obstruction_eq : obstruction = add2 (add2 b4 b3) (add2 b2 b1) := by decide

#print axioms obstruction_nonzero
#print axioms obstruction_eq

end GHZ
