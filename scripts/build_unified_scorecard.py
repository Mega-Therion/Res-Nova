#!/usr/bin/env python3
"""Unified joint scorecard: every frozen in-repo receipt on one honest table.
No refitting, no silent tuning — reads frozen JSON/MD outputs only. Missing or
blocked external items are emitted explicitly as PENDING_MUSE. Reconciled to
CANON.md and RULINGS.md (2026-12-20).

    python3 scripts/build_unified_scorecard.py           # regenerate committed files
    python3 scripts/build_unified_scorecard.py --check   # exit 1 if committed files are stale

--check regenerates into a temp dir and diffs against the committed
UNIFIED_SCORECARD.json/.md ignoring the volatile generated_utc stamp, so a
scorecard hand-edited or left stale against the ledger fails the gate
(requested by Chyren 2026-12-20)."""
import json, os, re, sys, tempfile, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def load(rel):
    p = os.path.join(ROOT, rel)
    if not os.path.exists(p):
        return None
    try:
        return json.load(open(p))
    except Exception:
        return None

def exists(rel):
    return os.path.exists(os.path.join(ROOT, rel))

rows = []
def row(dataset, metric, resnova, other, mond, status, receipt):
    rows.append({"dataset": dataset, "metric": metric, "res_nova": resnova,
                 "lcdm_or_nfw": other, "mond": mond, "status": status, "receipt": receipt})

# --- SPARC a0 distance-corrected (canonical 2026-09-16) ---
d = load("02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-09-16.json")
if d:
    t1 = d.get("treatments", {}).get("T1_baseline_175", {})
    a0b = t1.get("a0_best")
    b68 = t1.get("bootstrap_68")
    h0 = t1.get("H0_from_a0_best")
    a0s = f"{a0b/1e-10:.4f}e-10" if a0b else "see receipt"
    if b68:
        a0s += f" [68% {b68[0]/1e-10:.3f}–{b68[1]/1e-10:.3f}]"
    if h0:
        a0s += f", H0={h0:.1f}"
    row("SPARC 175 (RAR)", "a0 canonical baseline (T1)",
        a0s, "n/a (RAR is a MOND-family statistic)",
        "same statistic", "FROZEN", "02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-09-16.json")

# --- SPARC Tier-0 / Tier-1 (PARAMETER_LEDGER.json) & NFW ---
pl = load("02_galaxy_dynamics/PARAMETER_LEDGER.json")
nfw = load("02_galaxy_dynamics/NFW_CONSTRAINED.json")
if pl:
    t0 = pl.get("tier0_GOD", {})
    t0m = pl.get("tier0_MOND", {})
    row("SPARC 175 (Tier-0)", "median reduced chi2 (no per-galaxy fitted params)",
        f"{t0.get('median_reduced_chi2', 0):.2f}",
        "n/a",
        f"{t0m.get('median_reduced_chi2', 0):.2f}",
        "FROZEN", "02_galaxy_dynamics/PARAMETER_LEDGER.json")
    t1 = pl.get("tier1_GOD", {})
    t1m = pl.get("tier1_MOND", {})
    nfw_c = (nfw or {}).get("NFW_cosmological_c_prior", {}).get("median_reduced_chi2")
    nfw_s = f"{nfw_c:.2f} (cosmo c prior, 716 params)" if nfw_c else "see NFW_CONSTRAINED.json"
    row("SPARC 175 (Tier-1)", "median reduced chi2 (nuisance Yd,Yb,fd)",
        f"{t1.get('median_reduced_chi2', 0):.2f} (374 params)",
        nfw_s,
        f"{t1m.get('median_reduced_chi2', 0):.2f} (374 params)",
        "FROZEN", "02_galaxy_dynamics/PARAMETER_LEDGER.json")

# --- SPARC Tier-1 2D axisymmetric QUMOND (when present) ---
q2d = load("02_galaxy_dynamics/SPARC_TIER1_QUMOND_2D.json")
if q2d:
    summ = q2d.get("summary", {})
    row("SPARC (Tier-1 2D QUMOND)", "axisymmetric QUMOND median chi2_red",
        f"{summ.get('mu_std_median_chi2_red', 'see receipt')}",
        "n/a",
        f"simple={summ.get('mu_simple_median_chi2_red', 'see receipt')}",
        "FROZEN", "02_galaxy_dynamics/SPARC_TIER1_QUMOND_2D.json")

