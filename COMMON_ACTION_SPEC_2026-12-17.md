# Common Action Specification — Phase B (joint statement BLK-3376)

**Date:** 2026-12-17 · **Lane:** Devin (implementation) · **Tier tags:** [P] proved · [D] derived · [C] cited/model input · [O] open · [X] killed

This is the parametrized common action specified completely, per Phase B of the
ratified joint statement. It consolidates `TARGET_D7_COVARIANT_COMPLETION.md` §1,
`TARGET_D9_SKORDIS_ZLOSNIK_EMBEDDING.md`, `TARGET_D8_TENSOR_SPEED.md`, and
`MasterEquationSpec.md` into one audited parameter/action contract.

**Claim boundary (per BLK-3376):** this action is the *live covariant candidate*.
It is not yet checked as the common governing action: this document *files* the
Phase-B specification (the deliverable), but **W11 itself stays open** until the
Lean/audit receipts of §8 exist — filing the spec discharges Phase B, not W11.
The galaxy interpolation `mu_std` and the acceleration scale `a0` are
**adopted inputs**, not derived results.

---

## 1. Action (verbatim candidate, cited)

Skordis–Złośnik AeST, arXiv:2007.00082 eq. (5) [C]:

```
S = ∫ d⁴x √(-g)/(16πG̃) [ R − (K_B/2) F_μνF^μν + 2(2−K_B) J^μ∇_μφ
    − (2−K_B)𝒴 − ℱ(𝒴,𝒬) − λ(A^μA_μ + 1) ] + S_m[g_μν, ψ]
```

with F_μν = 2∇_[μ A_ν], J_μ = A^α∇_αA_μ, q_μν = g_μν + A_μA_ν,
𝒴 = q^μν∇_μφ∇_νφ, 𝒬 = A^μ∇_μφ. Matter couples minimally to g_μν only —
no disformal metric anywhere [P within cited construction].

Retired branch [X]: the generalized-Einstein-aether / disformal ansatz
(`RN-GEA-RETIRED-001`); the c₁,c₂,c₃ couplings do not exist here — the vector
sector carries the single parameter K_B.

## 2. Field basis and constraints

| Field | Type | Constraint / role |
|---|---|---|
| g_μν | Lorentzian metric, signature (−,+,+,+) | dynamical |
| A^μ | vector (aether) | λ enforces A^μA_μ = −1 (unit timelike) |
| φ | real scalar (shift-symmetric) | dynamical; only gradients enter |
| λ | Lagrange multiplier | algebraic constraint field |
| ψ | matter fields in S_m | minimally coupled to g_μν only |

## 3. Free functions and parameters

