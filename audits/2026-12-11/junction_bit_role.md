# Junction bit role

Witness for `05_lean_formalization/JunctionBit.lean`. The machine-checked
statements are the role split. This note records the arithmetic those
statements separate.

| Object | Value against the KMS law | Role |
| --- | --- | --- |
| Shared factor `2π` on both temperatures | Equilibrium stays `a = c H` | redundant |
| One-sided divisor `c H / (2π)` | Differs from `c H` by the factor `1/(2π)` | constraint |
| Latitude `tanh ψ = 1/(2π)` | Differs from the KMS ratio `1` | constraint |
| Integer winding `2π n` | Differs from `1` and from `1/(2π)` | constraint |

The three named slots are a scalar chirality carrier, its exchange
current, and a leaf boundary datum. No component formula is fixed.

NOT claimed: a spacetime component law for the chirality stress-energy,
a derivation of `tanh ψ = 1/(2π)`, a Madelung-to-Schrödinger equivalence,
or an identification with a measured galactic scale. The latitude stays
the input in `PoincareStep.lean`.
