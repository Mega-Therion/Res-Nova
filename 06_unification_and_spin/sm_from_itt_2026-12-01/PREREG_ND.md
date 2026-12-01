# Pre-registration: the non-diagonal geometric μ-symmetry screen (2026-12-01)

Written and committed **before** the run. This extends `PREREG_ZN.md` to the 16 survivors that the diagonal class could not reach:
- the 12 models on 6770, through swap composites;
- the 4 models on 7487, whose Γ is the full Pauli pair.

## Question and pass conditions
The pass conditions are those of `PREREG_ZN.md`: P-b, P-c, P-d, P-e, and jump-free. Any λ_Ω is allowed, and R and non-R passes are reported separately.

## Candidate class (fixed now)
**6770: 12 models.** Γ acts as diag(1, −1) on all five P¹ factors.
- The candidate g acts as the swap X on a nonempty set F of P¹ factors, and as diag(1, i^a) on the others, with a in Z4.
- κ ∈ μ4.
- Without loss of generality the antidiagonal entry is 1: conjugating by diag(1, √c), which commutes with Γ, takes [[0,1],[c,0]] to a multiple of X.

**7487: 4 models.** Γ = ⟨Z^⊗5, X^⊗5⟩.
- A factor-preserving symmetry of X/Γ lifts to the normalizer of Γ. In PGL(2), the normalizer of the Klein group is S4.
- The Wilson line is trivial only on Z, so it is preserved only by elements that fix Z. These form D4 = V4 ∪ S·V4, with S = diag(1, i).
- That leaves two families of candidates:
  - the centralizer, {I, X, Y, Z}^⊗5 with κ = ±1;
  - the coset S·{I, X, Y, Z}^⊗5, which swaps X and Y, with κ ∈ μ4.
- Γ itself is excluded.
- An order-3 element would permute X, Y and Z cyclically and so move Z. None is possible.

**Out of class.** Factor permutations, already closed for all 88.

## Method (`nd_screen.py`)
**Monomial-matrix Koszul–Bott traces.**
- tr(h | H⁰(Pⁿ, O(k))) sums the phases of the monomials that are constant on the cycles of h.
- tr(h | Hⁿ) = det(h)⁻¹ · tr(h⁻¹ | H⁰(O(−k−n−1))).
- χ_h(X, L) = Σ_S (−1)^|S| κ_S(h) Π_i χ_h(P^{n_i}, L(−q_S)).

Joint multiplicities over ⟨g⟩ × Γ then come from a Fourier transform.

**Families.** The joint eigenspaces of ⟨g, Γ⟩. They are computed exactly over Z[ζ8] by Reynolds projection over the generated matrix group.
- A candidate is valid only if every family is nonempty.
- **V-parity.** g must commute with Γ on every line bundle of V. If it does not, the multiplicities come out non-integral, and the model is recorded as "not a symmetry of V".
- **Coset elements.** A valid element of the S coset permutes the Γ-isotypic components. It is recorded and certified, but not labelled here.

**Order.** Physics first. Then every physics-passing candidate, and a seeded sample of 20 valid ones per pair, is certified with `fp_certify.py`:
- Gröbner bases over F₆₅₅₂₁ with msolve;
- 2 random members;
- a candidate passes if one member is smooth and Γ-free.

## Gates
**Already run, recorded here before the screen:**
- **V-ND1, 84/84.** On 6770, every certified diagonal element reproduces the linear-form engine exactly: per-component multiplicities and labels. The top-Yukawa label is compared only where it is defined, i.e. where μ is forbidden.
- **V-ND2, 252/252.** Holomorphic Lefschetz on 7487: χ_γ(X, L) = 0 for every γ ≠ 1, on O_X and all 15 bundles of all 4 models. This tests the swap traces and the Hⁿ determinant twist.
- **V-ND3, 16/16.** χ_h(O_X) = 1 − λ_Ω(h)⁻¹.
- **F_p certificate controls.**
  - Accepted, as they should be: the 6770 generic family and the g4 family.
  - Rejected, as they should be: three known-bad 6770 families, and four candidates that the Bernstein–Kushnirenko certificate rejects as singular.

**During the run:**
- P-c must hold on every jump-free candidate–model pair, otherwise the run is void.
- Any pass gets the Koszul E1-page jump analysis.

## Outcome semantics
As in `PREREG_ZN.md`.
