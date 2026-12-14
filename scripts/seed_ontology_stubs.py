#!/usr/bin/env python3
"""Classify census declarations that no hand-written claim already links.

Compiler-generated names are skipped. A trivial rfl theorem becomes
PURE-MATH. A user definition becomes DEFINITION-ONLY. Any other user
theorem becomes UNMAPPED. Existing claims/ files are not rewritten.
"""

from __future__ import annotations

import json
import re
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "05_lean_formalization" / "build"
STUBS = ROOT / "claims" / "stubs"
SOURCES = (
    "EffectiveFluidPacket.decls.json",
    "Bridge001DDiracSlice.decls.json",
)
GENERATED = re.compile(
    r"(_proof_|_simp_|noConfusion|casesOn|recOn|ctor|sizeOf|brecOn|\.elim|"
    r"ofNat|repr|instRepr|instDecidable|below|match_|toCtorIdx)"
)


def linked_names() -> set[str]:
    names: set[str] = set()
    for path in (ROOT / "claims").rglob("*.yaml"):
        if "stubs" in path.parts:
            continue
        data = yaml.safe_load(path.read_text())
        for item in data.get("linked_declarations") or []:
            names.add(item["lean_name"])
    return names


def claim_id(index: int) -> str:
    return f"RN-SEED-{index:03d}"


def main() -> int:
    taken = linked_names()
    rows: list[dict] = []
    for source in SOURCES:
        path = BUILD / source
        if not path.exists():
            raise SystemExit(f"missing census decls: {path}")
        for row in json.loads(path.read_text()):
            name = row["name"]
            if GENERATED.search(name) or name in taken:
                continue
            if row["kind"] not in ("theorem", "definition"):
                continue
            rows.append(row)
    rows.sort(key=lambda row: row["name"])
    STUBS.mkdir(parents=True, exist_ok=True)
    for old in STUBS.glob("RN-SEED-*.yaml"):
        old.unlink()
    written = []
    for index, row in enumerate(rows, start=1):
        if row["trivial"]:
            ontology, tier = "PURE-MATH", "P"
            condition = "rfl-headed proof from the census. Not a physical mapping."
        elif row["kind"] == "definition":
            ontology, tier = "DEFINITION-ONLY", "O"
            condition = "Definition anchor only. No physical referent is assigned."
        else:
            ontology, tier = "UNMAPPED", "O"
            condition = "Census theorem with no physical mapping yet. Blocked from a Zenodo deposit."
        payload = {
            "claim_id": claim_id(index),
            "title": row["name"].split(".")[-1].replace("_", " ")[:200],
            "domain": "Cosmology" if "EffectiveFluid" in row["name"] else "GR_Recovery",
            "epistemic_tier_declared": tier,
            "ontology_status": ontology,
            "disputed": False,
            "linked_declarations": [
                {
                    "lean_name": row["name"],
                    "role": (
                        "primary_theorem"
                        if row["kind"] == "theorem"
                        else "definition_anchor"
                    ),
                }
            ],
            "kill_criterion": {"condition": condition, "locked_prediction_id": None},
        }
        if len(payload["title"]) < 8:
            payload["title"] = f"Declaration {payload['title']}"
        path = STUBS / f"{payload['claim_id']}.yaml"
        path.write_text(yaml.safe_dump(payload, sort_keys=False))
        written.append(
            {
                "claim_id": payload["claim_id"],
                "ontology_status": ontology,
                "lean_name": row["name"],
            }
        )
    manifest = STUBS / "seed_manifest.json"
    manifest.write_text(
        json.dumps({"count": len(written), "rows": written}, indent=2) + "\n"
    )
    print(f"seeded {len(written)} stubs")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
