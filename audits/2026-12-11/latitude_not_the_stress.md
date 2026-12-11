# The stress booking is not the circle latitude

Witness: `audits/2026-12-11/latitude_not_the_stress.py`.

| Number | Role |
|---|---|
| 4/3 | Abraham factor. Not `1/(2π)`. |
| −1/3 | Binding stress. Not `1/(2π)`. |
| 1 | Booked factor. The high-acceleration end of `μ_std`. Not `1/(2π)`. |

`μ_std(x) < 1` at every finite celerity, so no finite acceleration has response equal to the booked factor. At the circle celerity the response is `1/(2π)`, which sits on the curve and is a different number.

NOT claimed: a derivation of `tanh ψ = 1/(2π)`, or a measured galactic scale. The latitude stays an input.
