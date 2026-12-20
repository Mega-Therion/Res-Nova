# O9: spatial transport versus a driven resonance [D]

R. W. Yett program. Run `OPENBLAS_NUM_THREADS=1 python3 cluster_current.py`
beside `cluster_current.json`. This tests the fixed-aether scalar reduction
of #536 with the untruncated #538 kinetic function. It does **not** evolve
the coupled FLRW vector drive of #528 (head 62be18b3). In particular its
cubic-only spatial prescription is not used here.

## A constraint before simulation

For the shift-symmetric fixed-background model the homogeneous equation
is ∂t K_Q=0. Since K_QQ>0, Q is constant. In homogeneous FLRW it is
a_FLRW³ K_Q that is constant. Neither furnishes a free periodic pump.
An oscillating background must come from additional dynamics, not just
from expanding the cosh. This matters for the initial state specified
in `BULLET_CLOSURE_INSTRUMENT_SPEC.md`.

## Radial experiment

Use c=1, lengths and times in Mpc, dimensionless φ, frozen lapse
N=1−depth/√(1+(r/Mpc)²), flat spatial slices, aligned aether. Divide the
scalar action by a common factor and write its density per proper volume

    K(Q) − W(s) + C (N'/N) s,   s=φ_r, Q=φ_t/N, C=2−K_B,
    K=2 K2 Z0²(cosh Z−1), Z=(Q−Q0)/Z0,
    W'(s)=C s(1+|s|/√(s²+S²)).

K_B=.5, λ_s=1, K2=11.844220944538474, Q0=.1/Mpc, Z0=.003 Q0
are #528 comparison inputs, not a simultaneous PPN fit. Use F* spatial
shape with S=2(1.2e−10 m/s²)/c². W is convex, including at s=0.
The static radial profile s0 satisfies W'(s0)=C N'/N; set the asymptotic
current by sinh Z∞=2 w0 Q0/Z0, w0=1e−7. Then Qb=N∞ Q∞/N.

    ∂t K_Q = r⁻² ∂r {r² N [W'(s)−W'(s0)]},   ∂t s=∂r(NQ).

Initially s=s0; add 200 sinh Z∞ exp(−k²r²/2) to sinh Zb. Here k
is inverse packet width, **not** a Fourier eigenmode. Integrate the
canonical current with velocity Verlet, spherical shell volumes, reflecting
zero flux at 0 and 128 Mpc, Δt≤0.4Δr. The maximum characteristic speed
is bounded by √(2.5 C/(2 K2))<0.40 (a loose bound from W''); the central
packet cannot make a round trip in 306.6014 Mpc (1 Gyr).

For δ denoting departure from the static solution, use relative energy
N[δQ K_Q(Q)−δK + δW−W'(s0)δs]. Differentiation gives a boundary flux
N² δQ δW' times area (inward sign). This positive wave energy excludes
static binding and rest energy. Track it inside 1 Mpc relative to its
initial value. Also integrate the fixed-background fluctuation pressure
N[δK−K_Q(Qb)δQ−δW+W'(s0)δs+δs δW'/3] over the same volume and first
16 Mpc of time, normalized by integrated relative energy. This is the
spatial trace for perturbations holding background gradients fixed,
**not** a cosmological equation-of-state measurement.

For k=1,3,5 Mpc⁻¹, depths 10⁻⁴ and 10⁻³, and Δr=.05,.025 Mpc,
all twelve runs retain <0.001 of initial interior wave energy by t=16
and <10⁻⁶ at 1 Gyr. Maximum sampled global energy drift 0.0003733 (rounded)
(fine <0.00010); the late residual is below numerical accuracy. Fine
pressure ratios span 0.355–0.821. This is transport, not kinetic blowup.

## Independent conditional pump

Prescribe Z=A cos τ with τ=Ωt. Linearize about zero spatial gradient:
u'=p/cosh(A cos τ), p'=−q²u, q=k√(C/(2 K2))/Ω. Integrate both basis
solutions over π, checking unit determinant. At A=.33, q=1.014 the
largest Floquet multiplier is 1.02117; at A=1, q=1.1 it is 1.17819.
At A=0 it is unity. This is a counterexample to inferring stability
from kinetic positivity, not evidence that a cluster supplies Ω.

**O9 remains open.** The freely propagating packet drains, but is not
the stipulated oscillating dust component. Neither its energy nor its
pressure can be substituted into the registered kill/survive cut. A
self-consistent vector/metric-supported oscillatory initial state and its
mass observable are still needed. No merger or lensing inference follows.
