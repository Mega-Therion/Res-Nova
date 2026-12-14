# H0 — Substrate Identification Packet

**Status:** math closed under SIP · 2026-12-13  
**Lean:** `05_lean_formalization/SubstrateIdentificationPacket.lean`  
**Method:** constitutive hypothesis → theorems → predictions. No external stall.

## Constitutive hypothesis (SIP) — not derived here

For held-direction lean `p ∈ (0,1)`:

1. **Object face:** `x_phys := |∇Φ|/a₀ = odds(p) = p/(1−p)`.
2. **Response face:** `μ_phys = μ_std(x_phys) = x/√(1+x²) = tanh(arsinh x)`.

## Theorems `[D]/`0 sorry`

Under SIP: normalized lean formula; tanh/arsinh; μ_up²+μ_down²=1; odds reciprocity; perfect hold `(1,1/√2)`.

## Predictions (physics)

- **P1:** measured `|∇Φ|/a₀` equals measured odds of the held lean.
- **P2:** measured μ equals `tanh(arsinh x)` at that ratio.
- **P3:** direction swap inverts odds and exchanges μ components.

## Non-claims

- SIP is not derived from the AeST action in this packet (that is a later hinge).
- Postulate-R uniqueness of μ_std is **H1**, not H0.
