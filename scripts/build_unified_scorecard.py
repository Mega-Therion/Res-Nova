#!/usr/bin/env python3
"""Unified joint scorecard: every frozen in-repo receipt on one honest table.
No refitting, no silent tuning — reads frozen JSON outputs only. Missing or
blocked external items are emitted explicitly as PENDING_MUSE. 2026-12-19."""
import json, os, sys, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def load(rel):
    p = os.path.join(ROOT, rel)
    if not os.path.exists(p):
        return None
    try:
        return json.load(open(p))
    except Exception:
        return None

rows = []
def row(dataset, metric, resnova, other, mond, status, receipt):
    rows.append({"dataset": dataset, "metric": metric, "res_nova": resnova,
                 "lcdm_or_nfw": other, "mond": mond, "status": status, "receipt": receipt})

# --- SPARC a0 distance-corrected ---
d = load("02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-11-19.json")
if d:
    t1 = d.get("treatments", {}).get("T1_baseline_175", {})
    a0b = t1.get("a0_best")
    b68 = t1.get("bootstrap_68")
    a0s = f"{a0b/1e-10:.4f}e-10" if a0b else "see receipt"
    if b68: a0s += f" [68% {b68[0]/1e-10:.3f}–{b68[1]/1e-10:.3f}]"
    row("SPARC 175 (RAR)", "a0 baseline (T1)",
        a0s, "n/a (RAR is a MOND-family statistic)",
        "same statistic", "FROZEN", "02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-11-19.json")
else:
    row("SPARC 175 (RAR)", "a0 extraction", None, None, None, "MISSING_RECEIPT", "02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-11-19.json")

# --- SPARC mu shape sweep (Phase 2) ---
d = load("02_galaxy_dynamics/SPARC_MU_SHAPE_SWEEP.json")
if d:
    pt = d.get("primary_table", {})
    std = pt.get("mu_std", {})
    ranking = sorted(pt.items(), key=lambda kv: kv[1].get("chi2", 1e30))
    row("SPARC rotation shapes", "chi2 ranking (a0 frozen)",
        f"mu_std chi2={std.get('chi2', '?'):.0f}, rank { [n for n,_ in ranking].index('mu_std')+1 } of {len(ranking)}"
        if std else "see receipt",
        "n/a", "rival interpolation family", "FROZEN", "02_galaxy_dynamics/SPARC_MU_SHAPE_SWEEP.json")
    bg = d.get("ode_grid", {}).get("best", {})
    if bg:
        row("SPARC rotation shapes", "ODE (p,kappa) best grid point",
            f"p={bg.get('p')}, kappa={bg.get('kappa')}, dchi2 vs mu_std point = {bg.get('dchi2_vs_mu_std_point', float('nan')):+.0f}",
            "", "", "FROZEN", "02_galaxy_dynamics/SPARC_MU_SHAPE_SWEEP.json")
else:
    row("SPARC rotation shapes", "mu-shape sweep", None, None, None, "PENDING — Phase 2", "02_galaxy_dynamics/SPARC_MU_SHAPE_SWEEP.json")

# --- O3 cosmology ---
d = load("04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.json")
if d:
    row("CMB+BAO+SN (compressed)", "chi2 ln2-background vs profiled LCDM",
        "see receipt detail", "validation chi2_cmb=1.16 (Planck LCDM ref)", "n/a",
        "FROZEN", "04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.json")
else:
    row("CMB+BAO+SN", "ln2 background fit", None, None, None, "MISSING_RECEIPT", "04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.json")

# --- O4 high-z ---
d = load("04_cosmology/O4_HIGHZ_RESULT.json")
if d:
    row("RC100 high-z", "a0(z) verdict",
        f"{d.get('verdict')} (chi2_const={d.get('chi2_const', 0):.1f}, chi2_horizon={d.get('chi2_horizon', 0):.1f}, shape test rejects mechanical reading)",
        "n/a", "n/a", "FROZEN", "04_cosmology/O4_HIGHZ_RESULT.json")
d = load("04_cosmology/O4_JWST_A0Z_RESULT.json")
if d:
    row("JWST/NIRSpec high-z", "a0(z) verdict", d.get("verdict", f"run completed — see receipt ({d.get('protocol','')})"),
        "n/a", "n/a", "FROZEN", "04_cosmology/O4_JWST_A0Z_RESULT.json")

# --- Euclid / magnification bias ---
d = load("predictions/O13_MAGNIFICATION_BIAS_RECEIPT.json")
row("Euclid DR1 dipole", "magnification-bias protocol",
    "receipt present" if d else "protocol unfiled — P1 has no live test", "n/a", "n/a",
    "FROZEN" if d else "PENDING_MUSE", "predictions/O13_MAGNIFICATION_BIAS_RECEIPT.json")

# --- #214 BVP diagnostic ---
d = load("02_galaxy_dynamics/AEST_BVP_214_CONVERGENCE_GATE.json")
row("#214 BVP diagnostic", "convergence gate",
    "receipt present" if d else "not frozen", "", "",
    "FROZEN" if d else "PENDING_MUSE", "02_galaxy_dynamics/AEST_BVP_214_CONVERGENCE_GATE.json")

# --- explicitly external/blocked items ---
for item, what in (("#184", "external data arm"), ("#186", "external data arm"), ("#187", "external data arm")):
    row(item, what, None, None, None, "PENDING_MUSE", "")

out = {
    "generated_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
    "rule": "frozen in-repo receipts only; no refitting; external/blocked items explicit as PENDING_MUSE",
    "rows": rows,
}
json.dump(out, open(os.path.join(ROOT, "UNIFIED_SCORECARD.json"), "w"), indent=1)

lines = ["# Unified Scorecard — Res Nova vs ΛCDM vs MOND",
         f"generated {out['generated_utc']} · frozen receipts only · rule: {out['rule']}", "",
         "| Dataset | Metric | Res Nova | ΛCDM/NFW | MOND | Status | Receipt |",
         "|---|---|---|---|---|---|---|"]
for r in rows:
    lines.append("| " + " | ".join(str(r[k] if r[k] is not None else "—") for k in
                 ("dataset", "metric", "res_nova", "lcdm_or_nfw", "mond", "status", "receipt")) + " |")
open(os.path.join(ROOT, "UNIFIED_SCORECARD.md"), "w").write("\n".join(lines) + "\n")
print(f"rows: {len(rows)}; written UNIFIED_SCORECARD.json/.md")
n_frozen = sum(1 for r in rows if r["status"] == "FROZEN")
n_pend = sum(1 for r in rows if "PENDING" in str(r["status"]))
print(f"frozen: {n_frozen}, pending: {n_pend}, other: {len(rows)-n_frozen-n_pend}")