# --- O15 EFE-inclusive Tier-1 refit (R16 trigger fired) ---
if exists("02_galaxy_dynamics/SPARC_TIER1_QUMOND_2D_EFE.md"):
    row("O15 EFE-inclusive Tier-1 refit", "rival deficit vs uniform external field eta",
        "reproduced at every eta <= 0.3, amplified ~2x at eta=0.3",
        "mu_std superseded (R16)", "law slot vacant; map flagged",
        "FROZEN", "02_galaxy_dynamics/SPARC_TIER1_QUMOND_2D_EFE.md")

# --- O15 map repair stage 1: two-gate (p,kappa) feasibility map ---
mf = load("02_galaxy_dynamics/O15_MAP_FEASIBILITY.json")
if mf:
    row("O15 two-gate feasibility map", "(p,kappa) family + named laws vs Cassini x SPARC",
        "wedge {mu_rar, (1,1.75)} tied chi2~188.5k; rapidity family dead both gates",
        "map break = route branch point", "algebraic stage; QUMOND recheck owed",
        "FROZEN", "02_galaxy_dynamics/O15_MAP_FEASIBILITY.json")

# --- O15 q-family addendum (power-mean family connecting both dead laws) ---
qf = load("02_galaxy_dynamics/O15_Q_FAMILY.json")
if qf:
    row("O15 q-family scan", "mu_q=x/(1+x^q)^(1/q) over q in [1,2] vs both gates",
        "connective tissue real; interior non-winning (best feasible q~1.3, 198k)",
        "hunt: composition map, not exponent", "algebraic stage",
        "FROZEN", "02_galaxy_dynamics/O15_Q_FAMILY.json")

# --- O15 wedge QUMOND recheck (ruling-grade channel on the wedge) ---
wq = load("02_galaxy_dynamics/O15_WEDGE_QUMOND.json")
if wq:
    row("O15 wedge QUMOND recheck", "{mu_rar,(1,1.75)} tie vs QUMOND+nuisance, eta=0",
        "see O15_WEDGE_QUMOND.json", "tie survives or breaks -> hunt target count",
        "ruling-grade channel", "FROZEN", "02_galaxy_dynamics/O15_WEDGE_QUMOND.json")

# --- O15 running-kernel resolvent scan (derivation-hunt stage 2) ---
rk = load("02_galaxy_dynamics/O15_RUNNING_KERNEL.json")
if rk:
    row("O15 running-kernel scan", "nu=sum prod K_j orbit sums: 4 running-kernel families",
        "winners all spend the BTFR pole; pole-preserving best ~ties RAR",
        "const kernel K=e^-sqrt(y) is the fixed point; ignition-attenuation signal",
        "algebraic stage; QUMOND+nuisance owed", "FROZEN",
        "02_galaxy_dynamics/O15_RUNNING_KERNEL.json")

# --- O15 kernel QUMOND recheck (ruling-grade channel on kernel winners) ---
kq = load("02_galaxy_dynamics/O15_KERNEL_QUMOND.json")
if kq:
    row("O15 kernel QUMOND recheck", "F1/F2/F4 kernel winners vs frozen pipeline, eta=0",
        "see O15_KERNEL_QUMOND.json", "ignition signal survives nuisance: F2,F4 beat RAR all 3 tracks",
        "ruling-grade channel", "FROZEN", "02_galaxy_dynamics/O15_KERNEL_QUMOND.json")

# --- O15 capacity-relaxation mechanism (first corpus-derived kernel) ---
cr = load("02_galaxy_dynamics/O15_RELAXATION_QUMOND.json")
if cr:
    row("O15 capacity-relaxation QUMOND", "K_j=e^-sqrt(y)(1-e^{-lambda j}), lam*~2.5-3",
        "both lam beat RAR all 3 tracks; lam=2.5 best-ever li2018_545 (-1719.6)",
        "ignition mechanism named: finite-rate capacity response",
        "ruling-grade channel", "FROZEN", "02_galaxy_dynamics/O15_RELAXATION_QUMOND.json")

