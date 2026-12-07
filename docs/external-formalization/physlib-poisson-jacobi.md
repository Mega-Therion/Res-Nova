# Physlib Poisson-bracket Jacobi identity — source audit and proof plan

**Status (2026-12-07):** The mathematical reduction below is derived and independently checked algebraically. This note does not contain our own Lean implementation. Since the initial audit, an existing upstream implementation has been found in open Physlib PR #2131; its current head compiles the Jacobi theorem under Lean 4.36.0 in GitHub Actions. The PR remains open and unmerged. This document is now an independent mathematical/API review and handoff record—not a proposed duplicate implementation.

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

**Gate before any upstream submission:** do not submit a duplicate. First review and follow the existing PR #2131, whose current CI run builds the changed `PoissonBracket.lean` under the exact Lean 4.36.0 / Mathlib v4.36.0 pin. A separate contribution is warranted only if maintainers identify a remaining issue or the PR fails to merge and the maintainer team invites a replacement.


## 8. Existing upstream implementation discovered — do not duplicate (2026-12-07)

A live search found **Physlib PR #2131, “Poisson-bracket Jacobi identity and Hamiltonian-system corollary”**:
https://github.com/leanprover-community/physlib/pull/2131

- State: open, not draft, mergeable, not merged.
- Base: \`leanprover-community/physlib:master\`.
- Head: \`hkjtsgmc79-boop/physlib:feat/jacobi-next\`.
- Inspected head SHA: \`ab1ea80a1868e922fa7f11ee1173150ec5147038\`.
- The PR changes \`PoissonBracket.lean\`, \`HamiltonianMechanics/Basic.lean\`, \`PhaseSpace/Basic.lean\`, the Hamiltonian API map, and related PhyslibAlpha examples.
- It implements \`poissonBracket_jacobi\` for jointly \`ContDiff ℝ 2\` observables, a restricted-domain \`HamiltonianSystem.poissonBracket_jacobi\`, and a \`poissonBracket_firstIntegrals\` corollary. The proof uses a constant canonical Poisson map (\`poissonSharp\`), proves its skew pairing identity, expresses a nested bracket using two Hessians, then invokes Mathlib's second-derivative symmetry to cancel the cyclic terms.
- It also refactors the API so the domain-aware bracket lives on \`HamiltonianSystem\`; the Hilbert-coordinate bracket is named \`poissonBracketInHilbertCoords\`, and the general normed-space coordinate construction uses momentum covectors in the continuous dual. This is a serious attempt to address both parts of issue #1893. Whether its generalized dual-coordinate API fully matches maintainers' intended meaning of “co-ordinate functionals” is a review question, not something to assume.
- The PR's body credits Art Mountain's earlier PR #1894. That earlier PR #1894 is now closed and was not merged. PR #2131 is the active successor to inspect.
- Maintainer review comments on PR #2131 requested: make the bracket depend on \`HamiltonianSystem\`; keep the Jacobi result in \`PoissonBracket.lean\`; avoid unnecessary standalone mathematical helpers; and consider a more general dual-coordinate definition. The current head implements the first two directly, keeps the new helper declarations private in the target file, and adds the covector-coordinate formulation.
- The two recorded review submissions are \`COMMENTED\`, not \`APPROVED\`; the fetched inline review threads were marked outdated and unresolved at inspection. Therefore the PR has not cleared final maintainer review, despite successful builds.

### CI evidence on the current PR head

GitHub Actions run \`46682246457\` (“Style linters”), triggered for the PR head on 2026-12-01, completed successfully. Its Lean-based job log explicitly records:

- \`Built Physlib.ClassicalMechanics.HamiltonianMechanics.PoissonBracket\` (3.2s).
- \`Build completed successfully (10589 jobs).\`
- It then builds the changed dependent PhyslibAlpha modules, including CentralForce and Liouville-integrability modules, and records \`Build completed successfully (10834 jobs).\`
- The Python style-linter and spelling-check jobs also completed successfully.

This is actual CI compilation evidence for the PR head, not our local compilation. The separate PR description claims broader branch/check/axiom-audit totals; those broader totals have not been independently audited here. Our environment still has no Lean/Lake/Elan, so we did not rebuild the contributor branch locally.

### What this changes

The key deliverable is no longer to write another Jacobi theorem. That theorem already exists in a live upstream contribution and compiles on its branch. The productive next work is to track PR #2131, assess whether its reviewer feedback is fully satisfied, and only produce additional mathematics for a clearly remaining issue. The independent derivation and exact polynomial checks in this note are useful cross-checks, not a reason to create a competing PR.


## 9. General functional-coordinate identities and Jacobi scope (corrected 2026-12-07)

The current PR head defines the domain-aware bracket for a general real normed space \(E\), using momentum \(p\in E^*\) and position \(q\in E\). Its named Jacobi theorem, however, is stated in the Hilbert-space section and uses the Riesz representation map \`poissonSharp\`.

### 9.1 Functional-coordinate identities follow for every real normed space

For \(\ell,m\in E^*\) and \(v,w\in E\), define the linear observables
\[
Q_\ell(p,q)=\ell(q),\qquad P_v(p,q)=p(v).
\]
Their partial derivatives are
\[
D_qQ_\ell=\ell,\quad D_pQ_\ell=0,\qquad
D_pP_v=\operatorname{ev}_v\in E^{**},\quad D_qP_v=0.
\]
Substituting into the current private \`poissonBracketInDualCoords\` gives
\[
\{Q_\ell,P_v\}=\operatorname{ev}_v(\ell)=\ell(v),\quad
\{Q_\ell,Q_m\}=0,\quad \{P_v,P_w\}=0,
\]
and \(\{P_v,Q_\ell\}=-\ell(v)\). These identities need no reflexivity. They are a direct candidate for public lemmas on the domain-restricted \`HamiltonianSystem.poissonBracket\`, by restricting the linear coordinate observables to the open system domain.

### 9.2 Do not assume arbitrary-normed-space Jacobi without a duality check

A general-\(E\) Jacobi extension is **not automatically justified** by copying the Hilbert proof. Put \(V=E^*\times E\), so \(V^*=E^{**}\times E^*\). The constant skew pairing induced by the dual-coordinate formula defines a map \(\Pi^\sharp:V^*\to V^{**}\), not in general a map into the canonical embedded copy \(J_V(V)\). In its momentum component this requires an arbitrary \(a\in E^{**}\) to be represented by a vector of \(E\). This is guaranteed if \(E\) is reflexive, but not for an arbitrary normed space.

The Hessian symmetry used in the Hilbert proof is symmetry on \(V\times V\). It cannot simply be evaluated on arbitrary bidual elements without an additional extension/regularity argument. Therefore a general-normed-space Jacobi theorem would need a precise extra hypothesis (for example reflexivity, or a suitable weak-star/Arens-regularity condition), or a different proof. This is a scope caveat, not a demonstrated counterexample to the current PR's bracket.

### 9.3 Recommended non-duplicative maintainer question

The safe question is whether the current general dual-coordinate bracket should expose the canonical functional pairing as public API, and whether the Hilbert-space-only Jacobi scope is intentional. Do not claim that Jacobi is already proved for arbitrary normed \(E\).

No separate theorem has been coded or claimed. The generality question should be resolved with maintainers before attempting a follow-up implementation.

## 10. Why the earlier upstream PR closed unmerged

The earlier Physlib PR #1894 is closed and \`merged: false\`. Its public discussion contains one substantive maintainer response (2026-10-21): the reviewer said the work exposed deficiencies in Hamiltonian-system foundations because the results looked like standalone mathematics with little physics context. The reviewer offered two routes: (1) define a Hamiltonian-system structure and update the work around it, or (2) move the results to PhyslibAlpha; the first was described as more beneficial.

This history explains the architecture of PR #2131. Its current source moves the primary bracket onto \`HamiltonianSystem\`, defines observables on the open system domain, and then proves the Hilbert-coordinate Jacobi identity and a first-integral corollary. That is a direct response to the prior structural criticism. It is a strong design improvement compared with simply transplanting the earlier proof.

The current PR still needs maintainer approval, but the earlier closure was not evidence that the Jacobi mathematics itself was rejected. The documented reason was the missing physical/system abstraction. The newer PR explicitly tries to address that.


## 12. Review follow-through and prepared public question (2026-12-07)

A fresh inspection still finds PR #2131 open, unmerged, and last updated 2026-12-01. The maintainer's four inline review threads remain marked unresolved and outdated at the inspected head. The latest head still includes the requested structural changes (domain-aware HamiltonianSystem bracket, Jacobi theorem in PoissonBracket.lean, and the hilbertCoords rename), but the author/maintainer has not marked the old threads resolved in the GitHub review metadata. Do not resolve another contributor's review threads on their behalf.

The connected GitHub repository permissions are read-only (pull: true, push: false). I attempted to post the concise scope question below to PR #2131 using the GitHub integration; GitHub returned HTTP 403, “Resource not accessible by integration”. No comment or review was created. The question is prepared for direct posting by the user or another authorized account:

> I compared the current head with issue #1893 and had one scope question. The general dual-coordinate definition appears to give, for \(Q_\ell(p,q)=\ell(q)\) and \(P_v(p,q)=p(v)\), the identities \(\{Q_\ell,P_v\}=\ell(v)\), \(\{Q_\ell,Q_m\}=0\), and \(\{P_v,P_w\}=0\) for arbitrary real normed \(E\). Would it be useful to expose these as public lemmas on HamiltonianSystem.poissonBracket to explicitly address the “co-ordinate functionals” part of #1893? Separately, is the Hilbert-space-only Jacobi theorem the intended scope? A general-\(E\) Jacobi result needs a careful duality hypothesis: the momentum derivative takes values in \(E^{**}\), and the canonical map need not land in the tangent space unless reflexivity or an appropriate regularity condition is assumed. I am asking about intended scope, not claiming a general-\(E\) Jacobi theorem has already been proved.

The latest PR status, exact source, and review history were rechecked on 2026-12-07. No public action was completed because the integration is read-only.


## 13. Current-head audit and the remaining coordinate-functional API (2026-12-07)

I re-fetched Physlib PR #2131 and its exact head source after the earlier review note. The PR remains open, unmerged, and marked mergeable. Its head is still ab1ea80a1868e922fa7f11ee1173150ec5147038; the base is 74dc1613b0d09d41deea6675c12799c51872b503. The changed source file Physlib/ClassicalMechanics/HamiltonianMechanics/PoissonBracket.lean has blob SHA aefc86aec9fbb76d945342ea42cac89c4f42a72b.

The PR description now reports four independently building branches, 12,938 build tasks, 14 repository checks, 10 downstream examples, and 25 declaration axiom audits. Treat those totals as the PR author's reported verification. The connector independently re-confirmed the previously inspected successful GitHub Actions run 46682246457 (“Style linters”) for the head, including the PoissonBracket module and downstream PhyslibAlpha build; it did not independently reproduce every aggregate number in the description. The PR has two recorded review submissions, both COMMENTED, not approvals. Four inline threads remain unresolved and marked outdated. The maintainer's 26 November comment explicitly asks whether the bracket can be defined in a more general case. The author later removed the awaiting-author label with the documented -awaiting-author comment; that does not resolve the inline threads or constitute approval.

Issue #1893 remains open, with zero comments, and its body requests exactly two items: Jacobi identity and Poisson brackets for coordinate functionals. The current PR directly implements the Jacobi part and the general covector-position bracket infrastructure. It does not yet expose named public coordinate-functional bracket lemmas in the source inspected.

### 13.1 Exact API facts from the PR head

The current source defines, privately, HamiltonianSystem.poissonBracketInDualCoords on (E →L[ℝ] ℝ) → E → ℝ, with p in E* and q in E. It defines the public domain-restricted S.poissonBracket for S : HamiltonianSystem 𝓘(ℝ,E) ⟨E⟩. Its helper poissonBracket_restrictDualCoords is also private. The existing public poissonBracket_restrictObservable is specifically the Hilbert-coordinate restriction lemma. The Euclidean canonical relations are public, but they are stated only for EuclideanSpace ℝ ι.

For ℓ,m in E* and v,w in E, define the domain observables by composing the coordinate projections with PhaseSpace.normedSpaceDiffeomorph E:

Q_ℓ(x) = ℓ((e(x.1)).2) and P_v(x) = (e(x.1)).1(v), where e = PhaseSpace.normedSpaceDiffeomorph E.

The natural public theorem family is:

- S.poissonBracket Q_ℓ P_v = const(ℓ(v))
- S.poissonBracket Q_ℓ Q_m = 0
- S.poissonBracket P_v P_w = 0

The reverse mixed bracket follows from antisymmetry. These are equalities of functions S.domain → ℝ, so the right side of the mixed relation is the constant function on the domain.

### 13.2 Proof audit: why these identities are valid for arbitrary real normed E

In the ambient dual coordinates, the derivatives are:

- D_q Q_ℓ = ℓ, D_p Q_ℓ = 0
- D_p P_v = ev_v in E**, D_q P_v = 0

The mixed bracket is therefore ev_v(ℓ) = ℓ(v). This uses only the canonical evaluation embedding E → E**, not surjectivity of that embedding. The same-type brackets vanish because one of the two partial derivatives in each term is zero. Thus reflexivity is not needed for these linear-functional identities. This is deliberately narrower than, and does not establish, a general-E Jacobi theorem.

The proof route inside the current file is direct: instantiate its private restriction lemma with f(p,q)=ℓ(q), g(p,q)=p(v) (or the same-type pairs), then simplify the Fréchet derivatives of continuous linear maps. The public lemmas should be added in the same file and namespace, where the private helper is accessible. The proof should be compiled against the PR's pinned Lean 4.36.0 / Mathlib v4.36.0 before any claim of formalization. No candidate Lean code is represented here as compiled.

### 13.3 General Jacobi scope remains a separate question

The PR's Jacobi theorem is stated for Hilbert-coordinate observables and the Hilbert Hamiltonian-system constructor. The general normed-space bracket definition alone does not extend that proof to arbitrary E: its cotangent-coordinate duality involves E**, and the canonical skew map need not land in the tangent phase space without additional structure. Keep the general-E Jacobi question separate from the functional-coordinate identities above. A reflexive-space extension is a plausible research direction, not a result established by this audit.

### 13.4 Actions and remaining gates

- [x] Re-fetch the PR metadata, head source, review submissions, inline threads, changed-file list, issue #1893, and the known CI run.
- [x] Confirm issue #1893 is still open and un-commented.
- [x] Identify the exact public API gap: general dual-coordinate bracket exists, but public named functional-coordinate identities are absent in the inspected head.
- [x] Derive the three functional-coordinate identities for arbitrary real normed E without assuming reflexivity.
- [ ] Compile a small theorem-only patch against the exact Physlib toolchain and manifest.
- [ ] Ask maintainers (through an authorized account) whether they want the three public lemmas added to PR #2131 or as a follow-up.
- [ ] Obtain maintainer approval and merge; do not resolve reviewer threads or merge on behalf of the contributor.

The linked GitHub connection remains unable to write to the upstream Physlib repository; the earlier public comment attempt returned HTTP 403. This update is a source-grounded review and proof plan, not an upstream contribution or a claim of compilation.


### 13.5 Merge and issue-link status from the public PR page

A fresh public-page inspection confirms PR #2131 is still open. GitHub states that at least one approving review is required before merge; the visible reviewer state is “left review comments,” consistent with the connector's COMMENTED submissions. The PR has six commits and the latest displayed commit is ab1ea80. The PR page shows the awaiting-author label was removed, and the current visible labels are large and t-classical-mechanics. Issue #1893 itself still displays no linked branches or pull requests, so the active PR is not visibly associated with that issue's Development panel. Do not assume merging #2131 will automatically close #1893 until the issue relationship is linked or the maintainer confirms the intended tracking.

The public Physlib guidance says the best route to reach maintainers is Lean Zulip and recommends small, self-contained PRs. Accordingly, the most appropriate next step is a concise maintainer question on Zulip or in the existing PR conversation, followed by a very small theorem-only addition if maintainers agree. This integration cannot publish that question to the upstream repository.

## 14. Follow-up pack prepared for review — discussion draft + uncompiled patch (2026-12-07)

Prepared by Muse (subagent) for Safa's review, on Ryan's order "do the pr and stuff"
(do the work, do NOT post anything upstream). Nothing in this section was posted upstream.

### 14.1 What was prepared

Follow-up pack filed under the publish goal's files area,
`physlib-pr2131-functional-coordinates-2026-12-07/`:

- `maintainer-discussion-draft.md` — focused maintainer discussion (PR #2131 comment
  draft): proposes the three functional-coordinate lemmas, cites the PR's verification
  numbers (12,938 build tasks, 14 repository checks, 10 downstream examples, 25
  declaration axiom audits, plus independently confirmed CI run 46682246457), keeps
  general Jacobi explicitly conditional, asks whether the maintainers want the lemmas in
  #2131 or as a follow-up. Status: DRAFT, not posted.
- `functional-coordinate-lemmas.patch` — unified diff, purely additive, 103 lines, one
  hunk, against PR head `ab1ea80a` (file blob
  `aefc86aec9fbb76d945342ea42cac89c4f42a72b`, verified). Inserts three private ambient
  lemmas + three public lemmas + the reverse-mixed corollary (from antisymmetry) into
  `PoissonBracket.lean`, section A, after `poissonBracket_antisymm`, before
  `poissonBracket_zero_right`.
- `functional-coordinate-lemmas.lean` — the inserted code as a standalone excerpt.
- `compile-receipt-2026-12-07.md` — toolchain receipt + API-name verification + risk
  points + remaining gates.

### 14.2 Compile status — UNCOMPILED (read this first)

The patch has NOT been compile-checked. Lean 4.36.0 + Lake 5.0.0 were installed via elan
and verified working (`lean --version`, `lake --version`), and every Mathlib API name
the patch depends on was verified by source-text read at the pinned revision
`fc4f59e…` (`ContinuousLinearMap.fderiv`, `fderiv_const_apply`,
`ContinuousLinearMap.applyₗ`, `map_zero`/`sub_zero`). But `lake build` on the PR
checkout was NOT run: the cloned PR content failed an execution-risk check, and
building/testing it is prohibited without explicit user approval. **No lemma in the
patch is proved. Do not submit it upstream until the build passes.**

### 14.3 Gate updates (relative to §13.4)

- [ ] Compile a small theorem-only patch against the exact Physlib toolchain and
  manifest. — Patch drafted; compile blocked pending execution-risk clearance for the
  PR checkout. Toolchain is ready.
- [ ] Ask maintainers (through an authorized account) whether they want the three public
  lemmas added to PR #2131 or as a follow-up. — Discussion drafted; not posted.
  Posting needs an authorized GitHub identity (our integration gets HTTP 403 upstream)
  and should wait for the compile check.

## 15. Compile check — PASSED 2026-12-07

- Baseline (unpatched PR #2131 checkout at `ab1ea80`): `lake exe cache get` fetched
  9117/9117 Mathlib cache files; `lake build
  Physlib.ClassicalMechanics.HamiltonianMechanics.PoissonBracket` exit 0
  (6639 jobs, 5m25s). The unpatched file builds clean.
- Patch first build: exit 1, one error only — line 253, "No goals to be solved":
  the trailing `simp` in the reverse-mixed corollary ran after `rw` had already
  closed the goal.
- Fix: deleted that one `simp` line (patch's own lines only, no PR code touched).
  Second patched build: exit 0 (24s).
- The three public lemmas, three private ambient lemmas, and the reverse-mixed
  corollary are now Lean-checked against PR #2131 head `ab1ea80` (Lean 4.36.0,
  Lake 5.0.0). Patch: 102 insertions, 0 deletions, one hunk; verified to apply
  cleanly to a fresh copy of the base file, reproducing the built file
  byte-for-byte. No `sorry`, no `axiom`; all new declarations are `lemma`.
- Gate updates (relative to §14.3): compile gate DONE. Still open: repo lint gates
  (`lint_all`, `theorem_lint`, `lint-style.sh`) not run; no test files reference
  `PoissonBracket`, so no suite run was possible; maintainer scope answer pending
  (discussion drafted, not posted); PR #2131 still needs an approving review.
- Filed via the push-files route (no local clone): the branch clone hit write
  errors during the cache download and the /tmp tmpfs (512M) filled, so the
  local-clone route was not usable for this section.
