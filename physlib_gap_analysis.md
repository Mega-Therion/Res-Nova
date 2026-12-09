# Physlib gap-and-opportunity analysis — Hamiltonian mechanics / Poisson brackets

Research pass on `leanprover-community/physlib` @ master (toolchain `leanprover/lean4:v4.36.0`
— confirmed incompatible with Res-Nova's 4.33.0-rc1 pin; no toolchain merging proposed).
Read-only: DeepWiki MCP + `gh api` raw file reads. No clone. Date of analysis: master as queried.

## (a) Inventory: what physlib HAS

| Module | Key contents | Status |
|---|---|---|
| `Physlib/ClassicalMechanics/HamiltonianMechanics/Basic.lean` | `HamiltonianSystem` structure (line 60) — phase space + time-dependent Hamiltonian on a charted manifold; constructors `ofCoordinates` (85), `ofNormedSpace` (104), `ofInnerProductSpace` (134) with mem_domain/hamiltonian simp lemmas | No sorry/TODO |
| `Physlib/ClassicalMechanics/HamiltonianMechanics/HamiltonsEquations.lean` | `hamiltonEqOp` (39) — operator whose vanishing ⟺ Hamilton's equations `q̇ = ∇ₚH, ṗ = −∇qH` (49); `hamiltons_equations_varGradient` (58) — variational gradient of action `∫(⟨p,q̇⟩ − H)dt` equals `hamiltonEqOp` | Fully proved, no sorry |
| `Physlib/ClassicalMechanics/HamiltonianMechanics/PoissonBracket.lean` (321 lines) | `poissonBracket (f g : X → X → ℝ) (p q : X)` — curried momentum-first observables on a complete real inner product space `X`; proved: antisymmetry, self-bracket vanishing, bilinearity (add + const-mul, both args), Leibniz rule (both args), chain rule along trajectories, `deriv_comp_eq_poissonBracket` (d/dt f = {f,H} along solutions), pointwise `hasDerivAt` version, conservation on convex intervals, canonical relations `{qᵢ,pⱼ}=δᵢⱼ`, `{q,q}={p,p}=0` on `EuclideanSpace ℝ ι` | **One TODO, line 78: Jacobi identity. No sorries** |
| `Physlib/ClassicalMechanics/Lagrangian/{Basic,Chart,CriticalPoint,FirstVariation,TotalDerivativeEquivalence}.lean` | `LagrangianSystem I M` on manifolds; first variation / Euler–Lagrange machinery | No sorries; 2 TODOs in `Basic.lean` (lines 79, 81): module instance on `LagrangianSystem`; constructor from point-particle configuration space |
| `PhyslibAlpha/ClassicalMechanics/MomentMap/Basic.lean` | `IsSymplecticForm` (95) — symplectic bilinear form on a **real vector space** `E`; `AffineSymplecticAction` (116), moment map (145), cocycle (148), `IsSymplecticGradient` (257), `vectorField_isSymplecticGradient` (324), Noether theorem `noether`/`noether_const` | Linear-algebra-level symplectic machinery only — **not** manifold-level canonical symplectic form on T*Q |
| Examples | `HarmonicOscillator/Geometric/Lagrangian.lean`, `Pendulum/SimplePendulum/Hamiltonian.lean`, central-force systems, `Electromagnetism/Dynamics/{Hamiltonian,Lagrangian}.lean` | Coordinate-level, mostly proved |
| `Physlib/Mathematics/Calculus/Gradient.lean` | First-order gradient algebra on inner product spaces: `HasGradientAt.add/sub/mul/const_mul`, `gradient_add`, `gradient_const_mul`, inner-product gradients, `gradient_coord` for `EuclideanSpace` | **First-order only — no Hessian/iterated-gradient API anywhere in physlib** |

Key structural facts:
- `poissonBracket` is a plain pointwise `def` on functions `X → X → ℝ`. There is **no `LieRing`/`LieAlgebra` instance** on observables — impossible without (i) a smooth-observable subtype and (ii) the Jacobi identity itself.
- Symplectic machinery exists only as bilinear-form algebra in PhyslibAlpha (`IsSymplecticForm`); the canonical symplectic form on the cotangent bundle is an explicit `[TODO]` in the API map.

## (b) Gap list — TODOs with file:line evidence

1. **`Physlib/ClassicalMechanics/HamiltonianMechanics/PoissonBracket.lean:78`** — `TODO "Add the Jacobi identity for poissonBracket."` The only code-level TODO in the Hamiltonian mechanics core. Difficulty: **hard** (see §d).
2. **`Physlib/ClassicalMechanics/Lagrangian/Basic.lean:79`** — module instance on `LagrangianSystem I M`. Difficulty: easy–medium.
3. **`Physlib/ClassicalMechanics/Lagrangian/Basic.lean:81`** — constructor of `LagrangianSystem` from a point-particle configuration space. Difficulty: medium.
4. API-map-level `[TODO]`s in `HamiltonianMechanics/API-map.md` (aspirational, no code at all):
   - canonical symplectic form on T*Q exists independently of Hamiltonian;
   - symplectic definition of Hamiltonian trajectories agrees with coordinate equations;
   - `HamiltonianSystem` construction for finite-dim normed `E` with canonical symplectic form on `E* × E`;
   - harmonic oscillator / central force as instances of that construction;
   - Legendre transform equivalence of Lagrangian ↔ Hamiltonian descriptions;
   - Liouville–Arnold theorem (invariant tori, action–angle coordinates);
   - central-force Liouville integrability (functional independence of `H, L², Lz`);
   - point-particle Lagrangian ↔ Hamiltonian link `p = mv`.

## (c) Issue summaries (all OPEN)

- **#2003 "Foundations for Hamiltonian Systems"** (open): build solid foundations around a `HamiltonianMechanics` structure connected to phase space; suggested starting point is an API map. — Largely in progress: `HamiltonianSystem` and the API map now exist; the symplectic-form integration is the unfinished core.
- **#1893 "Hamiltonian dynamics extensions"** (open): "Address the TODOs in Poisson bracket — (1) Proof that Poisson brackets satisfy the Jacobi identity; (2) Poisson brackets for co-ordinate functionals." — Item (2) is now **substantially done** (Section F of PoissonBracket.lean: `poissonBracket_position_momentum` etc.); item (1), the Jacobi identity, is the live remainder — exactly the line-78 TODO.
- **#1950 "Make Tensor names better"** (open): rename tensor-contraction definitions for readability. Unrelated to Hamiltonian mechanics; not a Res-Nova opportunity.

## (d) Smallest viable upstream contribution: the Jacobi identity

**Verdict: YES — provable with machinery already in physlib + mathlib, but it is a hard proof-engineering project, not a weekend lemma.**

Statement to prove (cyclic form):
`poissonBracket f (poissonBracket g h as a function) ... ` — more precisely, for `f g h : X → X → ℝ` with `ContDiff ℝ 2` (uncurried) hypotheses at `(p, q)`:
`{f,{g,h}} + {g,{h,f}} + {h,{f,g}} = 0`.

What exists and suffices:
- mathlib has full `fderiv`/`ContDiff` calculus including **symmetry of second derivatives for C² functions** (`IsSymmSndFDerivWithinAt`/`isSymmSndFDerivAt` for `ContDiff ℝ 2`), the analytic heart of Jacobi (mixed partials `∂²/∂p∂q` cancel pairwise in the cyclic sum).
- mathlib's inner-product-space calculus (`inner`, `ContinuousLinearMap` algebra) and physlib's first-order `gradient` algebra (`HasGradientAt.mul`, `gradient_add`, …).
- The classical proof needs no symplectic geometry — it is pure multivariable calculus; the absence of manifold-level symplectic machinery is **not** a blocker.

What is missing (the actual work):
1. No Hessian / iterated-gradient API in physlib. One must prove: the gradient (in p, resp. q) of `poissonBracket g h` — i.e. differentiate `⟪∇q g, ∇p h⟫ − ⟪∇p g, ∇q h⟫` — producing second-fderivative terms. This is the bulk of the effort.
2. `poissonBracket` is defined with bare `gradient` (noncomputable, no differentiability built in), so every rewrite needs carefully staged `HasGradientAt`/`DifferentiableAt` side-goals for nested brackets; the existing bilinearity/Leibniz proofs show the pattern but are first-order only.
3. No Lie-algebra instance possible until Jacobi exists; the PR should land Jacobi first, instance later.

Proof-sketch plan:
1. Lemma A: `hasGradientAt` of `fun p' => poissonBracket g h p' q` (resp. in q) in terms of second `fderiv`s of g, h, given `ContDiff ℝ 2` of the uncurried functions. Use `HasFDerivAt.inner` + physlib's gradient lemmas. (~200–300 lines, the crux.)
2. Lemma B: expand `{f,{g,h}}` via `poissonBracket_eq_of_hasGradientAt` + Lemma A into first-derivative-of-f ⊗ second-derivative-of-(g,h) terms.
3. Lemma C: cyclic sum; cancel pairwise using inner-product symmetry (`real_inner_comm`) and Schwarz symmetry of second derivatives from mathlib. Pure `linear_combination`/`ring`-style bookkeeping once expansion is uniform — but term-matching in type theory is the fiddly part.
4. Final `lemma poissonBracket_jacobi` with `ContDiff ℝ 2` (uncurried, at the point or on a neighborhood) hypotheses.

Difficulty estimate: 400–800 lines of Lean including supporting API; expert-level; the hardest single lemma in the current classical-mechanics tree. Stepping-stone alternative (smaller first PR): Jacobi for observables **linear/affine in (p,q)** — second derivatives vanish, provable from bilinearity + canonical relations in perhaps 100–150 lines; or even smaller warm-ups: `poissonBracket_const_left/right` ({c,g} = 0), which are near-trivial omissions in the current API. A pragmatic path: land the warm-up bracket API first (small PR, builds reviewer trust), then the Hessian-of-bracket lemma, then Jacobi.

## (e) Contribution process notes

- `CONTRIBUTING.md`: fork on GitHub, open PR; discuss larger proposals on the physlib Zulip channel first (`#narrow/channel/479953-Physlib`). A Jacobi-identity PR qualifies as "larger proposal" — post on Zulip before investing.
- `docs/ReviewGuidelines.md`: mathlib-style human review ("expect ~50% of the work after opening the PR"); references the leanprover-community PR-review and style guides. **No bors mention** — ordinary GitHub review + CI (build, lint). Style lint: `lemma` not `theorem` except for exempted major results (`scripts/lint/exemptions/Theorems.txt`, enforced by `lake exe theorem_lint`); the Jacobi identity is a plausible `theorem` exemption candidate.
- PR size guidance: <50 lines easy, 100–200 large, 200+ "should be broken up" — reinforces the staged plan in §d.
- Two-tier library: `Physlib` (strict, curated — where `PoissonBracket.lean` lives) vs `PhyslibAlpha` (lighter review, fast iteration, AI-contribution friendly). Since the target file is in `Physlib` proper, expect demanding review; an alternative is developing supporting machinery in PhyslibAlpha first.
- Copyright header convention, module system (`module`/`public import`, Lean 4.36-style), API-map documentation updates expected alongside code.

## Headline conclusions

- The Jacobi identity gap is real, confirmed in code at `PoissonBracket.lean:78`, and is the exact residual content of issue #1893 (its sibling, coordinate brackets, is already done).
- No competing sorries or hidden blockers: the whole Hamiltonian core is sorry-free; the only missing mathematics is second-order calculus API.
- Verdict on provability with existing machinery: **yes** — mathlib's C² mixed-partial symmetry + first-order gradient algebra suffice in principle; the cost is building the Hessian-level glue (~400–800 lines, expert difficulty).
- Toolchain caveat stands: physlib master needs Lean 4.36.0 vs Res-Nova's 4.33.0-rc1 — contribute upstream on a separate physlib checkout/toolchain, do not merge toolchains.