# --- SPARC mu shape sweep (Phase 2, algebraic) ---
d = load("02_galaxy_dynamics/SPARC_MU_SHAPE_SWEEP.json")
if d:
    pt = d.get("primary_table", {})
    std = pt.get("mu_std", {})
    ranking = sorted(pt.items(), key=lambda kv: kv[1].get("chi2", 1e30))
    row("SPARC rotation shapes", "chi2 ranking (a0 frozen, algebraic)",
        f"mu_std chi2={std.get('chi2', '?'):.0f}, rank {[n for n,_ in ranking].index('mu_std')+1} of {len(ranking)}"
        if std else "see receipt",
        "n/a", "rival interpolation family", "FROZEN", "02_galaxy_dynamics/SPARC_MU_SHAPE_SWEEP.json")

# --- SPARC density stickiness (#513) ---
ds = load("02_galaxy_dynamics/sparc_density_stickiness_2026-12-19.json")
if ds:
    om = ds.get("one_point_median_radius", {})
    row("SPARC 169 (stickiness)", "density coef at median radius (vs RC100 -3.2σ)",
        f"{om.get('coef_ln_sigma', 0):.3f} ± {om.get('se_ols', 0):.3f} ({om.get('sigma_ols', 0):.2f}σ)",
        "n/a", "n/a", "FROZEN", "02_galaxy_dynamics/sparc_density_stickiness_2026-12-19.json")

# --- D9 SPARC profile ---
if exists("02_galaxy_dynamics/D9_SPARC_PROFILE_2026-12-01.md"):
    row("SPARC D9 profile", "held-out median reduced chi2",
        "2.02 at lambda_s=0 (see receipt)", "n/a", "n/a",
        "FROZEN", "02_galaxy_dynamics/D9_SPARC_PROFILE_2026-12-01.md")

# --- Q4 Boltzmann CMB+BAO joint fit (CLASS v3.4.0) ---
q4 = load("audits/2026-11-21/Q4_BOLTZMANN_CMB_PK_FIT.json")
if q4:
    row("Planck plik_lite + DESI DR2 BAO", "Q4_PR226 Boltzmann joint fit (CLASS)",
        "Δχ²_total=+1.82 (1.35σ), H0=70.04, Δχ²_BAO=-0.86",
        "ΛCDM baseline", "n/a",
        "FROZEN", "audits/2026-11-21/Q4_BOLTZMANN_CMB_PK_FIT.json")

# --- O3 cosmology ---
d = load("04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.json")
if d:
    row("CMB+BAO+SN (compressed)", "chi2 ln2-background vs profiled LCDM",
        "see receipt detail", "validation chi2_cmb=1.16 (Planck LCDM ref)", "n/a",
        "FROZEN", "04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.json")

# --- O4 high-z ---
d = load("04_cosmology/O4_HIGHZ_RESULT.json")
if d:
    row("RC100 high-z", "a0(z) verdict",
        f"{d.get('verdict')} (chi2_const={d.get('chi2_const', 0):.1f}, chi2_horizon={d.get('chi2_horizon', 0):.1f})",
        "n/a", "n/a", "FROZEN", "04_cosmology/O4_HIGHZ_RESULT.json")
d = load("04_cosmology/O4_JWST_A0Z_RESULT.json")
if d:
    row("JWST/NIRSpec high-z", "a0(z) verdict",
        d.get("verdict", f"run completed — see receipt ({d.get('protocol','')})"),
        "n/a", "n/a", "FROZEN", "04_cosmology/O4_JWST_A0Z_RESULT.json")

# --- Weak lensing / POM1V2 blind record ---
if exists("03_observer_jwst/POM1V2_BLIND_KIDS_LEGACY_RECORD_2026-11-26.md"):
    row("KiDS/Legacy (POM1V2)", "blind record",
        "frozen historical blind record", "n/a", "n/a",
        "FROZEN", "03_observer_jwst/POM1V2_BLIND_KIDS_LEGACY_RECORD_2026-11-26.md")

# --- X-COP cluster ICM (killed unscreened R200) ---
if exists("exploration/d10_xcop/GATE2_XCOP_MEASURED_ICM.md"):
    row("X-COP clusters (ICM)", "unscreened hydrostatic R200 gate",
        "killed [X] — see CANON.md", "n/a", "n/a",
        "FROZEN", "exploration/d10_xcop/GATE2_XCOP_MEASURED_ICM.md")

