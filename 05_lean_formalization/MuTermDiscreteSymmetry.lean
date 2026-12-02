/-!
# Which discrete symmetry can forbid the μ-term? (2026-12-01, P6)

Context: all 88 AGLP database survivors (`AGLP_SELECTION.json`) carry a bare μ-term H_u H_d, because
H_u and H_d come as a vector-like pair from the same line-bundle channel and so are neutral under all of
S(U(1)^5). The question is whether ITT's Z2 ("two hands") can forbid it.

Setup: family-universal charges on 10, 5̄ (matter), H_u, H_d. An ordinary Z_N requires each allowed
superpotential term to have charge 0 mod N; an R-symmetry Z_N^R requires 2 mod N.

Requirements:
* allowed: up Yukawa 10·10·H_u, down Yukawa 10·5̄·H_d, Weinberg operator 5̄·5̄·H_u·H_u;
* forbidden: μ, bilinear RPV 5̄·H_u, dim-4 10·5̄·5̄, dim-5 10·10·10·5̄.

Proved by exhaustive `decide`: the number of working charge assignments, as (ordinary, R), is
* N = 2: (0, 0);
* N = 3: (0, 1);
* N = 4: (2, 4);
* N = 5: (0, 5);
* N = 6: (4, 8).

So, before anomalies:
* a Z2, ordinary or R, can never do it: "two hands" alone fails;
* the smallest cyclic symmetry passing the operator conditions is Z3^R, uniquely with 10 ↦ 1, 5̄ ↦ 1,
  H ↦ 0;
* Z4 passes both as an ordinary symmetry and as Z4^R.

**Discrete anomaly universality (added 2026-12-01, second pass).** Green–Schwarz cancellation lets the
SU(3)², SU(2)² and U(1)_Y² anomaly coefficients be nonzero, but they must be equal mod η (η = N for
odd N, N/2 for even N): Lee, Raby, Ratz, Ross, Schieren, Schmidt-Hoberg and Vaudrevange,
arXiv:1102.3595, eqs. (2.4)–(2.11). Complete SU(5) multiplets drop out of the differences, so only the
gauginos and the Higgs pair matter:
* ordinary Z_N: q_Hu + q_Hd ≡ 0 mod N (their eq. 2.5), so the μ-term is allowed. No ordinary symmetry
  survives (`ordinary_never_anomaly_free`). This holds within the family-universal SU(5) charge model
  above. A Wilson line that gives Q, u^c and e^c different charges inside one 10 breaks the cancellation of
  complete multiplets and evades it: on CICY 6890 a geometric non-R Z2 does exactly that
  (`06_unification_and_spin/sm_from_itt_2026-12-01/RESULTS_ZN.md`);
* Z_N^R: N divides 24 and q_Hu + q_Hd ≡ 4 mod N (their eqs. 2.8a, 2.8b and 2.11).
  Equivalently, the phase of H_u H_d is the square of the phase of W.

With anomalies imposed:
* Z3^R fails, because its unique assignment has q_Hu + q_Hd = 0, not 1 mod 3 (`z3R_anomalous`);
* the minimal anomaly-free μ-forbidding symmetry is Z4^R (`minimal_is_Z4R`);
* the anomaly-free R-assignments are exactly the five rows of Lee et al.'s Table 2.1: N = 4, 6, 8, 12, 24
  (`lee_table_2_1`; the full N ≤ 24 scan is in `06_unification_and_spin/sm_from_itt_2026-12-01/anomaly_table.py`).

Not imposed here: geometric realization on any of the 88 Calabi–Yau models. At the level of field types,
every survivor admits these charges, so this does not select a model.
-/

namespace MuTerm

structure Charges (N : Nat) where (t f u d : Fin N)

def val {N : Nat} (x : Fin N) : Nat := x.val

/-- `r` = required charge of an allowed superpotential term (0 for ordinary, 2 for R). -/
def ok (N r : Nat) (c : Charges N) : Bool :=
  let m (k : Nat) := k % N
  let allowed (k : Nat) := m k == r % N
  allowed (2 * val c.t + val c.u) &&                 -- 10 10 H_u
  allowed (val c.t + val c.f + val c.d) &&           -- 10 5bar H_d
  allowed (2 * val c.f + 2 * val c.u) &&             -- Weinberg 5bar 5bar H_u H_u
  !allowed (val c.u + val c.d) &&                    -- mu
  !allowed (val c.f + val c.u) &&                    -- bilinear RPV
  !allowed (val c.t + 2 * val c.f) &&                -- dim-4
  !allowed (3 * val c.t + val c.f)                   -- dim-5

