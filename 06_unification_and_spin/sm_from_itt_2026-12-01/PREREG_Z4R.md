# Pre-registration: geometric Z4^R screen of the 88 AGLP survivors (2026-12-01)

Written and committed **before** the screen runs. Inputs: `sms202.m` (AGLP line-bundle database, arXiv:1202.1757), the 88 F1–F6 survivors in `AGLP_SELECTION.json`, and the anomaly result P6b in `RESULTS_POSTULATES.md`.

## Question
Which survivors admit a geometric discrete R-symmetry with all three properties?
- It forbids the μ-term.
- It is anomaly-free with Green–Schwarz universality.
- It keeps the top Yukawa.

By P6b the minimal such symmetry is Z4^R (Lee et al., arXiv:1009.0905 / 1102.3595).

## Candidate class (fixed now)
A candidate g is a **diagonal** linear automorphism of the ambient space A = ∏ P^{n_i}:
- every homogeneous coordinate is multiplied by a 4th root of unity;
- normalised by fixing the first coordinate of each factor (each per-factor scalar is removed);
- it preserves every factor and commutes with the freely acting group Γ.

The defining polynomials p_j must be g-eigenvectors, so a special complex structure is allowed. Each p_j is a generic member of its ⟨Γ, g⟩-covariant monomial family, and every allowed eigenvalue choice is enumerated.

**Out of class, stated now.** A null result covers only this class.
- factor permutations;
- swap-type (antidiagonal) elements of P¹ factors;
- phases of order 3, 6, 8 or 12 (Lee's Z6^R, Z12^R, Z24^R and order-8 lifts);
- the 4 survivors on CICY 7487, whose Γ = Z2×Z2 is the Pauli pair (sign flip, coordinate swap) and cannot be diagonalised together with g. That leaves **84 models** in class.

## Method
- **λ_Ω** comes from the residue formula: g*Ω = (∏_i det g_i / ∏_j κ_j) Ω, where κ_j is p_j's eigenvalue. The superpotential phase is λ_W = λ_Ω⁻¹.
- **Charges of the zero modes** come from the ⟨g⟩×Γ-equivariant Euler characteristic of each line bundle, computed by Koszul plus torus-equivariant Bott (monomial and Laurent-monomial characters).
- **Projection.** That character is projected onto the Γ-characters fixed by the Wilson line:
  - Q from H¹(L_a) on χ₃χ₂; u^c and e^c on χ₃²;
  - d^c from H¹(L_a⊗L_b) on χ₃⁻¹; the doublets L and H_d on χ₂⁻¹;
  - H_u from H²(L_a⊗L_b) on χ₂⁻¹ (via Serre duality, λ_Hu = λ_W / λ_H²).

## Pass conditions (all required)
- **P-a.** λ_Ω ≠ 1 (an R-symmetry).
- **P-b.** All H_u bilinears are forbidden. This holds iff no eigenvalue of g on the H¹ doublet block of the Higgs bundle equals its eigenvalue on the H² doublet block. It covers μ and bilinear RPV.
- **P-c.** SU(3)²–SU(2)² anomaly universality (instanton-vertex form):
  λ_W² · ∏λ_Q⁻¹ · ∏λ_{u^c} · ∏λ_{d^c} · ∏λ_D⁻¹ · λ_Hu⁻¹ = 1, where D runs over all doublets in 5̄ bundles (3 L + H_d). The U(1)_Y condition is not imposed.
- **P-d.** The top Yukawa is allowed: some Q from one Higgs-pair bundle and some u^c from the other satisfy λ_Q λ_u λ_Hu = λ_W.
- **P-e.** The special member is smooth and Γ acts freely on it. Certificate: by Bertini, X is smooth off the base loci of the covariant systems, so it suffices that X misses every base locus and every Fix(γ). On each torus orbit this is checked by the Bernstein–Kushnirenko emptiness criterion: some subfamily J has dim(Σ_J supports) < |J|. A candidate whose certificate is inconclusive counts as a fail and is reported separately.

## Validation gates (must pass before any result counts)
- **V1.** With g = 1, the Γ-projected Koszul–Bott virtual dimensions equal the database GCoh and GCoh2 for every line bundle in all 84 models.
- **V2.** λ_Ω(γ) = 1 for every element of Γ.
- **V3.** For every candidate, the Koszul–Bott character of O_X equals 1 − λ_Ω⁻¹, which ties it to the residue formula.
- **V4.** The generic Γ-covariant family of every quotient passes the P-e certificate.

## Outcome semantics
- **Selects.** A strict, nonempty subset of the 84 passes P-a…P-e: the selected models are named [D] and Postulate A gains a criterion.
- **All 84 pass.** The symmetry is available everywhere, so it does not select.
- **None pass.** [X] within this class only; this is not a no-go.

## Side check, same run
"Generic" diagonal symmetries are those under which all Γ-covariant monomials of each p_j share one phase. Lukas–Mishra (arXiv:1708.08943, Table 3) list none for these five quotients, so the expectation is that only Γ survives.