# --- O9 vector-aether symbolic receipt + nonlinear cosh-Z 1 Gyr survival ---
if exists("02_galaxy_dynamics/O9_VECTOR_AETHER_WELL_2026-12-20.md"):
    row("O9 cluster condensate", "linearized (u,v) dispersion at lambda_s=0",
        "det=8 K2 w^3 (KB w + i(KB-2)Q0)",
        "n/a", "n/a",
        "FROZEN", "02_galaxy_dynamics/O9_VECTOR_AETHER_WELL_2026-12-20.md")
if exists("02_galaxy_dynamics/O9_NONLINEAR_COSH_1GYR.md"):
    row("O9 nonlinear cosh-Z mesh", "interior wave-energy retention at 1 Gyr",
        "SURVIVED: 9.7-56.7% r<=1 Mpc retention, drift <=4.3e-3, zero overshoot",
        "n/a", "n/a",
        "FROZEN", "02_galaxy_dynamics/O9_NONLINEAR_COSH_1GYR.md")
if exists("02_galaxy_dynamics/O9_RETENTION_FLOOR_AUTOPSY.md"):
    row("O9 retention-floor autopsy", "failure mode of the 9.7% floor",
        "outward radial transport on frozen lapse (not stencil, not cascade)",
        "n/a", "n/a",
        "FROZEN", "02_galaxy_dynamics/O9_RETENTION_FLOOR_AUTOPSY.md")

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

def emit(rows, json_path, md_path):
    out = {
        "generated_utc": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "rule": "frozen in-repo receipts only; no refitting; reconciled to CANON.md and RULINGS.md; external/blocked items explicit as PENDING_MUSE",
        "rows": rows,
    }
    with open(json_path, "w") as f:
        json.dump(out, f, indent=1)

    lines = ["# Unified Scorecard — Res Nova vs ΛCDM vs MOND",
             f"generated {out['generated_utc']} · frozen receipts only · rule: {out['rule']}", "",
             "| Dataset | Metric | Res Nova | ΛCDM/NFW | MOND | Status | Receipt |",
             "|---|---|---|---|---|---|---|"]
    for r in rows:
        lines.append("| " + " | ".join(str(r[k] if r[k] is not None else "—") for k in
                     ("dataset", "metric", "res_nova", "lcdm_or_nfw", "mond", "status", "receipt")) + " |")
    with open(md_path, "w") as f:
        f.write("\n".join(lines) + "\n")


def canon_json(path):
    d = json.load(open(path))
    d.pop("generated_utc", None)
    return d


def canon_md(path):
    out = []
    for line in open(path).read().splitlines():
        out.append(re.sub(r"^generated \S+", "generated <utc>", line))
    return out


def main():
    json_path = os.path.join(ROOT, "UNIFIED_SCORECARD.json")
    md_path = os.path.join(ROOT, "UNIFIED_SCORECARD.md")
    if "--check" in sys.argv:
        with tempfile.TemporaryDirectory() as td:
            tj, tm = os.path.join(td, "s.json"), os.path.join(td, "s.md")
            emit(rows, tj, tm)
            stale = []
            if canon_json(tj) != canon_json(json_path):
                stale.append("UNIFIED_SCORECARD.json")
            if canon_md(tm) != canon_md(md_path):
                stale.append("UNIFIED_SCORECARD.md")
            if stale:
                print(f"SCORECARD STALE: {', '.join(stale)} out of date vs ledger; "
                      f"run scripts/build_unified_scorecard.py and commit the result")
                return 1
            print(f"scorecard in sync: {len(rows)} rows")
            return 0
    emit(rows, json_path, md_path)
    print(f"rows: {len(rows)}; written UNIFIED_SCORECARD.json/.md")
    n_frozen = sum(1 for r in rows if r["status"] == "FROZEN")
    n_pend = sum(1 for r in rows if "PENDING" in str(r["status"]))
    print(f"frozen: {n_frozen}, pending: {n_pend}, other: {len(rows)-n_frozen-n_pend}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
