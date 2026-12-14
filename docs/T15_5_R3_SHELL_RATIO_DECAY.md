# T15.5 — ℝ³ shell ratio decay

**Date:** 2026-12-13  
**Lean:** `05_lean_formalization/AeSTR3ShellRatioDecay.lean`  
**Checker:** `scripts/verify_t155_r3_shell_ratio_decay.py`  
**Source:** T14.5 shell family  

## Result

| Item | Status |
|------|--------|
| `I₂(R) = I₁(R)/(1+R)²` | **[D]** |
| Ratio at `R=99` equals `1/10000` | **[D]** |
| `I₃(99) < I₂(99)` | **[D]** |
| AeST ℝ³ falloff theorem | **False** |

## Non-claims

No live AeST field falloff theorem. Closes Tier 15.
