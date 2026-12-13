# 🗺️ Corpus Dependency & Inversion Map

> **BRANCH NOTICE (2026-09-20).** This document discusses a retired branch.
> The retired objects named below are $\mathcal{F}_{\text{dual}}$ / `F_dual` and
> $\mu_{\text{dual}}(x) = x/(1+x)$, **falsified 2026-09-12**. The live branch is
> $\mu_{\text{std}}(x) = x/\sqrt{1+x^2}$ (AeST / Skordis–Złośnik). Statements here
> remain valid as mathematics *about* the retired branch; none is a claim about the
> live model.
**Framework:** Chyren / Res-Nova Epistemic Architecture  
**Author:** R.W. Yett ([ORCID: 0009-0001-1303-7190](https://orcid.org/0009-0001-1303-7190))
**Date:** 2026-08-14 (Aligned to v1.5.0, 2026-08-16)  
**Primary Dataset:** 138 Master LaTeX Documents ([`corpus_graph.json`](corpus_graph.json))

---

## 1. Classification Topology (The 3 Node Types)

Every document, claim, and equation in the 138-manuscript corpus is categorized into one of three functional node types:

1. **Root Nodes (`[O]` Research Targets):** Foundational hypotheses upon which downstream results depend, but which currently lack first-principles variational proofs (e.g., the constitutive uniqueness of $\mu(x)$, the $a_0$ scale normalization, the $\Omega_\Lambda = \ln 2$ cosmology conjecture).
2. **Bridge Nodes (Intermediate Reductions & Fits):** Manifold reductions, AQUAL Euler–Lagrange expansions, and SPARC empirical calibrations that connect root hypotheses to physical observables.
3. **Leaf Nodes (`[P]` Formally Certified Theorems):** Mechanically kernel-verified mathematical propositions in Lean 4. Each proof is separately recorded in the R14 physical-ontology ledger. A formal leaf supports a physical claim only when its physical referent, operational quantities, units, regime, governing-law bridge, observable consequence, and falsifier are mapped. A result with no intended physical target is labeled `PURE-MATH` and is not physical evidence.

---

## 2. Global Claim & Dependency Inversion Table

| Node ID / Manuscript | Primary Assertion | Epistemic Tier | Support Type | Upstream Dependencies | Downstream Consumers |
|---|---|---|---|---|---|
| **Root 1: $\mu(x)$ Closure** | Dual-channel $\mathcal{F}_{\text{dual}}'(x) = \frac{x}{1+x}$ is `[P]` algebraic; uniqueness of action in nature | `[P]` (algebra) / `[O]` (closure) | `DualChannelDerivation.lean`, `GODActionKinematics.lean` | None (Constitutive Action) | SPARC fits, Paper 09, Monograph §2 |
| **Root 2: $a_0$ Scale** | $a_0 = c H_0 / (2\pi)$ remains an adopted/open normalization; the standalone Minkowski-Unruh / comoving de Sitter-GH scale comparison gives $a=cH_0$, not $a_0$ | `[O]` Null/Negative Result | Algebraic $2\pi$ cancellation between two separately defined temperature scales; accelerated de Sitter detector response is a distinct cited quadrature relation | De Sitter geometry, detector worldline/response, and an unresolved galaxy-scale constitutive bridge | Tier 0 and strict benchmarks (a₀ fixed in advance) |
| **Root 3: $\Omega_\Lambda = \ln 2$** | Dark energy density matches 1-qubit Shannon limit | `[O]` Conjectural Limit | Entanglement entropy bound ($S_E \le \ln 2$) | Qubit state factorization | Cosmological expansion notes |
| **Bridge 1: Weak-Field AQUAL** | $\nabla\cdot[\mu(|\nabla\Phi|/a_0)\nabla\Phi] = 4\pi G\rho$ | `[C]` Cited Literature | Bekenstein-Milgrom (1984) field theory | Action Principle | SPARC rotation curves |
| **Bridge 2: 5-Fold Cross-Val** | Honest CV retrains $a_0$ per fold (D4.6); working measurement $a_0 = 1.1607\times 10^{-10}$ (μ_std; the 171-galaxy μ_dual $1.116$ is superseded) | `[D]` Empirical Benchmark | 175 SPARC galaxies / 3,391 kinematic points | Fixed population priors / bootstrap | Generalization bounds |
| **Leaf: Lean 4 Modules** | 17 modules (`DualChannelDerivation.lean`, `SOCasimirGenuine.lean`, `TensorSpeed.lean`, etc.) | `[P]` Kernel Verified | Lean 4 / Mathlib proofs (`0 sorry`) | Standard Lean logic | Manuscript Appendix A |

---

## 3. Structural Wiring & Quarantine Rules

```mermaid
graph TD
    subgraph Root Hypotheses [Root Layer: Open Problems [O]]
        R1["Root 1: μ(x) Action Closure & Dual-Channel Identity"]
        R2["Root 2: a₀ Horizon Scale"]
        R3["Root 3: Ω_Λ = ln 2 Cosmology"]
    end

    subgraph Bridges [Bridge Layer: Field Reductions & Benchmarks [C]/[D]]
        B1["AQUAL Weak-Field Field Equation [C]"]
        B2["SPARC 171-Galaxy Empirical Fits [D]"]
        B3["Honest Out-of-Sample CV & Bootstrap [D]"]
    end

    subgraph Leaves [Leaf Layer: Lean 4 Kernel Verified [P] (17 Modules)]
        L1["DualChannelDerivation.lean"]
        L2["GODActionKinematics.lean"]
        L3["ITActionClosure.lean"]
        L4["MuProjection.lean"]
        L5["SOCasimirGenuine.lean"]
        L6["DeSitterExtremal.lean"]
        L7["TensorSpeed.lean"]
        L8["CovariantCompletion.lean"]
        L9["SkordisZlosnikEmbedding.lean"]
        L10["Other Tracked Modules (17 total)"]
    end

    R1 --> B1
    R2 --> B2
    B1 --> B2
    B2 --> B3
    L1 -.->|Mathematical Identity| R1
    L2 -.->|Polynomial Kinematics| R1
    L4 -.->|Trig Geometry| R1
```

### Quarantine Directives
1. **Quarantine of Unproved Cosmological Attractors:** Narrative claims asserting that $\Omega_\Lambda = \ln 2$ is a "derived prediction" are strictly quarantined to the *Motivational Narrative Annex* until a covariant curved-spacetime Lagrangian derivation is produced.
2. **Quarantine of Silent Constitutive Inversion:** In all technical documentation, single-channel $\operatorname{arcsinh}$ is quarantined as correspondence-false (`PAPER_01_NOTICE.md`). Dual-channel $\mu(x)=x/(1+x)$ is proved `[P]` as an algebraic derivative identity, with its physical uniqueness in nature tagged `[O]`.
3. **Hard Boundary on Kernel Verification (R14):** `[P]` certifies deductive inference within Lean's kernel from stated definitions and assumptions. It does not complete a physical claim by itself. Every proof and claimed result must have a physical-ontology ledger row; an incomplete physical bridge remains `[O]` or `[C]` as appropriate, while a theorem with no physical target is recorded `PURE-MATH` and cannot be used as physical support.
