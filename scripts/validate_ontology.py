#!/usr/bin/env python3
"""Validate claim YAML against the schema and the mu_dual kill registry.

Wave 1: a killed claim and every id in its quarantine list must be
epistemic tier X and ontology QUARANTINED.
Wave 2: claims for the gated packets may be PARTIAL. This script does not
treat UNMAPPED stubs as a release failure. That bar is M5.
"""

from __future__ import annotations

import json
import sys
from collections import Counter
from pathlib import Path

import yaml
from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = json.loads((ROOT / "claims" / "schema" / "claim.schema.json").read_text())
REGISTRY = json.loads((ROOT / "KILL_REGISTRY.json").read_text())
VALIDATOR = Draft202012Validator(SCHEMA)


def load_claims() -> dict[str, dict]:
    claims: dict[str, dict] = {}
    for path in sorted((ROOT / "claims").rglob("*.yaml")):
        data = yaml.safe_load(path.read_text())
        if not isinstance(data, dict):
            raise SystemExit(f"{path}: claim file is not a mapping")
        cid = data.get("claim_id")
        if cid in claims:
            raise SystemExit(f"duplicate claim_id {cid}")
        claims[cid] = data
        errors = sorted(VALIDATOR.iter_errors(data), key=lambda e: list(e.path))
        if errors:
            rendered = "; ".join(
                f"{'/'.join(map(str, e.path))}: {e.message}" for e in errors
            )
            raise SystemExit(f"{path}: {rendered}")
    return claims


def main() -> int:
    claims = load_claims()
    if "RN-MUDUAL-001" not in claims:
        raise SystemExit("missing killed claim RN-MUDUAL-001")
    for kill in REGISTRY["kills"]:
        cid = kill["claim_id"]
        row = claims.get(cid)
        if row is None:
            raise SystemExit(f"{kill['kill_id']}: claim {cid} is not in claims/")
        if (
            row["epistemic_tier_declared"] != "X"
            or row["ontology_status"] != "QUARANTINED"
        ):
            raise SystemExit(f"{cid}: a killed claim must be tier X and QUARANTINED")
        for dep in kill["quarantine"]:
            child = claims.get(dep)
            if child is None:
                raise SystemExit(
                    f"{kill['kill_id']}: quarantine target {dep} is missing"
                )
            if (
                child["epistemic_tier_declared"] != "X"
                or child["ontology_status"] != "QUARANTINED"
            ):
                raise SystemExit(f"{dep}: dependent of {cid} is not quarantined")
        for kept in kill.get("not_inherited", []):
            kept_row = claims.get(kept)
            if kept_row is None:
                raise SystemExit(f"{kept}: listed as not_inherited but missing")
            if (
                kept_row["ontology_status"] == "QUARANTINED"
                or kept_row["epistemic_tier_declared"] == "X"
            ):
                raise SystemExit(
                    f"{kept}: algebra that is not inherited must not be marked killed"
                )
    allowed_mu = {kill["claim_id"] for kill in REGISTRY["kills"]}
    allowed_mu.update(dep for kill in REGISTRY["kills"] for dep in kill["quarantine"])
    for cid, row in claims.items():
        mapping = row.get("physical_mapping") or {}
        blob = f"{mapping.get('formal_symbol', '')} {mapping.get('referent_name', '')}"
        if "mu_dual" in blob and cid not in allowed_mu:
            raise SystemExit(f"{cid}: mu_dual used as a live physical symbol")
    anchors_on_proved = {
        item["lean_name"]
        for row in claims.values()
        if row["epistemic_tier_declared"] == "P"
        for item in row["linked_declarations"]
        if item["role"] == "definition_anchor"
    }
    for cid, row in claims.items():
        if row["ontology_status"] != "DEFINITION-ONLY":
            continue
        for item in row["linked_declarations"]:
            if item["lean_name"] not in anchors_on_proved:
                raise SystemExit(
                    f"{cid}: standalone DEFINITION-ONLY {item['lean_name']}"
                )
    quarantined = sorted(
        cid for cid, row in claims.items() if row["ontology_status"] == "QUARANTINED"
    )
    if quarantined != ["RN-MUDUAL-001", "RN-MUDUAL-003"]:
        raise SystemExit(f"quarantine set changed: {quarantined}")
    unmapped = sorted(
        item["lean_name"]
        for row in claims.values()
        if row["ontology_status"] == "UNMAPPED"
        for item in row["linked_declarations"]
    )
    expected_open = sorted(
        [
            "ResNova.Bridge001DDiracSlice.prediction_dirac_closes",
            "ResNova.Bridge001DDiracSlice.prediction_stability_or_nogo",
        ]
    )
    # RN-H5-003 is an open prediction with no Lean declaration.
    open_ids = sorted(
        cid for cid, row in claims.items() if row["ontology_status"] == "UNMAPPED"
    )
    if open_ids != ["RN-H3-007", "RN-H3-008", "RN-H5-003"]:
        raise SystemExit(f"UNMAPPED set changed: {open_ids}")
    if unmapped != expected_open:
        raise SystemExit(f"UNMAPPED declarations changed: {unmapped}")
    counts = Counter(row["ontology_status"] for row in claims.values())
    tiers = Counter(row["epistemic_tier_declared"] for row in claims.values())
    print(f"claims: {len(claims)}")
    print("ontology: " + ", ".join(f"{k}={counts[k]}" for k in sorted(counts)))
    print("tiers: " + ", ".join(f"{k}={tiers[k]}" for k in sorted(tiers)))
    print("validate_ontology: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
