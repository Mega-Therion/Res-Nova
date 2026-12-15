# D3-alpha zero-mode boundary and compensated-background design

Status: boundary certificate `[D]`; design requirements `[O]`. This note does **not** decide the spiral held/dragged branch.

## Exact boundary

`zero_mode_boundary_certificate.py` evaluates the two safe-JSON snapshots of the constrained 10×10 linear AeST matrices produced by `aest_mond_bg_fast.py` at one exact rational point:

- `K_B = 1/2`, `K2 = 75`, `Q0 = 1/10`;
- `x = 3/4`, hence `J' = 3/5` and `2YJ'' = 48/125`;
- `g = 10731/200000000`, the exact terminating decimal form of `(3/4)(2·3.577e-5)`;
- `k = 100`, `qbar = 0`, `omega = 0`.

At `g = 0`, the static re-slicing direction

```
du_z = i k Lambda,    δφ = -Q0 Lambda,
all metric components and the transverse aether component zero,
```

is an exact null vector in both orientations. Finite-field reduction at `p = 1000033` has rank 9. Together those facts certify exact rank 9/nullity 1: the expected flat-background zero mode is present and unique in this finite-dimensional ansatz.

At the nonzero uniform gradient, the same finite-field reduction gives:

| matrix | rank mod p | determinant residue mod p | exact consequence |
|---|---:|---:|---|
| parallel | 10 | 277401 | exact rank 10, nullity 0 |
| perpendicular | 10 | 674900 | exact rank 10, nullity 0 |

Because `1000033 = 1 mod 4`, `iota = 350504` represents the imaginary unit in the finite field (`iota² = -1 mod p`). All substituted matrix entries are rational-complex and all denominators are invertible modulo `p`. If either exact determinant vanished over `Q(i)`, its finite-field residue would vanish. It does not. The loss of the homogeneous static zero mode is therefore an exact algebraic boundary, not numerical conditioning.

The machine-readable receipt is `ZERO_MODE_BOUNDARY_CERTIFICATE_K275.json`. Its certificate inputs are the two small safe-JSON matrix snapshots, with these sha256 digests at generation time:

- `zero_mode_matrix_par_K275.snapshot.json`: `61d40caeb7cbd5fb99b7244bcec9b74a853be441f84ad041035ceb1e345d44e9`
- `zero_mode_matrix_perp_K275.snapshot.json`: `a7e0b6cd1a05d150b7ddb737982dd36973df11a983eedb959721e5954cc46ca2`

The snapshots carry their field order explicitly (`h00,h0x,h0z,hxx,hyy,hzz,hxz,ux,uz,phi`) and are small auditable certificates, unlike the large regenerable builder matrices that remain gitignored.

## Residual anatomy

The flat static-shift direction fails in only a few rows when the uncompensated gradient is switched on:

| orientation | nonzero residual rows |
|---|---|
| parallel | `h00`, `hzz`, `uz` |
| perpendicular | `h0x`, `hxz`, `ux` |

This is the useful design signal. The failure is not a generic loss of every symmetry direction; it is concentrated in the metric/aether rows tied to the background-gradient orientation. A compensated construction must either cancel these rows through a consistent metric/background response or show that the physical zero mode is genuinely lifted.

## Boundary, not verdict

This certificate does not say AeST is wrong, and it does not say the spiral row is dragged. It says the uncompensated scalar-only uniform-gradient matrix cannot by itself answer the homogeneous zero-mode question. Two possibilities remain open:

1. the missing metric/background compensation restores a generalized re-slicing zero mode; or
2. a consistent local MOND background really lifts that mode, in which case the lift must be computed directly rather than inferred from the `qbar` probe.

Consequently the earlier leading-order threshold fit remains what its scope statement already said: a `qbar`-offset inertia measurement whose transfer to the `∇²ϕ` lift is unproved. The spiral row remains undetermined.

## Relation to the existing wind-correction pipeline

`BOOSTED_HELD_WIND_CORRECTION.txt` already goes beyond the frozen-metric approximation: it computes metric rows, validates reduction/boost properties of the wind operator, and solves forced corrections. That work is not redundant with this certificate. The certificate isolates a narrower homogeneous question: whether the matrix used for the local zero-mode inertia calculation contains the static re-slicing zero mode at all. The answer for the uncompensated matrix is exactly no at nonzero uniform `g`.

## Compensated-background design requirements

A defensible next calculation must satisfy these gates in order:

1. **Background consistency.** Use a background that solves the coupled metric-aether-scalar constraint system through the order retained. A constant scalar gradient cannot simply be inserted as a free background while its metric/backreaction rows are omitted.
2. **Gauge and re-slicing closure.** Carry the compensating diffeomorphism/re-slicing data explicitly. The candidate zero mode must be allowed to mix scalar, aether, and metric components rather than being restricted to the flat `(du_z, δφ)` direction.
3. **Physical source model.** Replace the infinitely uniform gradient with a controlled source or boundary-flux model (for example a slab/local linear patch with specified continuity conditions) so `∇²ϕ` and the metric response are both represented.
4. **Operator validation.** Before any physics inference, repeat the existing operator validations on the compensated matrix:
   - reduction to the validated flat/tracking matrix in the appropriate limit;
   - exact boost covariance in the condensate-only limit;
   - exact presence or certified absence of the re-slicing null direction at `omega = 0`.
5. **Direct lift extraction.** Extract the response to the actual `∇²ϕ` forcing, not only to `qbar`. Report both the homogeneous zero-mode structure and the forced response. If the zero mode is absent, the coefficient of the lift must come from this direct solve or second-order WKB.
6. **No branch upgrade.** Only after those gates may the spiral row be changed from undetermined. A forced linear correction, a full-rank certificate, or a nonzero residual alone is not branch selection.

## Smallest honest next rung

Construct the compensated local-background operator for one orientation first (parallel is the smaller residual system), repeat this exact finite-field certificate, and record one of two outcomes:

- **compensation restores nullity 1:** identify the generalized null vector and compute its inertia;
- **compensated operator remains nullity 0:** compute the direct static lift from the physical `∇²ϕ` source and treat the zero-mode language as a boundary artifact.

Until one of those outcomes exists, the correct ledger sentence is: **the spiral branch is undetermined; the uncompensated uniform-gradient matrix is exactly insufficient to settle it.**
