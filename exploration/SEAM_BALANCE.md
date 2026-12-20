# K1/K6: what a static source must supply [D]

R. W. Yett research program. Extension of [The-Hood #95](https://github.com/Mega-Therion/The-Hood/pull/95).
Run `python3 exploration/seam_balance.py`. Necessary distributional
conditions only, **not** a solution of the bulk equations.

Use c = hbar = 1, M a length, bare G from the common action, and Gaussian
normal distance l. Write ds² = -N²dt² + dl² + r²dΩ², A = ∂t/N,
φ = qt + ψ(l). Reflect r,N,ψ evenly across l=0, with continuous fields
and bounded one-sided derivatives at each fixed ε>0. Adopt the separable
F* branch (see `F_STAR_EXPLICIT_CONSTRUCTION_2026-12-18.md`).
Set C=2-K_B>0, D=N', u=ψ', a=D/N on the plus side, j=J'(u²)
with spatial free function C J(Y). Primes on fields denote d/dl.

After imposing the unit constraint, the derivative terms beyond Einstein
in `COMMON_ACTION_SPEC_2026-12-17.md` are, per r² and solid angle,

    L = K_B D²/N + 2 C D u - C N [u² + J(u²)].

The Q-only term depends on q/N, not D. A source-free scalar has
[∂L/∂u]=0, hence u(1+j)=a by reflection. The lapse equation gains
−[∂L/∂D]/2 = −2βa in its energy component, β=K_B+C/(1+j).
There is no r' here and hence no angular delta term. These constrained
variations are necessary for any full solution within the ansatz; they
do not enforce the independent vector equation.

Test the Schwarzschild **one-sided data**, not a presumed AeST exterior:
r=2M(1+ε), r'=f=√(1−2M/r), a=M/(r²f). In units 8πGM multiplying
the required material surface stresses, with B=2Ma=1/[2√ε(1+ε)^(3/2)],

    d = −(4ε+β) B,   p = (1+2ε) B,   d+p = (1−2ε−β) B.

Switch the entire extra sector off for GR (β=0). The GR density tends
to zero but the aligned branch requires a **diverging negative density**
for β bounded below by a positive constant. For K_B=0.5 and 0≤j≤1,
β≥1.25, so even tangential NEC fails. Those parameters are illustrative,
not a viable PPN fit. The same sign holds for 0<K_B<2 and j≤1.

## Quantum tests [D, conditional]

* A massless conformal scalar intrinsic to the static shell has
  ω_l=(l+1/2)/r from ξ=1/8, curvature 2/r² and degeneracy 2l+1.
  With zeta subtraction and no finite wall counterterm its vacuum
  energy is ζ(−2,1/2)/r=0. Squeezing oscillators adds
  Σ_lm ω_l sinh²(s_lm) ≥ 0 (finite-energy states). A spatially uniform
  negative shell cannot come from that state. This is not a bulk vacuum.
* The flat ideal electromagnetic Casimir gap of proper width b has
  integrated (energy, parallel, normal) = (−A,A,−3A), A=π²/(720 b³)
  (Brown & Maclay, Phys. Rev. 184, 1272). Matching energy alone sets
  b³=π²(8πGM)/(720 |d|). It leaves both the normal stress and, generically,
  the wrong parallel stress. Any trace-free combination with net zero
  normal stress requires −d+2p=0; the junction instead requires
  (2+8ε+β)B>0. Plate supports, anomalies and counterterms need separate
  accounting. The flat estimate requires b small on curvature and
  acceleration scales, not assumed at Planck distance.
* Even adding a tunable vacuum surface term V (pressure −V) to positive
  conformal radiation U (pressure U/2) requires U=2(d+p)/3, V=(d−2p)/3.
  Negative U rules this out on the j≤1 aligned branch.

**Open:** a nonconformal renormalized bulk state, finite layer and support
action, independent vector and metric equations, and stability. A null
integral for a recombiner is not this static tensor. No radius is selected.

## Independent real-algebra checks

From the repository root run `coqc 05_formal_triprover/shell_portal/ShellPortal.v`
and `isabelle build -d 05_formal_triprover ShellPortal`. The two provers
check `aligned_nec` and `no_traceless_shell` after division by B>0, and
`portal_det` for the companion [singlet model](DOME_PORTAL.md). Coq uses
standard real-number assumptions (printed by the file). These proofs
start at the reduced equations, not the action or a quantum state.
