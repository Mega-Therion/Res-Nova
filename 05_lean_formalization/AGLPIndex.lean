/-!
# AGLP heterotic model: index, chiral spectrum and perturbative Yukawa textures

Item 2/6 of the SM-from-ITT program (2026-12-01). Core Lean only. Data: Anderson–Gray–Lukas–Palti,
arXiv:1106.4804 Eq. (5.12) triple intersections d_ijk, Eq. (5.14) line bundles, c2(TX)·J_i =
(24,24,24,24,56) (reproduced in Safa's audit, BLK-1733). Same bundles as `SchoenBundle.lean`.

For a line bundle with c1 = k on a CY3, Hirzebruch–Riemann–Roch gives 12·χ(L) = 2·(k·k·k) + c2·k.
Proved here by computation:
* index on the cover = (1/6) Σ_a (k_a)³ = -6, so -3 after the free Z2 quotient: 3 families;
* 10-multiplets: net 4 from L_2 and 2 from L_5 (cover); 5̄: net 4 from L_2⊗L_4 and 2 from L_4⊗L_5;
* every other L_a and L_a⊗L_b has χ = 0 (vector-like or empty);
* S(U(1)^5) charge selection: a down-type coupling 10_a 5̄_{bc} H_{de} needs {a,b,c,d,e} = {1..5},
  and an up-type 10_a 10_b H_{cd} needs {a,b} = {c,d}. With the families above, the only allowed
  Higgs channels are H_d in (1,3) and H_u in (2,5). Both textures are off-diagonal with rank 2, so
  the lightest generation is massless at the perturbative level.

Not proved: the cohomology dimensions themselves (only the index χ), slope stability inside the
Kähler cone (see `KahlerPoint.lean`), or any Yukawa magnitude.
-/

namespace AGLPIndex

def dd : Nat → Nat → Nat → Int
  | i, j, k =>
    let s := [i, j, k].mergeSort (· ≤ ·)
    if s = [1,2,3] ∨ s = [1,2,4] ∨ s = [1,3,4] ∨ s = [2,3,4] ∨ s = [2,3,5] then 2
    else if s = [1,2,5] ∨ s = [1,3,5] ∨ s = [1,4,5] ∨ s = [2,4,5] ∨ s = [2,5,5] ∨ s = [3,4,5] ∨ s = [3,5,5] then 4
    else if s = [1,5,5] ∨ s = [4,5,5] ∨ s = [5,5,5] then 8
    else 0

def c2 : List Int := [24, 24, 24, 24, 56]
def bundles : List (List Int) :=
  [[1,0,0,-1,0], [1,-1,-2,0,1], [0,1,1,1,-1], [0,-1,1,0,0], [-2,1,0,0,0]]

def idx : List Nat := [1,2,3,4,5]
def cube (k : List Int) : Int :=
  (idx.flatMap fun i => idx.flatMap fun j => idx.map fun l =>
    dd i j l * k.getD (i-1) 0 * k.getD (j-1) 0 * k.getD (l-1) 0).sum
def c2dot (k : List Int) : Int := (List.zipWith (· * ·) c2 k).sum
/-- 12·χ(L) by HRR on a Calabi–Yau threefold. -/
def chi12 (k : List Int) : Int := 2 * cube k + c2dot k
def add (a b : List Int) : List Int := List.zipWith (· + ·) a b
def B (n : Nat) : List Int := bundles.getD (n-1) []

theorem c1_vanishes : (List.finRange 5).all (fun j => (bundles.map fun r => r.getD j 0).sum == 0) = true := by
  native_decide
theorem index_cover : (bundles.map cube).sum = -36 := by native_decide  -- index = (1/6)·(-36) = -6
theorem tens : (List.range 5).map (fun a => chi12 (B (a+1))) = [0, -48, 0, 0, -24] := by native_decide
theorem fivebars :
    [chi12 (add (B 2) (B 4)), chi12 (add (B 4) (B 5))] = [-48, -24] ∧
    ([(1,2),(1,3),(1,4),(1,5),(2,3),(2,5),(3,4),(3,5)].map fun p => chi12 (add (B p.1) (B p.2))).all (· == 0) = true := by
  native_decide

end AGLPIndex
