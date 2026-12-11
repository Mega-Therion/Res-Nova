# Oscillation marks against two frozen Hubble values

Script: `audits/2026-12-11/oscillation_marks_comparison.py`.

The gate was fixed before the arithmetic. For a frozen Hubble value, `a_H = c H`. The corpus working acceleration `1.1607e-10` passes only when it lies within a factor of 2 of `a_H` or of `a_H/2`, equivalently `a_H/4 ≤ 1.1607e-10 ≤ 2 a_H`. The circle acceleration and the old divisor `a_H/(2π)` are printed and are not pass conditions. No Hubble value is solved for.

Finite differences of `μ(x) = x/√(1+x²)` agree with the shape marks. The log slope at unit celerity is `4.999999999587e-01`. The absolute second derivative on a grid from `0.02` to `2` peaks at `0.500000`, with value `8.586500954699e-01`.

| Frozen H0 | a_H (m/s²) | a0/a_H | a0/(a_H/2) | floor a_H/4 | circle | old divisor | gate |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Planck 2018, 67.4 | 6.548322e-10 | 0.177252 | 0.354503 | 1.637081e-10 | 1.055654e-10 | 1.042198e-10 | FAIL |
| SH0ES 2022, 73.04 | 7.096283e-10 | 0.163565 | 0.327129 | 1.774071e-10 | 1.143990e-10 | 1.129409e-10 | FAIL |

The working acceleration sits below `a_H/4` at both frozen values, so it is outside the factor-of-2 window around `a_H` and around `a_H/2`. That miss is the measurement. It does not select a new latitude, and it does not put `2π` back into the horizon law.
