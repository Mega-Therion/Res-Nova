# Light, information, geometry

**Date:** 2026-12-13
**Tier:** the Minkowski identity is `[C]`. The digit dictionary and the cascade order are `[O]`.
**Not a canon change.** This note does not derive `μ_std`, `a0`, or `1/(2π)`.

## 1. Light `[C]`

A future null momentum in one spatial dimension, with energy `E > 0` and `c` the speed of light, is

```
k_+^μ = (E/c) (1, +1),    k_-^μ = (E/c) (1, -1).
```

Each squares to zero: `k_+·k_+ = k_-·k_- = 0`. Each is light. Neither has a rest frame. A Lorentz boost of rapidity `φ` multiplies one energy by `e^{-φ}` and the other by `e^{+φ}`. The boosted objects are still null. That is light producing light: the Lorentz image of a null ray is a null ray. There is no interaction vertex in this statement.

## 2. Information `[O]`

The adopted dictionary, taken from the balanced ternary alphabet `{-1, 0, +1}`:

- the digit `+1` names `k_+`;
- the digit `-1` names `k_-`;
- the digit `0` names the frame in which those two spatial momenta cancel.

`+1` and `-1` are not the same digit. They are opposite, and their vector sum is the timelike total

```
P^μ = k_+^μ + k_-^μ = (2E/c) (1, 0).
```

`P` is not light. `P·P = (2E/c)^2`, so the invariant mass is

```
M c^2 = 2E.
```

The ternary sum `x + x + x = 0` is a different operation. It is not this vector sum. Nothing here derives the alphabet from the rays, or the rays from the alphabet. The dictionary is a naming.

## 3. Geometry `[C]` for the angle, `[O]` for its origin

A boost of rapidity `φ` acts by

```
E'   = E cosh φ - p c sinh φ,
p' c = p c cosh φ - E sinh φ.
```

On the pair above, the center-of-momentum frame is the frame with total spatial momentum `0`. In that frame `φ` has done its work: the two digits have cancelled and the remainder is `M c^2 = 2E`. This is `E = mc^2` for the composite, at rapidity zero relative to `P^μ`.

The angle is the rapidity of the Lorentz group. The digits say when the total spatial momentum has vanished. They do not compute `φ`. Carrying the angle in from the Lorentz group, rather than deriving it from the trit, is the choice that makes the identity true.

## 4. What the mass hands on `[O]`

A rest mass is the precondition for a rest frame, and a rest frame is the precondition for a proper time `τ`. On the dragged branch the clock is `φ_clock = Q_0 τ` and the aether is `A_μ = -∂_μ τ`. The factor `Q_0` cancels. It does not set `M`, and `M` does not set `Q_0`.

The later regimes are not calculated from `M`:

- Newton is the slow, weak limit of the metric theory;
- Einstein is the relativistic strong-field regime;
- the outer disk is `μ_std(x) = x/√(1+x^2)` with `x = |∇Φ|/a_0`, an adopted map;
- the cosmos is the null seam, where only light remains.

Listing them after the rest mass is the cascade order. It is not a derivation of those laws from `k_+ + k_-`. The order is: null rays, the naming of those rays by `{-1, 0, +1}`, the rapidity to the cancellation frame, the invariant mass, and only then the existing regimes of the theory.

## 5. What the loop counter counts `[O]`

`BalancedArithmetic.lean` proves that `(+1) + (-1)` under `balAdd` is the digit `held` (`0`), and that the interior of that digit is the loop counter

```
LoopCounter = (ZMod 4 × ZMod 3) × ℕ.
```

Phase by station, station unbounded, cardinality `ℵ₀`. The file makes no physical claim. This section names what that counter counts. It does not change the proofs.

The counter counts returns of one and the same closure. The base point does not advance.

- Station `0` is the start, before any return.
- The first return is the holonomy `-1`. A fermion transported once around the closed loop is the state it started as, multiplied by `-1`.
- The second return is the holonomy `(+1)`, because `(-1)` composed with `(-1)` is `+1`. The state matches itself.
- Further stations continue the same way. The `ℕ` factor is how many times the closure has been traversed. The `ZMod 3` factor stays the digit alphabet.

The `ZMod 4` factor is the turn. `BalancedArithmetic.lean` defines `phaseToFourth : ZMod 4 → FourthRoot` by `k ↦ iᵏ`, with `FourthRoot = {1, i, -1, -i}`, and proves it is a homomorphism:

```
phaseToFourth (a + b) = phaseToFourth a * phaseToFourth b.
```

One step is `i`. Two steps are `i * i = -1`, the order-2 element. Four steps are `1`, since `4 = 0` in `ZMod 4`. The inverse `fourthToPhase` reads the roots back to residues, `1, i, -1, -i` to `0, 1, 2, 3`. `fourthToPhase_phaseToFourth` and `phaseToFourth_fourthToPhase` say the two composites are identities, so the turn and the fourth roots are isomorphic. This is algebra inside the proved phase. It is not a rapidity, not a temperature, and not a value of `a0`.

This naming stays inside `balAdd`. It does not turn the digit `0` into the invariant mass `2E`. The vector sum `k_+ + k_-` and the balanced sum `(+1) + (-1) = 0` remain different additions. The counter is a reading of the second. The mass is a reading of the first.

## 6. What halts the station `[P]` for the refusal, `[O]` for the freeze

`BalancedArithmetic.no_uniform_station_halt` proves that for every proposed bound `N` there is a station `n > N`. The counter does not stop itself. Bounding every station would make `LoopCounter` finite and would contradict `counter_aleph0`.

The halt is therefore external. The adopted reading is that the station is read once, at the closure, and then no longer advances the mass:

```
M c^2 = n k T_* ln 3.
```

`n` is the station at that reading. `T_*` is the temperature of the bath at that reading. `ln 3` is the negentropy of one held digit against the uniform mixture of three. After the reading, `M` stays and `T` may fall. Today's CMB temperature is that fallen bath, not `T_*`.

This formula does not select `n`. `balAdd`, the twelve phase labels, and `phaseToFourth` do not select `n`. Read backwards, a known rest energy and today's `kT` only recover the ratio `M c^2 / (k T_CMB ln 3)`. That ratio is a clock reading. It is not a prediction of the mass.
