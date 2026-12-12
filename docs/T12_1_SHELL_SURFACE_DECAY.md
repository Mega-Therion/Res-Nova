# T12.1 — 3D shell surface integrand decay

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTShellSurfaceDecay.lean`  
**Checker:** `scripts/verify_t121_shell_surface_decay.py`  

## Result

| Item | Status |
|------|--------|
| `I₂(R)=4π R²/(1+R)⁴` (rate n=2) | **[D]** |
| `I₂(0)=0`, `I₂(1)=π/4` | **[D]** |
| `I₁(1)=π` — n=1 insufficient (order-one) | **[D]** |
| AeST ℝ³ falloff theorem | **not proved** |
