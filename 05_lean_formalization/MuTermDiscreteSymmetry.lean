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

So:
* a Z2, ordinary or R, can never do it: "two hands" alone fails;
* the smallest working cyclic symmetry is Z3^R, uniquely with 10 ↦ 1, 5̄ ↦ 1, H ↦ 0 (three-fold);
* Z4 works both as an ordinary symmetry and as Z4^R (four-fold). The Z4^R charges 10, 5̄ ↦ 1 and
  H ↦ 0 are those of Lee et al. (arXiv:1009.0905), whose Z2 subgroup is matter parity.

Not imposed here: discrete anomaly cancellation (Lee et al. single out Z4^R once it is imposed), or
geometric realization on any of the 88 Calabi–Yau models. At the level of field types, every survivor
admits these charges, so this does not select a model.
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

end MuTerm
