# Graph curvature peak of μ_std

Witness for `05_lean_formalization/GraphCurvature.lean`. The machine-checked
statement is the Lean file. The decimals below are arithmetic on that
statement, not an extra theorem.

For `x > 0`,

`κ(x) = 3x (1+x²)² / (1+(1+x²)³)^{3/2}`.

Stationarity is `4u⁴ − 5u³ − 5u + 4 = 0` with `u = 1+x²`. The unique root
above `1` lies in `(5/4, 2)`, so the celerity `√(u−1)` lies in `(1/2, 1)`.

| quantity | value |
| --- | --- |
| root `u` | `1.5080618196937605` |
| curvature celerity | `0.7127845534898750` |
| bend-mass celerity | `0.5` |
| circle celerity `1/√(4π²−1)` | `0.1612097847674147` |
| number `1/(2π)` | `0.1591549430918953` |

Ordering: `1/(2π) < circle celerity < 1/2 < curvature celerity < 1`.
The quartic is negative at the circle celerity and at `1/(2π)`, so the
curvature is still increasing there. Finite-difference curvature at the
critical celerity agrees with the closed form within `5×10⁻⁷`.

Script: `audits/2026-12-11/graph_curvature_peak.py`, exit 0, `CHECK_OK`.

NOT claimed: a measured galactic acceleration, a solved Hubble value, or a
derivation of the latitude `artanh(1/(2π))`. That latitude stays an input.
