# Does disk geometry restore the standard law? [D]

R. W. Yett program, follow-up to #531. **No in the pooled statistic;
no reliable population winner.** This tests an isolated QUMOND extension,
not a change to the adopted AQUAL law or an AQUAL disk solve.

Run here with `OPENBLAS_NUM_THREADS=1 SPARC_DATA_DIR=... python3 disk_shape.py`
and compare `disk_shape_output.json`. The digest covers concatenated raw
files in sorted filename order. Same acceleration residuals and masks as
`sparc_mu_shape_sweep.py`: 175 files; D512-2, NGC6789, UGC00634 and
UGC07232 have fewer than five rows; 171 systems, 3373 points. Freeze
stellar disk/bulge M/L=0.5/0.7, a0=1.1607e-10 m/s². Use signed V|V|/R
for component accelerations; σ=2V δV/R for the observed V²/R.

## Source assumption

Rotmod gives midplane forces, **not unique 3D densities**. Fit only
baryonic forces, never observed velocities: disk plus gas as nonnegative
azimuthal Plummer rings of radii a and softening h a; bulge as spherical
Plummer components. Each potential is the ring average of
−GM/√(R²+a²−2Ra cos φ+z²+b²); differentiate under the integral.
Use 72 logarithmic scales per component; divide residuals by absolute
target with a 5% peak floor, weakly penalize mass (see `reconstruct`).
The h=.15 median/90th-percentile/max RMS reconstruction errors on used
radii are 4.4e−7/0.055/0.600 a0. Near-interpolation is not independent
validation of thickness, gas morphology or the extrapolation.

## PDE

Solve ΔΦ=div(ν∇Φ_N), y=|∇Φ_N|/a0 and ν=x(y)/y from #531.
In t=log(r/kpc), project r(ν−1)∇Φ_N onto (P_l, ∂θP_l) with
coefficients (A,B). For the extra potential u_l,

    u''+u'−L u = A'+A−L B,   L=l(l+1).
    w=u'−A,   w''+w'−L w=L(A−B').

The regular monopole has w=0. Solve even modes through n with zero
w at both ends (five log units beyond data), n Gauss nodes on the
upper hemisphere and centered differences Δt=1/n. Add Σw P_l(0)/r
to the algebraic midplane field. This retains the curl correction
without differentiating the Newtonian density. Tests cover direct ring
quadrature, a spherical control, Newtonian limit, Kuzmin sheet and a
manufactured nonzero quadrupole.

## Scores and fragility

Each receipt triple = algebraic on reconstructed field, full PDE,
original algebraic plus reconstructed correction (sensitivity only).
For h=.15 the PDE scores are:

| n | standard | simple | simple minus standard |
|---|---:|---:|---:|
| 24 | 253123 | 175498 | −77625 |
| 48 | 253285 | 174331 | −78954 |
| 96 | 253066 | 173923 | −79144 |

The #531 original gap is −56659; −60049 was the best grid point.
Now the 25-point grid minimum is (1,2), identical to simple to table
precision; (1,1.75) scores 174828. The simple-minus-standard gaps at
h=.08 and .25 are −74924 and −74233 (three-law checks only). Do not
resolve the fine grid ranking from this: thickness alone can switch it.

Only 85/171 favor simple. Resampling whole galaxies with replacement
(20000 draws, seed 531, fixed predictions) gives a descriptive 2.5–97.5%
interval [−200161,+18544] for the summed difference. Removing UGC02953,
NGC2403 and UGC06787 post hoc gives +305, not a replacement sample.
Large absolute residuals, leverage, unmodeled covariance and density
ambiguity prevent interpreting pooled Δχ² as a detection significance.
