# The Cassini quadrupole is the alignment term

Witness: `audits/2026-12-11/shear_cross_term.py`, exit 0. Grid `nv=900`, `nxi=160`. `a0 = cH0/(2π)` at `H0 = 67.4`, `g_e = 1.9×10^{-10}`.

The QUMOND integrand uses `y² = η_N² + v⁴ + 2 s η_N v² ξ`. The parameter `s` multiplies only the angle between the internal field and the external field. `s = 1` is standard QUMOND. Isolated galaxies have `η = 0`, so `y = v²` and `μ_std` does not depend on `s`.

| s | Q2 (10⁻²⁷ s⁻²) | Park 1.6 ± 1.8 |
|---|---|---|
| 1.00 | 16.661 | +8.37σ |
| 0.50 | 2.965 | +0.76σ |
| 0.20 | 0.469 | −0.63σ |
| 0.00 | 0 | −0.89σ |

`s = 1` reproduces the earlier unscreened value. The largest `s` still inside the Park band is `0.534` at 1σ and `0.649` at 2σ, for both `g_e = 1.9×10^{-10}` and `2.4×10^{-10}`.

The same factor is the scalar

```text
Y_s = |g|² − 2(1−s)(ê·g)|g_e| + 2(1−s)|g_e|²
```

with `ê` the external-field direction. At `s = 1` this is the full acceleration invariant. Isolated galaxies have `g_e = 0`, so `Y_s = |g|²` for every `s`.

NOT claimed: a covariant shear operator, a change to the SPARC fit, or a pass of every external-field test. This is the size of the cross term Cassini allows.
