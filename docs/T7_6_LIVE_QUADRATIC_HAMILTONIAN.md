# T7.6 — Complete live quadratic Hamiltonian + constraint set

**Date:** 2026-12-12  
**Lean:** `05_lean_formalization/AeSTLiveQuadraticHamiltonian.lean`  
**Checker:** `scripts/verify_t76_live_quadratic_hamiltonian.py`  
**Source:** Bridge 001I §2; Safa M₃ reconciliation  

## Result

Regulated live quadratic (`λ₂=0`, T7.5) gravity-coupled coefficient inventory:

| Term | Coefficient |
|------|-------------|
| `Π̄^{ij}Π̄_{ij}` | `2` |
| `Π̂²` | `−1` |
| `|Π̄|²` | `1/(2 K_B)` |
| `Π̄²` | `1/(4 K₂)` |
| `Π̄·(∇φ+Q₀α)` | `−b/K_B` |
| `|B̄|²` | `K_B` |
| `|∇φ+Q₀α|²` | `2b/K_B = 2(2−K_B)/K_B` |
| `J_std` at quadratic | `0` |

Constraints:
- Shift: `∇^j Π̄_{ij} = 0`
- Lapse: `C_Ψ = Q₀ Π̄ + ∇_i Π̄^i + (1/(16π G̃))(∇²h − ∇^i∇^j h_{ij}) = 0`

Deconstrained scalar form: `det M₃ = −b Q₀²/(32 K_B k²) < 0` for all `k>0` (indefinite; agrees with T7.5 `C₀<0`). The A-block threshold `k_IR` is **not** a full-Hamiltonian stability threshold.

## Non-claims

Functional hypersurface-deformation brackets → **T7.7**.  
Nonlinear / FLRW IR → **T7.8**. No global stability verdict.
