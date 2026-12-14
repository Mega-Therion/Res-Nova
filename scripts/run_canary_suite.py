#!/usr/bin/env python3
"""BLK-3036 canary suite.

Builds `resnova-audit` and `ResNovaCanary`, then checks the walker against the
three Lean fixtures and the unmapped JSON fixture.

Exit 0 means each fixture failed or passed the way the production spec requires.
"""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path

FORMAL = Path(__file__).resolve().parents[1] / "05_lean_formalization"
UNMAPPED = FORMAL / "ResNova" / "Canary" / "PlantedUnmapped.json"
BUILD = FORMAL / "build" / "canary"


def run(cmd: list[str]) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        cmd,
        cwd=FORMAL,
        text=True,
        capture_output=True,
    )


def audit(module: str, stem: str) -> subprocess.CompletedProcess[str]:
    out = BUILD / f"{stem}.json"
    return run(
        [
            "lake",
            "exe",
            "resnova-audit",
            module,
            "--out-census",
            str(out),
        ]
    )


def status_of(proc: subprocess.CompletedProcess[str]) -> str:
    line = proc.stdout.strip().splitlines()
    return line[-1].strip() if line else ""


def check_unmapped(path: Path) -> int:
    payload = json.loads(path.read_text())
    if payload.get("status") == "UNMAPPED":
        print("RELEASE_BLOCKED")
        return 1
    print("UNMAPPED_FIXTURE_NOT_BLOCKING")
    return 0


def expect(name: str, ok: bool, detail: str) -> bool:
    mark = "PASS" if ok else "FAIL"
    print(f"{mark} {name}: {detail}")
    return ok


def main() -> int:
    BUILD.mkdir(parents=True, exist_ok=True)
    build = run(["lake", "build", "resnova-audit", "ResNovaCanary"])
    if build.returncode != 0:
        sys.stderr.write(build.stdout)
        sys.stderr.write(build.stderr)
        print("FAIL lake build resnova-audit ResNovaCanary")
        return 1

    checks: list[bool] = []

    sorry = audit("ResNova.Canary.PlantedSorry", "sorry")
    checks.append(
        expect(
            "PlantedSorry",
            sorry.returncode == 1 and status_of(sorry) == "SORRY_DETECTED",
            f"exit={sorry.returncode} status={status_of(sorry)!r}",
        )
    )

    axiom = audit("ResNova.Canary.PlantedAxiom", "axiom")
    checks.append(
        expect(
            "PlantedAxiom",
            axiom.returncode == 1 and status_of(axiom) == "FORBIDDEN_AXIOM",
            f"exit={axiom.returncode} status={status_of(axiom)!r}",
        )
    )

    vacuous = audit("ResNova.Canary.PlantedVacuous", "vacuous")
    census_path = BUILD / "vacuous.json"
    census = json.loads(census_path.read_text()) if census_path.exists() else {}
    checks.append(
        expect(
            "PlantedVacuous",
            vacuous.returncode == 0
            and status_of(vacuous) == "OK"
            and census.get("vacuousCount", 0) >= 1
            and census.get("trivialCount", 0) >= 1
            and census.get("sorryCount") == 0,
            f"exit={vacuous.returncode} status={status_of(vacuous)!r} "
            f"vacuous={census.get('vacuousCount')} trivial={census.get('trivialCount')}",
        )
    )

    blocked = check_unmapped(UNMAPPED)
    checks.append(
        expect(
            "PlantedUnmapped",
            blocked == 1,
            "fixture status UNMAPPED must block release",
        )
    )

    if all(checks):
        print("canary suite: 4/4")
        return 0
    print(f"canary suite: {sum(checks)}/4")
    if sorry.returncode not in (0, 1):
        sys.stderr.write(sorry.stderr)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
