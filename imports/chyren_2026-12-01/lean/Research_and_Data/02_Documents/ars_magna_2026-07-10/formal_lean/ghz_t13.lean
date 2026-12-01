/-
  T13 — GHZ strong contextuality, machine-checked.  (pure Lean 4 core; no Mathlib)

  Three qubits, each measured as X or Y, outcomes ±1.  Encode an outcome ∈ {+1,−1}
  as a Bool (false = +1, true = −1); then "product of outcomes = ±1" becomes
  "XOR (parity) of bits = false/true".

  QM fixes the four commuting-context products (verified from the Pauli matrices in
  verify_t13_ghz.py):  X₁X₂X₃ = +1,  X₁Y₂Y₃ = −1,  Y₁X₂Y₃ = −1,  Y₁Y₂X₃ = −1.

  Variables (x1 y1 x2 y2 x3 y3 : Bool).  A "global section" = one assignment
  satisfying all four contexts at once (a local hidden-variable / non-contextual model).

  We enumerate all 2^6 = 64 assignments as an explicit list and prove BY KERNEL
  REDUCTION (`decide`, no incomplete proofs, no extra axioms):
    (1) each context is individually satisfiable   — local consistency;
    (2) NO global assignment satisfies all four     — no global section;
    (3) the reason: the four left parities XOR to `false` for EVERY assignment,
        while the right sides XOR to `true`.  0 = 1.
  Hence: locally consistent, globally impossible = strong contextuality.

  Design note: we deliberately avoid `∃/∀ over Bool`, whose `Decidable` instance is
  NOT in Lean core (it lives in Mathlib) — a naive `decide` there silently falls back
  to Lean's built-in incomplete-proof axiom. Enumerating a concrete `List` keeps the proof kernel-checkable with
  zero imports.  Check:  lean ghz_t13.lean   (exit 0; `#print axioms` shows none)
-/

/-- explicit XOR on Bool (no reliance on notation) -/
def bxor (a b : Bool) : Bool := (a && !b) || (!a && b)

/-- parity (XOR) of three bits -/
def p3 (a b c : Bool) : Bool := bxor (bxor a b) c

/-- the four GHZ context constraints, as a single Bool (`true` = all satisfied) -/
def sat (x1 y1 x2 y2 x3 y3 : Bool) : Bool :=
  (p3 x1 x2 x3 == false) &&      -- X₁X₂X₃ = +1
  (p3 x1 y2 y3 == true)  &&      -- X₁Y₂Y₃ = −1
  (p3 y1 x2 y3 == true)  &&      -- Y₁X₂Y₃ = −1
  (p3 y1 y2 x3 == true)          -- Y₁Y₂X₃ = −1

/-- fold a Bool-predicate over BOTH Bool values: `allB f = f false && f true`.
    Six of these nested = an exhaustive check over all 2^6 = 64 assignments that
    reduces trivially in the kernel (pure `&&`), so `decide` needs no imports and
    introduces no axioms. -/
def allB (f : Bool → Bool) : Bool := f false && f true

/-- (1) Local consistency: each context, on its own, admits satisfying outcomes. -/
theorem ctx_even_satisfiable : p3 false false false = false := by decide
theorem ctx_odd_satisfiable  : p3 true  false false = true  := by decide

/-- (2) No global section: NOT ONE of the 64 assignments satisfies all four contexts. -/
theorem ghz_no_global_section :
    allB (fun x1 => allB (fun y1 => allB (fun x2 => allB (fun y2 =>
      allB (fun x3 => allB (fun y3 => ! sat x1 y1 x2 y2 x3 y3)))))) = true := by
  decide

/-- (3) The obstruction, made explicit: for EVERY assignment the XOR of the four
    left-hand parities is `false` (each measurement appears in exactly two contexts and
    cancels), so it can never equal the XOR of the right-hand sides
    `false xor true xor true xor true = true`.  That mismatch (0 = 1) is the ℤ/2 class. -/
theorem parity_obstruction :
    allB (fun x1 => allB (fun y1 => allB (fun x2 => allB (fun y2 =>
      allB (fun x3 => allB (fun y3 =>
        bxor (bxor (p3 x1 x2 x3) (p3 x1 y2 y3))
             (bxor (p3 y1 x2 y3) (p3 y1 y2 x3)) == false)))))) = true := by
  decide

/-- the right-hand sides XOR to `true`; with (3) this is the contradiction. -/
theorem rhs_parity : bxor (bxor false true) (bxor true true) = true := by decide

#print axioms ghz_no_global_section
#print axioms parity_obstruction
