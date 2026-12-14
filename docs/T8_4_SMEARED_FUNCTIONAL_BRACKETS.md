# T8.4 — Explicit smeared functional brackets (beyond T7.7)

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTSmearedFunctionalBrackets.lean`  
**Checker:** `scripts/verify_t84_smeared_brackets.py`  
**Source:** Bridge 001H §5; BSZ arXiv:2307.15126 Eqs. (51)–(59)  

## What advanced past T7.7

| Object | T7.7 | T8.4 |
|--------|------|------|
| `{D,D}` | constant fields → `[ξ,η]=0` | linear fields → `[A,B]=AB−BA` nontrivial |
| `{H,H}` | shape `N∇M−M∇N` | Fourier / plane-wave factor `i(q−k)e^{i(k+q)·x}` |
| `{D,H}` | `ξ·∇N` | Fourier amp form `(ξ·k)·amp` |
| Closure | citation markers | finite 3-generator Jacobi on sparse `C` |

## Result

Smeared hypersurface-deformation algebra sealed on a **finite-dimensional / Fourier prototype** with explicit structure functions. Algebra relations match BSZ (51)–(59) shapes.

## Explicit non-claims

- Not a term-by-term functional Poisson expansion of live `ℋ_red` densities on infinite-dim ADM fields.
- No global AeST stability / runaway from this algebra seal.
- Inheritance of the algebra from spacetime diffeomorphism invariance after auxiliary elimination remains a Bridge 001H / BSZ citation (as in T7.7).
