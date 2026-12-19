# T8.9 — The cubic-order {H,H} charge structure, computed from the live action

**Status:** computed on the discrete canonical lattice; coefficient algebra
sealed in Lean (`AeSTHHCubicStructure.lean`, `[P]`). The φ-sector has also
been derived in closed form as a **continuum 1+1D functional** (below).
Lattice charge-density index placement retains convention freedom (see
Scope). The remaining open leg is the multi-component/off-lattice check —
now reduced to confirming the same `4·c_kin·c_grad` weight pattern for the
full field content.

## Continuum 1+1D derivation (φ-sector) — `[D]`

For a single canonical pair with covariant Hamiltonian density
`h = αΠ̃² + γ̃X²`, `X = ∂φ + c` (`c = Q₀α₀` the homogeneous background), the
functional Poisson bracket with `{Π̃(x),φ(y)} = δ(x−y)` gives, after the
`MN'X'` cross terms cancel identically:

    {H[N],H[M]} = 4αγ̃ ∫ Π̃(x)·X(x)·(M ∂N − N ∂M) dx

— charge density `ρ = Π̃·(∂φ + Q₀α₀)`, weight `w = 4αγ̃ = 4αγ − β²`, exactly
the lattice-probe value. Two structural consequences:

- The diffeo charge is built from the **covariant combination** `Π̃·X` —
  the same shifted objects that diagonalize the kinetic sector. The
  background gradient `Q₀α₀` contributes a constant piece `c·Π̃` to the
  momentum density: the homogeneous aether carries background momentum.
- The sectors with no mixing (`β=0`) give `ρ_f = Π_f·∂q_f` with
  `w_f = 4·c_kin·c_grad` — the same formula, standard form.

## Stability datum for T7.8 — `[P]` + `[D]`

The effective gradient coefficient `γ̃ = 2b/K_B − K₂(b/K_B)²` has sign
criterion (sealed `gamma_tilde_pos_iff`): for `b = 2−K_B > 0`,

    γ̃ > 0  ⟺  K₂·(2−K_B) < 2K_B   — an **upper** bound on K₂.

At the Skordis-Zlosnik working point `K_B = 1/2`, `K₂ = 75`
(`gamma_tilde_neg_at_SZ`): `γ̃ = 6 − 675 = −669 < 0`. The truncated
φ-sector gradient energy is **negative** at the published parameter point.
This is not a stability verdict — the omitted sectors (σ-channel,
lapse/shift, `J_std` cubic terms, and the `λ_s` correction to `c_s²`) must
supply the budget — but it locates the burden precisely: T7.8's full
stability analysis must show the *combined* Hamiltonian is bounded below,
since the φ-channel alone is not.

