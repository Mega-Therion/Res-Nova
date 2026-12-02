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

**Test 3: not confirmed. The mechanism is present, but it over-protects** (`trit_clifford.py`).
- **Class.** Qutrit Clifford elements g = (g₁, g₂, g₃) that normalize Γ and preserve the Wilson line w = (0,1). The induced automorphism must be γ₁ ↦ γ₁, γ₂ ↦ γ₁^c γ₂ with c ∈ {1, 2}.
- **Count:** 1,458 candidates per action. 1,440 fail twisted V-parity; 18 per action are valid, with covariant families of dimension 5 or 2.
- **On every valid family:**
  - the doublet-block determinant vanishes identically, so one Higgs pair is forced massless;
  - but the blocks with characters (0,1) and (0,2) vanish too, the triplet block among them. The Higgs triplets are forced massless with it, and the total rank is 7 (1 on a degenerate dimension-2 family).
- **Why it must be so.** An automorphism that fixes the Wilson-line character w fixes every character on the line through w, namely (0,0), (0,1) and (0,2). A symmetry in this class therefore protects the doublets and the w-triplets together.
- **So no Clifford symmetry splits doublets from triplets [D, within class].**

**Status of the hypothesis "forced, then broken": partly supported.**
- A Wilson-line-compatible trit Clifford symmetry does pin the model onto the Higgs locus: its family of dimension 5 lies inside the doublet-determinant hypersurface of dimension 8.
- It also leaves the triplets massless. An exact MSSM point needs that symmetry broken in a direction that stays on the Higgs hypersurface while giving the triplets mass. Test 1 shows that such points exist.

**Not checked:** smoothness of members of the symmetric family.

## Follow-up: smoothness at the symmetric point, and the breaking directions (`trit_breaking.py`)
**A. The Clifford-symmetric families are singular** [D, exact over F_p].
- All 18 valid symmetries were checked, across both actions and both shears (phase-gate type, e.g. diag(1, ω, 1) on each factor). Each family has dimension 5.
- A random member of every family is singular, and the first one checked is also not Γ-free.
- So the symmetric point is not a valid compactification. The extra massless triplets there are the usual extra states of a singular point.

**B. Breaking along the Z3-charged moduli gives the smooth exact MSSM.**
- Under g, the 9 complex-structure directions split into 5 fixed and 4 charged (Z3 charges 1, 1, 2, 2). The charged ones are the 4D singlets whose VEVs break g.
- Starting at a symmetric point (rank 7) and stepping along charged directions while staying on the Higgs hypersurface (f = 0):
  - the doublet block stays at rank 1, so the Higgs stays light;
  - the triplet entry becomes nonzero and grows as ε² (1.25e-3 at ε = 0.01, 1.13e-2 at ε = 0.03);
  - the total rank becomes 9, an exact MSSM.
- Generic points of the Higgs hypersurface are smooth and Γ-free (test 1).

**Reading [O].**
- In this trit model the symmetry that would force μ = 0 exists only on a singular stratum.
- The physical, smooth MSSM is reached by giving the charged singlets VEVs. That one step resolves the singularity and gives the triplets a mass of order (VEV)², and it keeps μ = 0 as long as the deformation stays on the Higgs hypersurface.
- So "forced, then broken" holds, with a twist: the forcing point is singular. Within this class, μ = 0 is not protected by an exact symmetry of a smooth compactification, unlike Bundle I's Z2.
