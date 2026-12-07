# Physlib Poisson-bracket Jacobi identity — source audit and proof plan

**Status (2026-12-07):** The mathematical reduction below is derived and checked algebraically. The Lean implementation is **not compiled, not submitted upstream, and not a formal proof yet**. This note is separate from Res-Nova's theory claims; it records a possible contribution to the external Physlib library.

## 1. Exact target and source baseline

Target repository: [leanprover-community/physlib](https://github.com/leanprover-community/physlib)

Inspected source snapshot: `d0fd66544a9d230412656f15c2f90395c37bba67`

- [`PoissonBracket.lean`](https://github.com/leanprover-community/physlib/blob/d0fd66544a9d230412656f15c2f90395c37bba67/Physlib/ClassicalMechanics/HamiltonianMechanics/PoissonBracket.lean) contains the explicit TODO: “Add the Jacobi identity for `poissonBracket`.”
- [Issue #1893 — Hamiltonian dynamics extensions](https://github.com/leanprover-community/physlib/issues/1893) is open, created 2026-10-20, and asks for the Jacobi identity and coordinate-functional brackets. At inspection it had zero comments.
- The source toolchain is `leanprover/lean4:v4.36.0`.
- The source `lake-manifest.json` pins Mathlib to revision `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` (input tag `v4.36.0`).

Do not use an unpinned Mathlib `master` checkout to validate this target. The exact manifest revision above is the compatibility baseline.

## 2. Existing bracket convention

Physlib represents observables as `f : X → X → ℝ`, read as `f p q`, with momentum first and position second. Its definition is

\[
\{f,g\}(p,q)
=\langle \nabla_q f,\nabla_p g\rangle
-\langle \nabla_p f,\nabla_q g\rangle.
\]

Therefore the canonical sign convention is `{qᵢ,pⱼ}=δᵢⱼ`, as already encoded by `poissonBracket_position_momentum`.

The Jacobi target can be stated in the left-nested cyclic form

\[
\boxed{
\{\{f,g\},h\}
+\{\{g,h\},f\}
+\{\{h,f\},g\}=0.
}
\]

By antisymmetry, this is equivalent to the more familiar
\(\{f,\{g,h\}\}+\{g,\{h,f\}\}+\{h,\{f,g\}\}=0\).

## 3. Sufficient regularity

Use **joint** twice continuous Fréchet differentiability of each uncurried observable, e.g.

```lean
ContDiff ℝ 2 (Function.uncurry f)
ContDiff ℝ 2 (Function.uncurry g)
ContDiff ℝ 2 (Function.uncurry h)
```

A pair of separate slice-wise `C²` assumptions is not an adequate substitute: the bracket's derivative involves mixed second derivatives in momentum and position. Joint `C²` is sufficient and aligns with the existing `fderiv_swap` API.

## 4. Mathematical reduction

Write phase space as the product Hilbert space \(P=X\times X\). For an observable define its phase-space gradient

\[
G_f(p,q)=(\nabla_p f(p,q),\nabla_q f(p,q)),
\]

and the constant canonical rotation

\[
J(u,v)=(-v,u).
\]

Then \(J^*=-J\), and the Physlib convention becomes

\[
\{f,g\}(p,q)=\langle G_f(p,q),J G_g(p,q)\rangle_P.
\]

For a jointly \(C^2\) observable, let \(H_f=DG_f\) denote the derivative of its phase-space gradient. Symmetry of the second Fréchet derivative gives self-adjointness:

\[
\langle H_f u,v\rangle_P=\langle u,H_f v\rangle_P.
\]

Differentiate the bracket in an arbitrary phase-space direction \(v\):

\[
D\{f,g\}[v]
=\langle H_f v,JG_g\rangle
+\langle G_f,JH_g v\rangle.
\]

Use self-adjointness of \(H_f,H_g\) and skew-adjointness of \(J\) to identify its gradient:

\[
\boxed{
G_{\{f,g\}}=H_f(JG_g)-H_g(JG_f).
}
\]

Consequently,

\[
\{\{f,g\},h\}
=\langle H_f JG_g-H_g JG_f, JG_h\rangle.
\]

Add the two cyclic permutations. The terms cancel in pairs solely by symmetry of each Hessian. For example, the two terms involving \(H_f\) are

\[
\langle H_f JG_g,JG_h\rangle
-\langle H_f JG_h,JG_g\rangle=0.
\]

The same identity cancels the \(H_g\) pair and the \(H_h\) pair. No field equations, symplectic-coordinate chart, finite-dimensional basis, or special Hamiltonian are needed. The argument therefore matches Physlib's abstract real Hilbert-space setting.

## 5. Existing Lean API that supports the proof

These are source-confirmed building blocks at the inspected Physlib snapshot:

1. `Physlib/Mathematics/ForMathlib/FDerivCurry.lean` imports `Mathlib.Analysis.Calculus.FDeriv.Symmetric` and provides:
   - `fderiv_uncurry`, splitting a derivative on a product into the two partial derivatives;
   - `fderiv_swap`, commuting mixed derivatives under joint `ContDiff ℝ 2`.
2. The pinned Mathlib file [`FDeriv/Symmetric.lean`](https://github.com/leanprover-community/mathlib4/blob/fc4f59e577feb1a4956671bc04ac18aaaf8cd842/Mathlib/Analysis/Calculus/FDeriv/Symmetric.lean) provides `ContDiffAt.isSymmSndFDerivAt`, `IsSymmSndFDerivAt.eq`, and `IsSymmSndFDerivAt.iteratedFDeriv_cons`.
   - The exact theorem signature includes `hn : minSmoothness ℝ 2 ≤ n`; for the intended `n = 2` real-valued setting, this is the ordinary `C²` Hessian-symmetry result. The source was re-opened at the pinned commit and this signature was confirmed.
3. `Physlib/Mathematics/Calculus/AdjFDeriv.lean` provides `gradient_eq_adjFDeriv` and `adjFDeriv_uncurry`. The latter decomposes the adjoint derivative of an uncurried function into the two slice adjoint derivatives. These are the natural bridge between the product-space gradient and Physlib's existing partial-gradient definition.
4. The existing `PoissonBracket.lean` already has antisymmetry, bilinearity, Leibniz rules, canonical coordinate brackets, and the Hamiltonian evolution identity. The Jacobi theorem should be added without changing those conventions.

### Proposed helper-lemma order

1. Define the phase-space gradient from the two slice gradients, and prove its product-space characterization using `gradient_eq_adjFDeriv` plus `adjFDeriv_uncurry`.
2. Define the fixed linear map `J (u,v) = (-v,u)`; establish its skew-adjointness and the bracket-as-inner-product identity.
3. For a jointly `C²` observable, prove that the derivative of its phase-space gradient is self-adjoint. Use `ContDiffAt.isSymmSndFDerivAt` at an arbitrary phase point; reduce the adjoint-gradient pairing to the second Fréchet derivative.
4. Prove the displayed derivative formula for the bracket, with differentiability justified by the joint `C²` assumptions.
5. Expand the cyclic Jacobi sum and close it using Hessian symmetry, `J` skew-adjointness, and inner-product identities.

The highest-risk formalization step is item 3: expressing the derivative of the Riesz-represented gradient as the adjoint of the second derivative, then exposing its self-adjointness to Lean. The algebra after that lemma is short.

## 6. The coordinate-functional part of issue #1893

The current source already proves, for `EuclideanSpace ℝ ι`, the canonical coordinate relations:

- `poissonBracket_position_momentum`: \(\{q_i,p_j\}=\delta_{ij}\);
- `poissonBracket_position_position`: \(\{q_i,q_j\}=0\);
- `poissonBracket_momentum_momentum`: \(\{p_i,p_j\}=0\).

The issue's phrase “co-ordinate functionals” may mean these finite-dimensional coordinate observables, or it may mean functional derivatives on an infinite-dimensional field/configuration space. The latter is a distinct extension and needs an explicit domain/codomain and differentiability setup; it should not be guessed or conflated with the existing Euclidean coordinate lemmas.

## 7. Verification blockers and boundary

- The linked GitHub identity has read access but no push permission on `leanprover-community/physlib`. The available GitHub connector has branch/file/PR operations but no fork-creation operation. No upstream branch or PR has been created.
- Res-Nova's current `lean-toolchain` is `leanprover/lean4:v4.33.0-rc1`; Physlib is on 4.36.0. Do not silently upgrade Res-Nova merely to test this external contribution.
- The available execution container has no `lean`, `lake`, or `elan` binary. Its network probe to GitHub failed DNS resolution, so the pinned toolchain/dependencies could not be installed in this run.
- Wolfram's earlier exact-polynomial check used three generic bivariate phase-space polynomials with all monomials of total degree at most three; the cyclic expression simplified identically to zero. This is a useful symbolic sanity check, not a proof for arbitrary \(C^2\) observables.
- An independent local SymPy run used exact integer coefficients and a fixed seed (`20261207`) to test four randomized polynomial triples in each of one, two, and three canonical degrees of freedom, with monomials through total degree four. All 12 cyclic Jacobi residuals were the zero polynomial. This is finite randomized test coverage, not a general theorem.

**Gate before any upstream submission:** compile the helper lemmas and theorem with the exact Physlib `v4.36.0` manifest, run the relevant Physlib test/build target, inspect the diff, then seek maintainer review. Until those steps pass, this remains a mathematically derived, proof-ready plan—not a formally verified Lean result.
