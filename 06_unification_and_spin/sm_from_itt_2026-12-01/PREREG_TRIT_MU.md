# Pre-registration: is the 7669 Higgs locus forced by a symmetry? (2026-12-01, written before the test)

**Context.** In `TRIT_CENSUS.md` stage 3, the doublet 2 × 2 block of the d₃ Higgs mass map drops rank on a codimension-1 locus of the Γ-covariant family. On that locus the spectrum is an exact MSSM.

**Hypothesis.** A symmetry forces that locus, and its small breaking sets μ.

**Tests, in order:**
1. **Smoothness and freeness on the locus.** Find a point of the locus over F_p, where the doublet-block determinant vanishes, and certify X smooth and Γ-free there (msolve).
2. **Centralizer class.** Elements g = (h₁, h₂, h₃) with each h_i in the Heisenberg group of P²_i, independently per factor, taken modulo Γ. This is the qutrit analogue of the Pauli centralizer.
   - g must pass V-parity on every L_a, and the ⟨Γ, g⟩-covariant family must be nonempty.
   - **PASS** for g: on that family the doublet-block determinant vanishes identically, and the triplet block (Wilson line w = (0,1)) stays nonzero.
3. **If test 2 finds nothing:** the qutrit Clifford normalizer, run as a separate step.

**Outcome semantics.**
- **Confirmed (within class):** some g passes. μ = 0 is then a symmetry statement.
- **Not confirmed in the class:** no g passes. The locus is accidental within that class; this does not exclude other classes.

## Results (same day)
**Test 1: PASS.**
- **Locus point.** Over F₆₅₅₂₁ (`trit_locus_fp.py`), a point of the Γ-covariant family (dimension 9) where the doublet-block determinant vanishes. There the doublet block has rank 1 and the total rank is 9. Every other block, including the Wilson-line triplet block, stays full. (In the exact U⁻¹MV⁻ᵀ basis, x-character c pairs with z-character −c.)
- **That member is smooth and Γ-free** (msolve). So the generic member of the locus over C is too, and an exact MSSM with one Higgs pair exists on CICY 7669 [D].

**Test 2: not confirmed in class.**
- All 80 factor-wise qutrit-Pauli candidates, modulo Γ, fail V-parity on L₄ = (1, −2, 0) or L₅ = (2, 2, −3) (`trit_mu_symmetry.py`).
- **Control:** Γ's own elements pass the same check.
- So no factor-wise Heisenberg symmetry acts on this bundle.

**Test 3:** the qutrit Clifford normalizer is next.
