# T11.1 — Weighted 1D poly-decay falloff prototype

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTWeightedFalloffPrototype.lean`  
**Checker:** `scripts/verify_t111_weighted_falloff.py`  
**Source:** T10.1 retained; Bridge 001H §1 asymptotic-flat class  

## Result

| Item | Status |
|------|--------|
| Poly-decay majorant `C/(1+R)ⁿ` | **[D]** |
| Unit `n=1` product `= 1/(1+R)²` | **[D]** |
| Witnesses `R=9 → 1/100`, `R=99 → 1/10000` | **[D]** |
| Larger `R` ⇒ smaller product | **[D]** |
| AeST ℝ³ falloff theorem | **not proved** |
| Asymptotic-flat sufficiency (AeST) | **not proved** |

## Non-claims

Prototype for the asymptotic-flat *class*, not a theorem about AeST Cauchy data on ℝ³.
