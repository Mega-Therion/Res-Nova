/-!
# Physlib classical substrate — citation pin (Tier 7.1)

**Tier:** T7.1 of `physlib-jacobi/TIER7_SPINE.md`  
**Rule:** cite, do not import. Res-Nova Lean 4.33.0-rc1 cannot lake-depend on
physlib (Lean 4.36.0). This module records the closed classical tip so AeST /
Bridge 001 work does not re-prove Hilbert-space Jacobi or the EM Legendre template.

## Pinned tip

- Repo: `Mega-Therion/physlib`
- Branch: `grok/jacobi-ladder-stage2`
- Full SHA: `65b90a207aa3f0543a2e17f42e219b51abdc29c0`
- Short: `65b90a2`
- Crosswalk: Hood artifact `2026-12-12__grok__physlib-t63-res-nova-cite`
- T6.3 map: `physlib-jacobi/t63-res-nova-citation-bridge.md`

## What Res-Nova may treat as given substrate

| physlib endpoint | Name / location (fork) |
|------------------|------------------------|
| Poisson + Jacobi (ContDiff 2) | `poissonBracket_jacobi` — T2–T4 |
| Hessian / secondFDeriv transport | `Physlib/Mathematics/Calculus/Hessian.lean` — T3 |
| Sp / type-2 / cotangent lifts | `CanonicalSymplectic.lean` — T5.4–T5.19 |
| Dirac correspondence motif | `QuantizationCorrespondence.lean` — T6.1 |
| EM Legendre `H = π·∂₀A − L` | `ElectromagneticHamiltonBridge.lean` — T6.2 |

## What this does **not** grant

- AeST constitutive `F(Y,Q)`, `μ_std`, SPARC, or Cassini claims
- Field-dependent Poisson tensors / hypersurface-deformation algebra
- Identification of a tensor field with its dual density
- Any `[P]` / `[D]` physics upgrade without a Res-Nova receipt

Consumers: `AeSTHamiltonianLegendre`, `Hamilgrangian`, `JacobianLadder`,
and Bridge 001 / issue #316 work. Field-space pairing for ADM is specified in
`docs/T7_FIELD_SPACE_PAIRING.md` (not proved here).
-/

namespace ResNova.PhyslibClassicalSubstrateCite

/-- Documented physlib fork tip carrying T0–T6 classical + bridges. -/
def physlibForkTipSha : String :=
  "65b90a207aa3f0543a2e17f42e219b51abdc29c0"

/-- Short form used in Block / Hood receipts. -/
def physlibForkTipShort : String := "65b90a2"

/-- Sanity: short tip length is 7 hex chars (matches Hood / Block receipts). -/
theorem tip_short_len : physlibForkTipShort.length = 7 := rfl

/-- Full tip length is 40 hex chars (git SHA-1). -/
theorem tip_sha_len : physlibForkTipSha.length = 40 := rfl

end ResNova.PhyslibClassicalSubstrateCite
