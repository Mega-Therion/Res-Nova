# Coherence cone and threshold-length boundary

Script: `audits/2026-12-11/coherence_cone_threshold.py` (exit 0). Lean module:
`05_lean_formalization/CoherenceCone.lean`.

## What is machine-checked

For positive proper acceleration `a` and horizon acceleration `aH`, write the
channel mixing sine as

```text
sin phi = a / sqrt(a^2 + aH^2) = mu_std(a/aH).
```

The Rindler cone angle on one horizon period is `theta = 2 pi sin phi`.
`CoherenceCone.lean` proves the exact algebraic equivalence of

```text
theta = 1 radian
mu_std(a/aH) = 1/(2 pi)
a/aH = 1/sqrt(4 pi^2 - 1)
```

and of the full KMS wavelength matching condition

```text
2 pi c^2 / sqrt(a^2 + aH^2) = c^2/a.
```

The same file proves that replacing the full KMS wavelength by the shorter
e-folding length `c^2 / sqrt(a^2 + aH^2)` cannot match the Rindler radius
`c^2/a` for any positive `aH`: that equality would require `sqrt(a^2+aH^2)=a`,
hence `aH=0`.

`#print axioms` for every theorem reports only `propext`, `Classical.choice`,
and `Quot.sound`.

## Numeric witness

The script checks the cone-angle identity on 200 random positive acceleration
pairs (worst relative error `3.522e-16`) and evaluates the circle point:

```text
circle celerity      x0 = 1/sqrt(4 pi^2 - 1) = 0.1612097847674147
mu_std(x0)           = 0.1591549430918953 = 1/(2 pi)
cone angle at x0     = 1.000000000000000 radian
```

At frozen Planck-like `H0 = 67.4 km/s/Mpc`, with `aH = c H0`:

```text
aH                  = 6.548322413981e-10 m/s^2
circle acceleration = 1.055653646946e-10 m/s^2
KMS/Rindler         = 0.9999999999999999
e-fold/Rindler      = 0.1591549430918953
e-fold/KMS          = 0.1591549430918953 = 1/(2 pi)
```

The e-fold/Rindler ratio is `mu_std(x) < 1` for positive `x`; it approaches `1`
only as `x -> infinity`, never at a finite positive horizon acceleration.

## Input boundary

This audit does not derive the physical threshold. The statement that the
Rindler channel carries heat only when its cone angle exceeds one radian, or
equivalently that the full KMS wavelength is the operative coherence length to
match against the Rindler radius, remains an independent physical postulate.
The lean theorem pins the exact algebraic content of that postulate and rules
out the e-fold-length alternative; it does not supply the missing dynamics.

External prior-art note: Margetts & Margetts, *What horizon thermodynamics can
and cannot give modified Newtonian dynamics* (Zenodo DOI `10.5281/zenodo.24740380`,
2 Dec 2026), states the same one-radian cone transition as **Postulate 2** and
reports that twelve attempted derivations fail. Their OSF status register says
the interpolating-function shape is empirical, the `a0` prefactor rests on a
stated postulate, and the earlier `H0 = 76.80` inversion is withdrawn as
circular. This is convergent external evidence for the input boundary, not
evidence that the boundary has been derived.
