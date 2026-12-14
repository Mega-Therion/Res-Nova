#!/usr/bin/env python3
"""Reproducible verification harness for the Domino Atlas spine.

This is not a replacement for ``05_lean_formalization/verify_all_proofs.sh``.
It verifies the strongest currently relevant chain end-to-end enough for the
atlas receipt: target inventory, selected Lean proof modules, the live AeST
symbolic endpoint scripts, and the machine-readable empirical records cited by
the graph.  By default Lean modules are verified through `lake build`, which
uses the pinned package/cache and checks integration; `--lean-mode direct`
forces slower per-file re-elaboration with `lake env lean`.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LEAN_DIR = ROOT / "05_lean_formalization"
DEFAULT_OUT = ROOT / "docs" / "domino_atlas" / "domino_chain_receipt.json"


def rel_command_display(cmd, cwd):
    return {"cmd": cmd, "cwd": str(cwd.relative_to(ROOT) if cwd != ROOT else ".")}


def run_command(cmd, cwd, timeout_s):
    started = time.time()
    env = os.environ.copy()
    proc = subprocess.run(
        cmd,
        cwd=str(cwd),
        env=env,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        timeout=timeout_s,
    )
    elapsed = time.time() - started
    return {
        **rel_command_display(cmd, cwd),
        "timeout_s": timeout_s,
        "exit_code": proc.returncode,
        "elapsed_s": round(elapsed, 3),
        "stdout_tail": proc.stdout[-4000:],
        "stderr_tail": proc.stderr[-4000:],
        "stdout_sha256": hashlib.sha256(proc.stdout.encode()).hexdigest(),
        "stderr_sha256": hashlib.sha256(proc.stderr.encode()).hexdigest(),
    }


def run_python_check(name, fn):
    started = time.time()
    try:
        details = fn()
        return {"name": name, "exit_code": 0, "elapsed_s": round(time.time() - started, 3), "details": details}
    except Exception as exc:  # receipt must expose, not hide, failed integrity checks
        return {"name": name, "exit_code": 1, "elapsed_s": round(time.time() - started, 3), "error": repr(exc)}


def approx(x, y, tol=1e-8):
    return abs(float(x) - float(y)) <= tol


def check_a0_json():
    data = json.loads((ROOT / "02_galaxy_dynamics/A0_DISTANCE_CORRECTED_2026-09-16.json").read_text())
    t1 = data["treatments"]["T1_baseline_175"]
    assert t1["n_galaxies"] == 175
    assert t1["n_points"] == 3391
    assert approx(t1["a0_best"], 1.1606685226039266e-10, 1e-16)
    return {"a0_best": t1["a0_best"], "H0_from_a0_best": t1["H0_from_a0_best"]}


def check_parameter_ledger():
    data = json.loads((ROOT / "02_galaxy_dynamics/PARAMETER_LEDGER.json").read_text())
    assert approx(data["tier0_GOD"]["median_reduced_chi2"], 11.077217800789212)
    assert approx(data["tier0_MOND"]["median_reduced_chi2"], 9.934842514972893)
    assert approx(data["tier1_GOD"]["median_reduced_chi2"], 3.360067142081648)
    assert approx(data["tier1_MOND"]["median_reduced_chi2"], 3.4115597992754125)
    assert data["tier1_GOD"]["total_free_params"] == 374
    assert data["tier1_NFW"]["total_free_params"] == 716
    return {
        "tier0_GOD": data["tier0_GOD"]["median_reduced_chi2"],
        "tier0_MOND": data["tier0_MOND"]["median_reduced_chi2"],
        "tier1_GOD": data["tier1_GOD"]["median_reduced_chi2"],
        "tier1_MOND": data["tier1_MOND"]["median_reduced_chi2"],
        "nfw_extra_params_vs_god": data["tier1_NFW"]["total_free_params"] - data["tier1_GOD"]["total_free_params"],
    }


def check_q4_receipt():
    data = json.loads((ROOT / "audits/2026-11-21/Q4_BOLTZMANN_CMB_PK_FIT.json").read_text())
    m2 = data["summary_comparison"]["M2_AeST_Q4_dNeff0p270"]
    m0 = data["summary_comparison"]["M0_LCDM"]
    assert approx(m2["dchi2_vs_LCDM"], 1.818, 1e-3)
    assert approx(m2["chi2_total"], 564.30, 1e-2)
    assert approx(m0["chi2_total"], 562.48, 1e-2)
    return {"M2_dchi2_vs_LCDM": m2["dchi2_vs_LCDM"], "M2_chi2_total": m2["chi2_total"], "M0_chi2_total": m0["chi2_total"]}


def check_ln2_receipt():
    data = json.loads((ROOT / "04_cosmology/O3_LN2_CMB_BAO_SN_2026-11-25.json").read_text())
    a = data["A_cmb_desi_pantheonplus"]
    b = data["B_cmb_desi_desdovekie"]
    assert a["verdict"] == "CONSISTENT"
    assert b["verdict"] == "CONSISTENT"
    assert approx(a["delta_chi2"], 1.7300828013633236)
    assert approx(b["delta_chi2"], 1.43554021495288)
    return {"A_delta_chi2": a["delta_chi2"], "B_delta_chi2": b["delta_chi2"]}


def check_d5_receipt():
    data = json.loads((ROOT / "04_cosmology/D5_RUN/d5_k0_sensitivity_report.json").read_text())
    conclusions = data["conclusions"]
    assert conclusions["tension_verdict"].startswith("ZERO TENSION")
    assert conclusions["nuHDM_catastrophe_ruled_out"] is True
    return {"tension_verdict": conclusions["tension_verdict"], "epistemic_classification": conclusions["epistemic_classification"]}


def check_graph_atlas():
    data = json.loads((ROOT / "docs/domino_atlas/domino_receipt.json").read_text())
    assert data["status"] == "PASS"
    assert data["node_count"] >= 60
    assert data["edge_count"] >= 80
    assert not data["validation_errors"]
    return {"node_count": data["node_count"], "edge_count": data["edge_count"], "completion_scores": data["completion_scores"]}


def lean_modules(profile):
    bridge = ["HeldOddsMuStd.lean"]
    spine = [
        "FirstRungOrder.lean",
        "HeldResolutionOdds.lean",
        "HeldOddsMuStd.lean",
        "PostulateReduction.lean",
        "MuStdUniqueness.lean",
        "SZStdEmbedding.lean",
        "AeSTTotalScalarCorrespondence.lean",
    ]
    if profile == "bridge":
        return bridge
    if profile == "spine":
        return spine
    raise ValueError(profile)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", type=Path, default=DEFAULT_OUT)
    ap.add_argument("--fast", action="store_true", help="run the targeted spine profile (the only supported reproducible mode)")
    ap.add_argument("--skip-lean", action="store_true", help="skip Lean verification; receipt is explicitly partial")
    ap.add_argument("--lean-profile", choices=["bridge", "spine"], default="spine")
    ap.add_argument("--lean-mode", choices=["build", "direct"], default="build", help="build uses lake integration/cache; direct re-elaborates every selected file")
    ap.add_argument("--lean-timeout", type=int, default=720)
    args = ap.parse_args()

    commands = [
        (["python3", "scripts/build_domino_atlas.py", "--check"], ROOT, 60),
        (["python3", "check_target_inventory.py"], LEAN_DIR, 60),
    ]
    if not args.skip_lean:
        for module in lean_modules(args.lean_profile):
            if args.lean_mode == "direct":
                commands.append((["lake", "env", "lean", module], LEAN_DIR, args.lean_timeout))
            else:
                commands.append((["lake", "build", module.removesuffix(".lean")], LEAN_DIR, args.lean_timeout))

    commands += [
        (["python3", "scripts/verify_aest_auxiliary_elimination_endpoint.py"], ROOT, 180),
        (["python3", "scripts/verify_aest_reduced_adm_endpoint.py"], ROOT, 180),
        (["python3", "scripts/verify_aest_live_quadratic_limit.py"], ROOT, 180),
        (["python3", "scripts/verify_aest_live_nonlinear_legendre.py"], ROOT, 180),
        (["python3", "scripts/verify_aest_live_high_gradient_coercivity.py"], ROOT, 180),
    ]

    results = []
    for cmd, cwd, timeout_s in commands:
        print("RUN", " ".join(cmd), f"(cwd={cwd.relative_to(ROOT) if cwd != ROOT else '.'})", flush=True)
        try:
            result = run_command(cmd, cwd, timeout_s)
        except subprocess.TimeoutExpired as exc:
            result = {
                **rel_command_display(cmd, cwd),
                "timeout_s": timeout_s,
                "exit_code": 124,
                "elapsed_s": timeout_s,
                "stdout_tail": (exc.stdout or "")[-4000:] if isinstance(exc.stdout, str) else "",
                "stderr_tail": (exc.stderr or "")[-4000:] if isinstance(exc.stderr, str) else "",
                "stdout_sha256": None,
                "stderr_sha256": None,
                "timeout": True,
            }
        print("  exit", result["exit_code"], "elapsed", result["elapsed_s"], flush=True)
        results.append(result)

    checks = [
        run_python_check("a0_distance_corrected_json", check_a0_json),
        run_python_check("parameter_ledger_json", check_parameter_ledger),
        run_python_check("q4_cmb_bao_pk_receipt", check_q4_receipt),
        run_python_check("omega_ln2_receipt", check_ln2_receipt),
        run_python_check("d5_bounded_receipt", check_d5_receipt),
        run_python_check("domino_atlas_receipt", check_graph_atlas),
    ]

    failed_commands = [r for r in results if r["exit_code"] != 0]
    failed_checks = [c for c in checks if c["exit_code"] != 0]
    receipt = {
        "generated_utc": datetime.now(timezone.utc).isoformat(),
        "repo": "res-nova",
        "base_commit": "1cadf243af423f52e3be9eba65085ebe4ee4e450",
        "branch": "domino/run-2026-12-10",
        "scope": "targeted domino spine; not the full repository proof gate",
        "lean_profile": "skipped" if args.skip_lean else args.lean_profile,
        "lean_mode": None if args.skip_lean else args.lean_mode,
        "commands": results,
        "data_checks": checks,
        "counts": {
            "commands": len(results),
            "commands_failed": len(failed_commands),
            "data_checks": len(checks),
            "data_checks_failed": len(failed_checks),
        },
        "status": "PASS" if not failed_commands and not failed_checks else "FAIL",
        "caveats": [
            "PASS means the listed commands exited zero and the listed JSON assertions held.",
            "This does not prove physical interpretation edges, does not close open hinges, and is not the full proof gate.",
            "Lean build-mode verification certifies integration against the pinned cache and exposes printed axiom footprints; direct mode additionally re-elaborates every selected source file. Assumptions carried as structures or hypotheses still require semantic reading.",
        ],
    }
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(receipt, indent=2, sort_keys=True) + "\n")
    print(json.dumps(receipt["counts"], sort_keys=True))
    print("STATUS", receipt["status"])
    print("WROTE", args.out)
    return 0 if receipt["status"] == "PASS" else 1


if __name__ == "__main__":
    raise SystemExit(main())
