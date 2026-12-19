# T8.8 — Term-by-term smeared brackets of the live quadratic constraints

**Date:** 2026-12-19
**Lean:** `05_lean_formalization/AeSTLiveQuadraticBrackets.lean`
**Checker:** `scripts/verify_t88_live_quadratic_brackets.py` (computed on a
discrete canonical phase space — not asserted)
**Source:** T7.6 constraint set (Bridge 001I §2); past T8.4's generic
Fourier prototype; discharges the *finite-dimensional* leg of H3-P1's
term-by-term obligation.

## What was computed

Every live constraint (T7.6) is **linear** at quadratic order, so its
smeared brackets reduce to the canonical symplectic pairing on coefficient
vectors — evaluated term by term on the actual constraint set:

- Lapse: `C_Ψ = Q₀·Π̄ + ∇ⁱΠ̄ᵢ + (1/16πG̃)(∇²h − ∇ⁱ∇ʲhᵢⱼ)`
- Shift: `D_i = ∇ʲΠ̄ᵢⱼ`

## Results

| Bracket | Value at quadratic truncation | Lean |
|---|---|---|
| `{C_Ψ[N], C_Ψ[M]}` | **0** — no canonical pair inside `C_Ψ` mixes its own `p` with its own `q` (momentum pieces are conjugate to `(φ,A)`, the only configuration piece is on `h`) | `cPsi_shape_bracket_zero` |
| `{D[ξ], C_Ψ[N]}` | nonzero only through the h-channel — the drag of the Lichnerowicz piece; the linearized `{D,H} = H[£_ξ N]` structure | `d_cPsi_only_h_channel` |
| `{D[ξ], D[η]}` | **0** — `D` is linear in momenta; `D[[ξ,η]]` is quadratic-order | `dCons_bracket_zero` |
| antisymmetry | exact | `bracket_antisymm` |

## The finding (honest version)

**The linearized HSD algebra is exactly reproduced by the live theory's own
constraints** — the `{H,H} = D[q#(N∇M−M∇N)]` right side of the full algebra
is a *cubic-order object* and cannot appear at this truncation, exactly as in
linearized GR. This is the first bracket result computed from the theory's
actual constraint coefficients rather than a generic prototype.

What it discharges of H3-P1: the reduced-sector functional-bracket leg at
the working (quadratic) truncation. What it does not: the full nonlinear
functional Poisson expansion from the live reduced action — that is where
the `{H,H}` structure constants live, and it remains the single open
obligation for both the Dirac closure and the nonlinear-stability question.

## Non-claims

- Quadratic truncation only; not the full nonlinear functional Dirac
  expansion (Lean `no_full_nonlinear_dirac` marker).
- No global stability / runaway verdict (T7.8 scope holds).
- 1D lattice stencil for the computed check; tensor structure is orthogonal
  to the pairing question, but the 3D index structure is not re-verified here.
