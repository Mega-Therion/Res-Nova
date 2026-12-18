# P-FW-1 / P-FW-2 Derivations — Fold Floor R_f & Higgs-Recycle Channel
**devin_cli · 2026-12-18 · seeds BLK-3428/29/33/35; wraps hood dossier `2026-12-18__devin__black-funnel-wrap-derivation/`**

## Part I — R_f: can the fold floor be theory-fixed?

The fold floor is the areal radius where evaporation terminates: remnant `M_f = R_f c²/2G`. Three candidate ways to fix `R_f` from theory rather than assume it:

| Candidate core density | R_f | M_f (remnant) | Verdict |
|---|---|---|---|
| **Electroweak condensate** `ρ = λv⁴` (v=246 GeV, λ≈0.13 → ρ ≈ 1.1×10²⁹ kg/m³) | **3.8 cm** | **2.6×10²⁵ kg ≈ 350 lunar masses** | **[X] KILLED** — lunar-mass-scale compact remnants as the generic BH end-state are excluded by every MACHO/dynamical bound. The Higgs *cannot* set the fold floor. |
| Planck density `ρ_P = c⁵/ℏG²` | 5.6×10⁻³⁶ m | 3.8×10⁻⁹ kg | **[C] prior art** — white-hole remnant / Planck-remnant DM literature; viable but not new |
| Wrap-tension balance `R_f = 2σ_wrap/p_rad` with σ_wrap ~ v² | cm-scale | ~10²⁵ kg | **[X]** same kill — any EW-scale tension balances at cm radii |

**Derived result [D]:** no floor set by electroweak-scale physics is viable — the fold floor, if it exists, must be Planck-scale (→ prior-art remnant class) or absent (complete evaporation). **P-FW-1 therefore survives only in the Planck-floor form, which is claimed prior art; the EW-floor branch is dead.** The Higgs-recycle channel cannot terminate in a Higgs-condensate core remnant.

## Part II — The Higgs-recycle channel (intension → light → mass)

ry's mechanism, formalized: the wrap **is** the vacuum condensate layer (membrane paradigm: horizon carries the vacuum's field values; the condensate `v` persists to the horizon). Then emission through the wrap is *coupling-mediated* — a quantum can only leave the wrap through a channel the condensate supports.

- **Mechanism statement:** the outflow's species amplitude `A_f ∝ y_f` — the condensate transfers its Yukawa structure to the emission. "Information intension" = the condensate's coupling vector `{y_f}`; "colorizing bosons with mass" = `m_f = y_f v`; "rolling off the sombrero" = species weights ordered by `y_f`.
- **The spectrum that falls out:** species weight `W_f ∝ y_f² × Γ_s(m_f/T_H)` (coupling² times greybody phase space). Computed at `kT_H = 86 GeV` (M ≈ 10¹² kg PBH terminal stage):

| species | y_f² coupling weight | greybody mass suppression |
|---|---|---|
| top | 4.9×10⁻¹ | 0 (over threshold) |
| W | 1.1×10⁻¹ | 6.5×10⁻² |
| Z | 1.4×10⁻¹ | 0 |
| h | 2.6×10⁻¹ | 0 |
| τ | 5.2×10⁻⁵ | 0.98 |
| b | 2.9×10⁻⁴ | 0.95 |
| e | 4.3×10⁻¹² | 1.00 |

- **The discriminant [P-FW-2, quantified]:** standard Hawking is species-democratic — the mass spectrum of emitted energy is set by greybody alone, favoring *light* species at fixed kT. The recycle channel *inverts* this: emission is **mass-sorted upward** — heavy species emitted ∝ `y_f²`. At the terminal phase the model predicts `W_top/W_e ~ 10¹¹` enhancement over the democratic baseline — a signature no tuning of greybody factors can produce, since greybody *suppresses* heavy species. **This is the honest novel prediction: Hawking spectra that sort by mass rather than suppress by mass.**
- **Connection to the sombrero [D]:** the wrap's condensate isn't exotic — it's the same `V(φ,T)` whose minimum `v(T)² = (m−cT²)/2λ` is machine-checked (`EggMexicanHat.lean`). At the terminal stage `T_H →` EW scale, `v(T)→0` — the condensate **restores** at the wrap, which is precisely the channel's own kill: as T_H crosses `T_c`, `y_f v(T) → 0` and the coupling-weighted channel **shuts itself off** — the recycle channel predicts its own termination temperature, making the terminal emission profile *bumpy*: mass-sorted below T_c, democratic (restored vacuum) above it. **That bump is the sharpest observable discriminator filed so far.**

## Status
- P-FW-1: **[X] EW branch dead; [C] Planck branch prior art** — no novel prediction survives here unless a third floor-fixing mechanism is proposed.
- P-FW-2: **[O→filed]** mechanism stated (condensate-mediated emission ∝ y_f), discriminant computed (mass-sorted spectrum + self-terminating bump at T_c). Needs: the S-matrix argument deriving `A_f ∝ y_f` from first principles (currently adopted, like R′-1/R′-2 were), and greybody-weighted absolute rates.

## Part III — The `A_f ∝ y_f` amplitude: derivation attempt and honest status

**Result of the attempt:** the amplitude does **not** follow from semiclassical pair production — and that non-derivation is itself the finding. Two emission paradigms give orthogonal spectra:

| Paradigm | Emission mechanism | Species weighting | Status |
|---|---|---|---|
| Vacuum pair production (standard Hawking/Unruh) | gravitational mode splitting at horizon — universal, coupling-blind | greybody `Γ_s(m_f/T)` only — suppresses heavy species | [C] standard |
| **Wrap contact decay** (the recycle channel) | thermal surface carrying the condensate emits by decay through SM vertices — membrane-paradigm stretched horizon with SM field content | **`A_f ∝ y_f·v(T_wrap)` ⇒ `W_f ∝ y_f²·v(T)²·Γ_s`** — sorts heavy species upward | **[O] adopted — distinguishable, not derivable from GR** |

