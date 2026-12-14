# T9.2 — Live `J_std` inventory inside `ℋ_red`

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTLiveJstdHredInventory.lean`  
**Checker:** `scripts/verify_t92_jstd_hred_inventory.py`  
**Source:** Bridge 001H §2–4; Bridge 001J #2; T7.6 / T8.2  

## Inventory

| Channel | How `J_std` enters | Status |
|---------|-------------------|--------|
| Direct | `ℒ_{Aφ}` has `−b J_std(𝒴)` ⇒ `ℋ_red` gets `+C_g b J_std` | sealed |
| Implicit | `μ = b J_std'(𝒴)` in `Π` / `Δ_red` / local inverse | sealed |
| Quadratic | jet about homogeneous endpoint vanishes | sealed (T7.6) |
| Full explicit `ℋ_red(q,Π)` off-endpoint | — | **not claimed** |

## Non-claims

No closed-form global inverse of the nonlinear momentum map. No stability verdict.
