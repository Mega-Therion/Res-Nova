# Pre-Registered Protocol: O5 — Harmonic Egg Distinguishing Predictions (EP-1 & EP-2)

**ID:** `RN-EGG-O5-2026-12-19`
**Date:** 2026-12-19
**Status:** `PROTOCOL_FILED` (awaiting external SGWB / DESI-Euclid likelihood execution)
**Tier:** `[O]` conditional template / `[D]` numeric benchmark receipt (`O5_EGG_EP1_EP2_RECEIPT.json`)

---

## 1. Context (Why Plain SM Mexican Hat Is Not Enough)

Per `HARMONIC_EGG_REVIEW_AND_LAGRANGIAN_2026-12-17.md` §4, for the physical SM Higgs mass (`m_h ≈ 125 GeV`), the electroweak transition is a **smooth crossover** — it has no sharp pinch. For the Egg's upper pinch to be a physical phase transition rather than a schematic template, it must differ from the SM crossover in an observable way.

## 2. EP-1 — First-Order Transition SGWB Peak Frequency

If the Egg's pinch corresponds to a **first-order** transition at nucleation temperature `T_*` with inverse duration `β/H_*` and effective relativistic degrees of freedom `g_*`, the redshifted peak frequency of the stochastic gravitational-wave background is
$$f_* \simeq 2.6 \times 10^{-5}\,\mathrm{Hz} \left(\frac{T_*}{100\,\mathrm{GeV}}\right) \left(\frac{g_*}{106.75}\right)^{1/6} \left(\frac{\beta}{H_*}\right).$$

- **Electroweak branch (`T_* ≈ 100–500 GeV`, `β/H_* = 10–100`):** `f_* ≈ 2.6×10⁻⁴ – 1.7×10⁻² Hz` (LISA mHz sensitivity band).
- **QCD-scale branch (`T_* ≈ 0.1–1 GeV`, `β/H_* = 10–100`):** `f_* ≈ 2.6×10⁻⁷ – 1.3×10⁻⁵ Hz` (PTA / nanohertz-to-microhertz transition).
- **Kill criterion (`FAIL`):** A confirmed pure smooth crossover at `T_*` (no latent heat / no barrier) kills the sharp pinch for that `T_*`. A LISA null excluding the predicted peak amplitude once a specific `α, β/H_*` model is fixed kills that parameter point.

## 3. EP-2 — Late-Pinch `w(z)` Feature (`T_* ≲ eV`)

For a late-time pinch branch at redshift `z_* ∈ [0.3, 3.0]`, a smooth step template for the effective dark-energy equation of state is
$$w(z) = -1 + \frac{\Delta w}{2}\left[1 + \tanh\!\left(\frac{z - z_*}{\sigma_z}\right)\right].$$

- **Null baseline:** `Δw = 0` (`w(z) = -1`, flat ΛCDM).
- **Kill criterion (`FAIL`):** Joint Euclid/DESI constraints excluding `|Δw| > 0.05` across `z ∈ [0.3, 3.0]` for transition width `σ_z ∈ [0.05, 0.3]` eliminate the observable late-pinch branch.

## 4. Fail-Closed Rule

No parameter retuning after comparing against LISA, PTA, DESI, or Euclid data. If no amplitude is derived from a specified matter-sector action, EP-1 and EP-2 remain falsification boundaries rather than confirmed predictions.