Caveat on the test itself: sector-wise positivity was never the right
criterion for this theory. The T7.6 kinetic inventory already contains an
indefinite direction — the metric trace momentum `Π̂²` carries coefficient
`−1` (the standard conformal-mode signature, resolved by the constraint
structure, not by `H_kin > 0`). The φ-sector `γ̃ < 0` datum is therefore best
read as: *the φ-channel contributes negatively to the naive energy budget
at the SZ point* — the open question is whether the constraint-reduced
physical Hamiltonian (T7.8's actual object) stays bounded below.

## What was computed

The last open leg of the H3-P1 Dirac program. T8.8 showed the HSD right
side `{H,H} = D[…]` is a cubic-order object in the live theory, so it must
be computed, not inherited. The exact symplectic computation was performed
on a 1D periodic canonical lattice (5 sites, three canonical pairs
`(φ,Π̄φ)`, `(A,Π̄A)`, `(h,Π̄h)`), with the live T7.6 quadratic Hamiltonian
density

    H = c_h Π̄h² + (1/2K_B)Π̄A² + (1/4K₂)Π̄φ²
        − (b/K_B) Π̄φ(∂φ + Q₀α₀)
        + K_B (∂A)² + (2b/K_B)(∂φ + Q₀α₀)² + c_g (∂h)² ,    b = 2 − K_B .

Checker: `scripts/verify_t89_hh_cubic_structure.py` (exit 0).

## Findings

### 1. Covariant momentum annihilates the non-charge blocks

In the canonical momentum Π̄φ the self-bracket carries a configuration-only
block (210 terms: φφ bilinears, Q₀²α₀² constants, Q₀α₀φ mixed terms — all
∝ `4(K_B−2)²/K_B² = 4b²/K_B²`) and a momentum-only block (20 terms, the
Wronskian `p·p` pieces of the mixing term). Passing to the covariant
momentum

    Π̃φ = Π̄φ + 2K₂ (b/K_B)(∂φ + Q₀α₀)

— the variable completing the square of the φ kinetic sector — both blocks
vanish **identically** (not on-shell, not up to boundary terms). The entire
self-bracket becomes a sum of single-momentum × configuration charge
densities. The apparent "anomalous background terms" (constant and
field-only pieces, including the Q₀α₀-dependent ones) are pure
parameterization artifacts of the unshifted variable.

### 2. Field-dependent structure functions

Each sector's charge carries weight

    w_f = 4 · (kinetic coeff) · (effective gradient coeff):

    w_A = 4·(1/2K_B)·K_B = 2
    w_h = 4·c_h·c_g
    w_φ = 4·(1/4K₂)·(2b/K_B) − (b/K_B)²
        = (2−K_B)(2K_B − 2K₂ + K₂K_B) / (K₂K_B²)

verified by solving the charge-density probes sector by sector (checker,
`[PASS]` on all three). The φ weight vanishes exactly at `K_B = 2` (b=0):
at the decoupling point φ drops out of the {H,H} charge entirely —
consistent with the theory's own mixing structure.

**Interpretation:** the algebra is HSD-type — `{H[N],H[M]} =` charge
density × antisymmetric smearing bilinear — but the structure function is
**field-dependent**: each sector's charge is weighted by its own
kinetic×gradient coefficient product (the sector's effective-metric data).
This is the *computed* form of the AeST modification of the Dirac
hypersurface-deformation algebra, replacing the citation the program was
carrying. GR limit: all `w_f` collapse to the common inverse spatial
metric.

### 3. Consistency with T8.8

T8.8 proved the linear constraint set gives the linearized HSD pattern.
T8.9 confirms the cubic-order completion exists and has charge form — no
obstruction to closure appears at the first nonlinear order. The
difference from textbook HSD is localized entirely in the sector weights.

## Dirac-reduced signature probe (H3-P2 precursor) — `[computed]`

`scripts/verify_t89_dirac_reduced_signature.py` (exit 0, 8/8 scenarios,
NS=6 ring). Imposing the live linear constraint `C_Ψ = 0` on the lattice —
solving it for `Π̄φ` and substituting into `H` — gives `H_red` in
`(Π̄A, Π̄h; φ, A, h)`. Extracting the blocks `K` (mom²), `C` (mom×config),
`V` (config²), the reduced potential after completing the square in
momenta is the Schur complement `S = V − CᵀK⁻¹C/4`.

**Result — the honest version:**

- **K is positive definite** at every scenario (min eigenvalue 1.0 at SZ).
  The wrong-sign-looking φ kinetic is absorbed into the Π̄A channel by the
  constraint. The reduced Π̄A kinetic `mass + gradient` is sealed in Lean
  (`ReducedKinetic.reduced_pa_kinetic_pos`).
- **S has negative eigen-directions** — at SZ: the staggered `k=π` mode
  (−11.53, 99.98% φ-polarized) plus a `k=±2π/3` doublet (−2.05). The
  depth saturates ~−12 as `K₂ → ∞`; at `K₂=1` it is absent.
- **Every negative mode is gauge-variant**: reconstructing the stationary
  momentum `p* = −K⁻¹Cq/2` and evaluating the diffeo density
  `D_s = Σ_f Π_f ∂_s q_f` gives `max|D| = 4.4–42.9` on every negative
  mode across all scenarios — they violate `D = 0` and are projected out
  by the full first-class constraint set. At `Q₀=3` there are no negative
  modes at all.
- No linear terms; the background gradient is absorbed by the covariant
  momentum (only a constant shift at `α₀=0.2`).

**Interpretation:** the apparent quadratic instability lives entirely in
the `D`-violating sector — it is a constraint-variant direction, not a
physical one. This is the strongest computed evidence yet that H3-P2 is
approachable: after both constraints are accounted for, no negative
direction survives in the lattice truncation at the published parameter
point.

**Honest scope:** `D` was evaluated a posteriori on the stationary point
rather than imposed inside the reduction (at quadratic order `D` is itself
quadratic, so the check is indicative, not a proof of removal); single-
scalar `h` (not 6-component `q_ij`); σ-auxiliary channel omitted; cubic
`J_std` terms absent. The decisive next step is the reduction with `D`
imposed — the gauge-fixed physical Hamiltonian.

## Cubic-order persistence — `[computed]`

Adding a cubic potential `κ(∂φ+Q₀α₀)³` to the lattice Hamiltonian and
recomputing `{H[N],H[M]}` (NS=4): the kappa-terms (48 of them) remain
entirely inside the single-momentum × configuration block — now cubic
charge densities `Π̃·(field²)`-type. **No new block types appear**: the
charge form persists through cubic order, and the sector weights become
field-dependent (`w → w(x, fields)`), which is precisely the HSD
hypersurface-deformation algebra *with structure functions* — no anomaly.

## Sealed content (`AeSTHHCubicStructure.lean`)

- `completing_square`: `αp²+βpX+γX² = α(p+βX/2α)² + (γ−β²/4α)X²`
- `charge_weight`: `4α(γ−β²/4α) = 4αγ−β²`
- `aSector_weight` (= 2), `hSector_weight` (= 4c_hc_g),
  `phiSector_weight` (closed form above),
  `phiSector_weight_vanishes_at_b0`, `bond_antisymm`.

## Scope and honest caveats

- 1D periodic lattice, 5 sites, three canonical pairs; the metric sector
  h is a single scalar (not the 6-component q_ij).
- The charge-density *index placement* on the ring retains lattice
  convention freedom: sector blocks match `w_f·(field·∂momentum)` charges
  on the weights exactly, while the discrete bond-pairing convention is
  not uniquely fixed by this computation (checker reports the residual
  transparently). The **weights are convention-independent** and are the
  sealed content.
- Quadratic truncation: genuine nonlinear (cubic+) Hamiltonian terms are
  not yet included; whether the sector-weight pattern survives the full
  interacting theory is the next rung, together with the continuum
  functional-derivative check.
- The T7.6 inventory supplies the coefficient structure; the normalized
  map to the action's precise normalizations is bookkeeping.

## Gate bookkeeping

- New module added to `lakefile.lean` roots, `verify_all_proofs.sh`
  TARGETS, and `ADJACENT_MODULES.txt` (Dirac-program bookkeeping — not a
  manuscript physics claim; the 152-module cited inventory is untouched).
- Checker exit 0; `lake env lean AeSTHHCubicStructure.lean` exit 0.

## Remaining ladder (Dirac program)

1. ~~Continuum functional check of the `4·c_kin·c_grad` weight pattern~~ —
   done for the φ-sector (1+1D closed form, above); multi-component
   `(q_ij, A_i)` index structure still open.
2. ~~Cubic Hamiltonian terms~~ — done: charge form persists, weights become
   field-dependent (HSD-with-structure-functions form, above).
3. H3-P2 nonlinear stability: quadratic-order lattice probe done —
   reduced kinetic positive definite (sealed), negative Schur directions
   all D-violating (gauge-removed). Decisive next step: impose `D`
   inside the reduction (gauge-fixed physical Hamiltonian), then add the
   σ-channel, 6-component `q_ij`, and cubic `J_std` terms.
4. Full ADM Dirac algorithm with lapse/shift and the `J_std` cubic terms —
   the last [C] residue of H3-P1.
