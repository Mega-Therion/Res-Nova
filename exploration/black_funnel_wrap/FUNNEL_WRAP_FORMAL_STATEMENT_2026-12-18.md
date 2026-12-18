# The Black-Funnel / Hawking-Wrap Construction — Formal Statement
**R.W. Yett seeds (BLK-3428/29/30/33/35) · formalization Devin · 2026-12-18**
Status labels: **[P]** proved algebra · **[C]** imported classical fact · **[O]** open · **[I]** interpretive

## 1. Definitions
- **Wrap** `𝒲`: a codimension-1 surface just outside `r_s` carrying the vacuum's field content, at local temperature `T_H = ħc³/(8πGk_B M)` [C].
- **Fold**: the would-be singular core replaced by a thin-shell junction to a regular interior of constant density `ρ_cap` (Israel junction; gravastar/Dymnikova class [C]).
- **Condensate wrap (adopted)**: 𝒲's dominant emission DOF is the scalar condensate sector, not generic SM gauge content — this is the seed's content and is *required* for P-FW-2 [O].

## 2. Proved ledger [P] (Lean: `BlackFunnelWrap.lean`, 7 theorems, 0 sorry)
- `T(M)=C/M` strictly antitone; flux `∝1/M²` antitone; Page time `∝M³` monotone — the runaway is strict, not schematic.
- Sorted emission: `W_f = κ·y_f²·s` ⇒ ordering by `|y_f|` — mass-sorting is a theorem of the channel's form, conditional on the channel.
- Edge: `T(M)<T_c ⟺ M>C/T_c` — unique, sharp, upward-closed ⇒ the sorted window is a **hard edge at `M_c`**, not a fade.

## 3. Derived results
- `v_wrap(T_H) = v(T_H)` [P-modulo-C]: Schwarzschild is Ricci-flat (`R≡0`); `ξRφ²` vanishes; Weyl invariants don't enter the scalar effective potential → the condensate on the wrap sees only thermal restoration at `T_c`. Naive "tidal curvature restores early" intuition is dead.
- **`M_c = 6.6×10⁷ kg`** at `T_c=160 GeV` [P given C].
- `A_f ∝ y_f` is **not derivable** from semiclassical pair production (coupling-blind); it follows iff 𝒲 emits by condensate contact decay (`Γ ∝ y_f²v²` vertex structure) — adopted postulate, tested by its own prediction [O→R'].
- `R_f` convergence: `ρ_cap` at theory scale `a₀²/G` ⇒ `r_cap≈28 pc` ⇒ `M_min≈3×10¹⁴ M☉` (impossible); EW density ⇒ excluded; only Planck cap survives ⇒ remnant = standard [convergence-to-prior-art].

## 4. Observable content
| Claim | Status | Discriminant |
|---|---|---|
| P-FW-2 sorted emission | **LIVE** | `W_top/W_e ~ 10¹¹` vs democratic; hard edge at `M_c` |
| P-FW-1 remnant mass | converged to standard | Planck floor, generic bounds |
| Wrap-z on LRDs | **bound toward kill** | phot-only arm shifts UP in z (KS D=0.31, p=3e-10) + clusters like distant population |

## 5. Kills & caveats ledger
- Atomic-scale remnant branch: killed (`1Å floor → 6.7×10¹⁶ kg`).
- Gauge-mediated rival: if 𝒲's DOF were generic SM fields, sorting is by `g_i` not `y_f` — a different falsifiable spectrum; the y-sorting claim is exactly as strong as the condensate-wrap assumption.
- Membrane-local `v_wrap ≠ v(T)` remains a model-dependence [O] — if a membrane field theory shifts restoration, the edge moves predictably.

## 6. Verification receipts
Lean `BlackFunnelWrap`: `lake env lean` exit 0, 7 theorems; gate registration in `lakefile.lean` + `verify_all_proofs.sh`; inventory check PASS (366 modules). Prior-art anchors: Dymnikova 1992, Mazur–Mottola, Barceló–Carballo-Rubio–Garay, Rovelli–Vidotto, Page 1976.
