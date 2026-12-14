# Collinear rapidity addition

Witness: `audits/2026-12-11/poincare_addition.py`.

| Reading | Relation |
|---|---|
| Relativistic latitude of a sum | `(tanh ψ₁ + tanh ψ₂) / (1 + tanh ψ₁ tanh ψ₂)` |
| Galilean sum | `tanh ψ₁ + tanh ψ₂` |
| Agreement | one rapidity is zero, or the two cancel |
| Circle latitude composed with itself | different from `1/(2π)` and from its double |
| Circular pair | `sin² + cos² = 1` |
| Nonzero hyperbolic pair | `sinh² + cosh²` leaves that circle |
| Response | `μ_std(sinh(ψ₁+ψ₂))` equals the composed latitude |

The latitude stays the input in `PoincareStep.lean`.

NOT claimed: a derivation of `tanh ψ = 1/(2π)`, an identification with a measured galactic scale, or a spacetime component of the chirality stress-energy.