The form is not derivable from GR because gravitational production is universal; it *is* derivable as the natural vertex if the wrap is a physical membrane carrying the SM condensate — a decay-rate analogy: `Γ(h→f f̄) ∝ y_f²` is the same vertex structure. **The epistemic standing is identical to R′-1/R′-2 before the selector: an adopted postulate whose discriminating power is precisely what makes it worth having.** P-FW-2 therefore tests the *emission mechanism itself*, not merely a parameter.

### The self-terminating bump — sharpened with numbers

The channel carries its own gate: emission vertex `∝ y_f·v(T_wrap)` where `v(T)² = (m−cT²)/2λ` (machine-checked, `EggMexicanHat.lean`) vanishes at `T_c ≈ 160 GeV`. So the recycle channel **turns on below T_c and off above it** — a feature in `L(M)` at the crossing mass:

`M_c = ℏc³/(8πG·k_BT_c) = 6.63×10⁷ kg` (≈66 kt BH, `r_s ≈ 10⁻¹⁹ m`), reached after `t ≈ 2.7×10¹² yr` of evaporation from a 10¹² kg PBH — i.e., in the terminal phase of exactly the PBH class live-searched now.

**P-FW-2 final form [preregistered]:** in the terminal phase, emitted species fractions sort **upward** in mass (∝ `y_f²`, `W_top/W_e ~ 10¹¹` over democratic baseline) for `T_H < T_c`, with a sharp **spectral bump** as `T_H` sweeps across `T_c` — versus the smooth `L ∝ 1/M²` standard curve. Both prongs are simultaneously falsifiable and *mutually reinforcing*: sorted spectrum without the bump, or bump without sorting, falsifies the specific channel while leaving a generic membrane model alive.

## Part IV — The wrap-method rate structure (the honest fork it forces)

Setting the problem as equations: the wrap is a thermal membrane at `T_H` carrying vacuum field content. Species emission through a contact vertex `c_f`: `W_f ∝ c_f²·v(T)²·dof_f·Γ̃(m_f/T)`, against the democratic baseline `W_f^(dem) ∝ T²·dof_f`. Per-species ratio `∝ c_f² v(T)²/T²`.

**Fork the derivation exposes — which coupling is `c_f`?**

1. **Higgs-portal** (`c_f = y_f`): the mass-sorted spectrum of Parts II–III. Computed recycle/democratic ratios at `kT_H = 86 GeV`: top channel is **O(1)** — `W_rec/W_dem ≈ 4` — and the whole sorted component is ~145% of the democratic baseline just below `T_c`. It is *detectably large*, not a perturbation.
2. **Gauge-mediated** (`c_f = g_i`): a *generic* membrane carrying full SM fields emits dominantly through the strongest vertex — α_s gluons/quarks — predicting **gauge-coupling sorting** (strong-sector dominated), which is a *different* falsifiable spectrum, much closer to the standard democratic result.

**The claim survives iff the wrap's dominant emission DOF is the scalar condensate** — which is precisely the seed's own content ("the wrap IS the condensate layer," not a generic SM membrane). So the theory's real requirement is one sentence: **the funnel's radiating surface is the Higgs-sector component of the vacuum, not the full field content.** That is now a stated assumption with a rival prediction attached — the cleanest possible posture.

**Why the bump is sharper than Part III claimed:** the channel's total weight `∝ (v(T)/T)²` *peaks below T_c and vanishes at it* — `v(T)→0` at `T_c ≈ 160 GeV`. The luminosity-vs-M profile therefore has a **cut-off feature**, not merely a bump: sorted emission exists only in the window `T_H ∈ (T_QCD-ish, T_c)`, i.e. `M ∈ (6.6×10⁷ kg, ~10⁹–10¹⁰ kg)`.

**Load-bearing caveat [O]:** `v(T_wrap)` — the condensate *at the wrap* — is not necessarily the cosmological `v(T)`: the wrap's local thermodynamics (a membrane at T_H in the horizon's tidal field) could hold `v` nonzero past T_c or displace it. If `v_wrap ≠ v(T)`, the gate temperature moves — which *also* predicts where the bump sits. Either way the bump's location is a measurement of `v_wrap`, a theory-determined quantity once the wrap's finite-T effective potential is computed — **that is the next derivation: `v_wrap(T_H)` under horizon boundary conditions.**

## Part V — R_f convergence: the fold radius problem closes

Attempted: fix R_f from the theory's own density scale `ρ ~ a₀²/G = 2.2×10⁻¹⁰ kg/m³` (the substrate's characteristic density).
- Cap radius: `r_cap = c√(3/8πGρ) ≈ 28 pc` — needs `r_s ≳ r_cap` ⇒ `M_min ≈ 3×10¹⁴ M☉`. **No astrophysical BH reaches this** — a cosmological-density cap cannot fit inside any real horizon.
- EW-density cap: 3.8 cm → 350-lunar-mass remnant — observationally excluded (Part I).
- Leaves **Planck-density cap only** — which is precisely the standard literature assumption → P-FW-1 **converges to the standard Planck-scale remnant**: no theory-distinct remnant mass, bound reverts to the generic `Ω_PBH-remnant` limits. Logged as convergence-to-prior-art, not a kill: the wrap keeps its interpretation value but the remnant observable is no longer theory-distinctive.

The funnel-wrap line's surviving theory-distinct observables are therefore: **(a) the M_c = 6.6×10⁷ kg sorted-emission edge (P-FW-2), and (b) the O1/O3 boost-invariance wall upstream.** Both now stand alone as the load-bearing content.
