# T15.4 — FLRW Hubble↔friction algebraic identity

**Date:** 2026-12-13  
**Lean:** `05_lean_formalization/AeSTFLRWFrictionIdentity.lean`  
**Checker:** `scripts/verify_t154_flrw_friction_identity.py`  
**Source:** T14.4; T12.4 densitization  

## Result

| Item | Status |
|------|--------|
| `friction(Hubble(ȧ,a)) = -3ȧ/a` (a≠0) | **[D]** |
| Block 3 upgraded to `sealed_kinematic_identity` | **[D]** |
| Blocks 1,2,4,5 | **still owed** |
| Full FLRW quadratic H | **False** |

## Non-claims

No full FLRW H from live `ℋ_red`. No stability.
