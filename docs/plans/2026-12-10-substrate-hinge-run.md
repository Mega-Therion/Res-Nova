# Substrate hinge run

Status: the two machine-checkable rungs named at the pause are in the tree.
Physical identification stays open.

## Proved

`ChiralFisherPotential.lean`

- Negative curvature of `Real.binEntropy` on `(0,1)` is the Bernoulli Fisher information `1/(p(1-p))`.
- The chiral coordinate `m = 2p - 1` multiplies that information by four, giving `fisherChiral m`.
- `auxPot'(s) = (s^2 / 2) * fisherChiral s` for `|s| < 1`.
- That derivative plus `V(0) = 0` selects `auxPot` on `(-1,1)`.

`DeSitterGudermannianBridge.lean`

- If `tanh ψ = 1/(2π)`, then `sinh ψ = 1/√(4π² − 1)`.
- `μ_std` of that celerity is `1/(2π)`.
- The Gudermannian equates `arcsin(1/(2π))` with `arctan` of the celerity.

Both files use only `[propext, Classical.choice, Quot.sound]`. Direct `lake env lean` on each file exited 0. `check_target_inventory.py` reports 203 targets.

## Not proved

Fisher-weighted quadratic response is not dynamically necessary. The screen-entropy postulate is not derived. Acceleration is not identified with celerity. The one-radian cone and `a₀` are not derived. The factor `1/(2π)` is an input of the second module.

## Scores after regeneration

Evidence-bound completeness, not probability of truth:

- narrow formal galaxy-law chain: 70.3%
- full ITT / Res-Nova program: 37.14%
- externally accepted replacement theory: 7.5%
