# H1 — Constitutive μ_std selection packet

**Lean:** `05_lean_formalization/ConstitutiveSelectionPacket.lean`  
**Method:** constitutive inputs → theorems → predictions.

## Inputs (constitutive)

1. Postulate R ⇒ celerity family `μ_C(x)=x/√(C²+x²)`.
2. Normalization `μ′(0)=1` ⇒ `C=1`.

## Theorems

- `μ′(0)=1` forces `C=1`.
- Therefore `μ_C = μ_std`.
- Fisher identity `F′²·ℐ_±(μ_std)=x⁴`.
- On `0<m<1`: Fisher identity ↔ `m=μ_std(x)`.

## Predictions

- **P1:** Any law realizing Postulate R + μ′(0)=1 yields μ_std.
- **P2:** Crossover data match `x/√(1+x²)`, not `x/(1+x)`.

## Non-claims

- Postulate R not derived from AeST action in this packet.
- Odd Fisher k=3,5 out of scope.