def all (N : Nat) : List (Charges N) :=
  (List.finRange N).flatMap fun t => (List.finRange N).flatMap fun f =>
  (List.finRange N).flatMap fun u => (List.finRange N).map fun d => ⟨t, f, u, d⟩

def counts : List (Nat × Nat × Nat) :=
  [2,3,4,5,6].map fun N => (N, ((all N).filter (fun c => ok N 0 c)).length, ((all N).filter (fun c => ok N 2 c)).length)

set_option maxRecDepth 200000 in
theorem working_assignment_counts : counts = [(2,0,0), (3,0,1), (4,2,4), (5,0,5), (6,4,8)] := by decide
theorem z2_never : (all 2).all (fun c => !ok 2 0 c && !ok 2 2 c) = true := by decide
theorem z3R_unique : ((all 3).filter (fun c => ok 3 2 c)).map (fun c => (c.t.val, c.f.val, c.u.val, c.d.val))
    = [(1, 1, 0, 0)] := by decide
theorem z4R_lee_et_al : ok 4 2 ⟨1, 1, 0, 0⟩ = true := by decide

/-- GS anomaly universality for an ordinary Z_N (Lee et al. 1102.3595, eq. 2.5): q_Hu + q_Hd ≡ 0 mod N. -/
def anomOrd (N : Nat) (c : Charges N) : Bool := (val c.u + val c.d) % N == 0

/-- GS anomaly universality for Z_N^R (Lee et al. 1102.3595, eqs. 2.8a, 2.8b, 2.11):
N divides 24 and q_Hu + q_Hd ≡ 4 mod N. -/
def anomR (N : Nat) (c : Charges N) : Bool := (val c.u + val c.d) % N == 4 % N && 24 % N == 0

/-- With family-universal SU(5) charges, no ordinary discrete symmetry forbids μ and is anomaly-free: the μ clause
of `ok` contradicts `anomOrd`. Wilson-line-split charges are outside this model (see the module docstring). -/
theorem ordinary_never_anomaly_free (N : Nat) (c : Charges N) (h : ok N 0 c = true) :
    anomOrd N c = false := by
  simp only [ok, Nat.zero_mod, Bool.and_eq_true, Bool.not_eq_true'] at h
  simp only [anomOrd]
  exact h.1.1.1.2

theorem z3R_anomalous : anomR 3 ⟨1, 1, 0, 0⟩ = false := by decide

def viableR (N : Nat) : List (Nat × Nat × Nat × Nat) :=
  ((all N).filter (fun c => ok N 2 c && anomR N c)).map (fun c => (c.t.val, c.f.val, c.u.val, c.d.val))

set_option maxRecDepth 200000 in
/-- Anomaly-free, μ-forbidding R-assignments for N = 2, 3, 4: none, none, and Lee et al.'s Z4^R with its inverse. -/
theorem minimal_is_Z4R : viableR 2 = [] ∧ viableR 3 = [] ∧ viableR 4 = [(1, 1, 0, 0), (3, 3, 0, 0)] := by
  decide

/-- The five rows of Lee et al. Table 2.1 (q10, q5bar, q_Hu, q_Hd) all pass `ok` and `anomR`. -/
theorem lee_table_2_1 :
    (ok 4 2 ⟨1, 1, 0, 0⟩ && anomR 4 ⟨1, 1, 0, 0⟩) &&
    (ok 6 2 ⟨5, 3, 4, 0⟩ && anomR 6 ⟨5, 3, 4, 0⟩) &&
    (ok 8 2 ⟨1, 5, 0, 4⟩ && anomR 8 ⟨1, 5, 0, 4⟩) &&
    (ok 12 2 ⟨5, 9, 4, 0⟩ && anomR 12 ⟨5, 9, 4, 0⟩) &&
    (ok 24 2 ⟨5, 9, 16, 12⟩ && anomR 24 ⟨5, 9, 16, 12⟩) = true := by decide

/-- An order N not dividing 24 never carries an anomaly-free μ-forbidding R-symmetry. -/
theorem anomR_needs_div24 (N : Nat) (c : Charges N) (h : 24 % N ≠ 0) : anomR N c = false := by
  simp [anomR, h]

end MuTerm
