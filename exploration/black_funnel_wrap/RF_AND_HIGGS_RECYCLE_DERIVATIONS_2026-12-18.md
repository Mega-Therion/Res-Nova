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