| Object | Role | Status |
|---|---|---|
| ℱ(𝒴,𝒬) | single free function of two scalars | [C] unspecified — the theory's freedom |
| 𝒦(Q̄) ≡ −½ℱ(0,Q̄) | cosmological slice: shift-symmetric k-essence on FLRW (𝒴≡0); minimum at 𝒬₀≠0 gives dust+Λ | [C] |
| 𝒥(𝒴) ≡ ℱ(𝒴,𝒬₀)/(2−K_B) | quasistatic/galaxy slice | [C] |
| K_B | aether coupling | constrained: c_T=c sector + PPN α₁ = −2K_B ⇒ |K_B| ≲ 5×10⁻⁵ [P bound cited via D8] |
| λ_s | scalar-tracking slope (𝒥' normalization) | [C] model parameter; G_N/Ĝ relation |
| a0 | acceleration scale ~1.2×10⁻¹⁰ m/s² | **[INPUT — empirical, not derived]** (TARGET_O1 closed: no derivation; distinct from named-opens ledger O1, which tracks R′-1/R′-2) |
| ã0 = (1+λ_s)a0 | tracking scale | derived from λ_s, a0 [D] |
| μ_std(x) = x/√(1+x²) | galaxy interpolation, via 𝒥'_std = λ_s·μ_std(x̃) | **[INPUT — adopted constitutive choice]**, live branch `SZStdEmbedding.lean` |
| 𝒥'_tot branch [O] | total-law finite-λ_s candidate, η=λ_s/(1+λ_s), λ_s<11.2788 | model choice, unresolved vs _std |
| G̃ = (1−K_B/2)Ĝ | bare vs quasistatic Newton constant | [D] |

## 4. Field equations

Metric variation (convention note [D]): off-shell δS/δg^μν differs between
holding A_α vs A^α fixed by −E_{A(μ}A_{ν)}; the two coincide on the vector
shell E_A=0 (`AeSTWeakFieldCondensate.metricEuler_eq_on_vector_shell` [P]).

- Einstein-type equation: G_μν + (AeST operator terms in K_B, ℱ, ∇φ, J, F²)
  = 8πG̃ T_μν(matter) — exact coefficient list per SZ eq. (6) ff. [C]
- Vector equation E_A^μ = 0: Maxwellian aether with sources ∝ ∇φ, J [C]
- Scalar equation: ∇_μ[ 2(2−K_B)J^μ − ℱ_𝒴 q^{μν}∇_νφ − ℱ_𝒬 A^μ ] = 0
  (current conservation of the shift symmetry) [C]
- Constraint: A^μA_μ = −1 [P by construction]
- Matter exchange: ∇_μ T^{μν}_{(m)} = 0 — minimal coupling ⇒ matter is
  separately conserved; **no energy exchange between the scalar/vector sector
  and matter at the level of T_μν** [D from minimal coupling; the MOND
  phenomenology enters through the potential split, not an exchange current]

## 5. Quasistatic (galaxy) reduction [D]

g₀₀=−1−2Ψ, g_ij=(1−2Φ)γ_ij, A^0=1−Ψ, φ=φ̄+φ̃, Φ=Φ̂+φ̃:

```
∇²Φ̂ = 4πĜρ ,   ∇·[𝒥'(𝒴) ∇φ̃] = 4πĜρ ,   𝒴 = |∇φ̃|²
```

Matter feels Φ = Φ̂ + φ̃ — literal dual channel. With 𝒥'_std = λ_s·μ_std(x̃),
x̃ = |∇φ̃|/ã0, the scalar equation is of AQUAL form (effective scale set by
ã0 = (1+λ_s)a0); the RAR/AQUAL sector is reproduced in the small-λ_s regime
where the scalar channel's tracking is subleading — the λ_s→0 edge itself is
the deep-MOND/singular limit, not the RAR match. The finite-λ_s total law is
the [O] branch above.

## 6. Perturbative stability in the claimed regime

- Tensor speed: c_T = c exactly in the Maxwellian-aether sector [P, D8];
  GW170817-compliant by construction (no disformal photon metric).
- PPN preferred-frame: α₁ = −2K_B ⇒ Solar-System bound |K_B| ≲ 5×10⁻⁵ [P].
- Ghost/tachyon: scalar gradient energy ∝ 𝒥'(𝒴); stability requires
  𝒥' > 0 and 𝒥'' boundedness in the quasistatic domain — holds for the
  μ_std branch (μ_std>0, monotonic) [D]; cosmological branch requires
  𝒦''(𝒬₀)>0 at the minimum [C, unverified].
- Hamiltonian/constraint audit of the full covariant system: **[O]** — the
  variation gate in `MasterEquationSpec.md` remains the open item; AeST
  canonical viability is cited, not re-derived here.

## 7. What this spec does NOT claim

- a0 derived — no (TARGET_O1 closed; empirical input).
- μ_std derived from ℱ — no; it is the adopted slice of the free function.
- One action covering Chyren Lindblad sector — no; `CHY-LINDBLAD-001` remains
  a separate framework pending a typed bridge contract.
- Information-tension coupling — not present; no term maps κ from the
  tension sector to this action's fields (W11 honest gap).

## 8. Audit receipts expected to close W11

1. Lean: quasistatic variation pair reproduced kernel-side (extend
   `SZStdEmbedding` to the two-Poisson system) — partial [P] already exists.
2. `resnova-audit` census row for every module this spec cites.
3. Parameter table vs. claims ledger cross-check (this file §3 ↔
   PHYSICAL_ONTOLOGY_PROOF_LEDGER).
