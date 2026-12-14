# H5 — Effective fluid packet (AeST Q⁴)

**Status:** math closed under quartic tracker · 2026-12-13  
**Lean:** `05_lean_formalization/EffectiveFluidPacket.lean`  
**Witness:** `scripts/verify_h5_effective_fluid_from_aest.py`  
**Grounding audits:** `audits/2026-11-18/theory3_radiation_tracker.py`,  
`audits/2026-11-21/Q4_BOLTZMANN_CMB_PK_FIT.md`

## Method

Constitutive potential → algebraic theorems → physics leftovers as predictions.  
No external-replication stall.

## Constitutive input

Surviving cosmological branch `Q4_PR226_running_lam_with_CDM` uses

\[
F(0,\bar Q) = -c\,\bar Q^4,\qquad c>0.
\]

## Theorems `[D]` · `0 sorry`

| Identity | Result |
|---|---|
| Energy density | \(\rho_\phi = F - \bar Q\,F_Q = 3c\,\bar Q^4\) |
| Pressure | \(P = -F = c\,\bar Q^4\) |
| Equation of state | \(w = P/\rho = 1/3\) |
| Sound speed | \(c_s^2 = F_Q/(\bar Q\,F_{QQ}) = 1/3\) |
| Continuity | \(d\ln\rho/d\ln a = -3(1+w) = -4\) ⇒ \(\rho_\phi\propto a^{-4}\) |
| Tracker scaling | \(\bar Q = C/a\) ⇒ \(\rho_\phi = 3c\,C^4/a^4\) |

Among integer potentials \(F=-c Q^p\), only \(p=4\) tracks radiation (\(w=1/3\)).

## Predictions (leftovers)

- **P1:** Joint Planck `plik_lite` + DESI BAO fits still carry a free cold component \(\omega_{\mathrm{cdm}}\). CDM is not fixed by the Q⁴ algebra; it remains a fit parameter (and a physics prediction that cold matter is still needed).
- **P2:** \(\varepsilon_Q\) / \(\Delta N_{\mathrm{eff}}\) is a free positive **range**, constant in cosmic time under the tracker — not a unique derived number.
- **P3:** The identification with CLASS `idr_nature=fluid` rests on vanishing linear anisotropic stress. Measured transfer mismatch vs that fluid is \(\le\sim 1.28\%\) in \(\Phi\) across CMB/LSS \(k\) — an empirical residual, not a theorem of this packet.

## Non-claims

- Does not re-fit Planck/`CLASS` inside this packet (those are receipts in the 2026-11-21 audit).
- Does not derive galactic MOND / Cassini screening from Q⁴.
- Does not silently promote cosmology fit quality to a Lean theorem.
