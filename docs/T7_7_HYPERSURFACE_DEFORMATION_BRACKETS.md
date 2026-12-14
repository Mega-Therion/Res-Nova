# T7.7 — Hypersurface-deformation brackets (Bridge 001H §5–6)

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTHypersurfaceDeformationAlgebra.lean`  
**Checker:** `scripts/verify_t77_hypersurface_brackets.py`  
**Source:** Bridge 001H §5–6; BSZ arXiv:2307.15126 Eqs. (51)–(59)  

## Result

| Object | Status |
|--------|--------|
| `{D[ξ],D[η]} = D[[ξ,η]]` structure | Lean + SymPy prototype |
| `{D[ξ],H[N]} = H[ℒ_ξ N]` structure | Lean + SymPy prototype |
| `{H[N],H[M]} = D[q#(N dM − M dN)]` structure | Lean + SymPy prototype |
| `N_phys = 6` (endpoint neighbourhood) | Lean `native_decide` + SymPy |
| No tertiary from `(H,D)` sector | marker (Bridge 001H citation) |

Full functional Poisson expansion from the live reduced action is **cited** from Bridge 001H / BSZ (diffeomorphism invariance + local Legendre regularity), not re-derived term-by-term in this slice.

## Non-claims

No new functional Dirac algorithm. No nonlinear / FLRW IR (T7.8). No global stability.
