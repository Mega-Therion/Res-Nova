#!/usr/bin/env python3
"""Verify Vercel deployment configuration, observatory mount, and live routes (Issue #185).

Modes:
    --self-test : Fast, offline check of repository deployment invariants
                  (`research-hub/vercel.json`, `mount-observatory.mjs`, `visualizer/`,
                  `.github/workflows/static.yml`, `.github/workflows/verify.yml`,
                  `.github/workflows/sync-huggingface.yml`, and the Issue #185 alignment doc)
                  plus synthetic sabotage regression tests so CI can run without network.
    --live      : Runs offline checks AND live HTTP 200 / content-type / payload smoke
                  checks against `https://res-nova-atlas.vercel.app/` and
                  `https://res-nova-atlas.vercel.app/observatory/`.
"""
from __future__ import annotations

import argparse
import copy
import json
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
HUB_VERCEL = ROOT / "research-hub" / "vercel.json"
HUB_README = ROOT / "research-hub" / "README.md"
MOUNT_SCRIPT = ROOT / "research-hub" / "scripts" / "mount-observatory.mjs"
VISUALIZER_DIR = ROOT / "visualizer"
STATIC_YML = ROOT / ".github" / "workflows" / "static.yml"
VERIFY_YML = ROOT / ".github" / "workflows" / "verify.yml"
SYNC_HF_YML = ROOT / ".github" / "workflows" / "sync-huggingface.yml"
ALIGNMENT_DOC = ROOT / "docs" / "VERCEL_DEPLOYMENT_ALIGNMENT_185_2026-11-28.md"

OBSERVATORY_FILES = (
    "index.html",
    "claims.json",
    "lean_modules.json",
    "evidence-atlas-lifecycle.svg",
)

LIVE_ENDPOINTS = (
    ("atlas_root", "https://res-nova-atlas.vercel.app/", "text/html", 1024),
    ("observatory_root", "https://res-nova-atlas.vercel.app/observatory/", "text/html", 1024),
    ("observatory_claims", "https://res-nova-atlas.vercel.app/observatory/claims.json", "application/json", 256),
)


def validate_hub_vercel_config(cfg: dict[str, Any]) -> list[str]:
    """Validate `research-hub/vercel.json` single-project + shallow-clone guard invariants."""
    errors: list[str] = []

    if cfg.get("framework") != "vite":
        errors.append(f"research-hub/vercel.json framework={cfg.get('framework')!r} != 'vite'")

    build_cmd = str(cfg.get("buildCommand", ""))
    if "scripts/mount-observatory.mjs" not in build_cmd or "vite build" not in build_cmd:
        errors.append(
            f"research-hub/vercel.json buildCommand={build_cmd!r} must run mount-observatory.mjs before vite build"
        )
    if build_cmd.find("mount-observatory.mjs") > build_cmd.find("vite build"):
        errors.append("research-hub/vercel.json buildCommand runs vite build before mount-observatory.mjs")

    if cfg.get("outputDirectory") != "dist/public":
        errors.append(f"research-hub/vercel.json outputDirectory={cfg.get('outputDirectory')!r} != 'dist/public'")

    redirects = cfg.get("redirects", [])
    has_obs_redirect = any(
        isinstance(r, dict) and r.get("source") == "/observatory" and r.get("destination") == "/observatory/"
        for r in redirects
    )
    if not has_obs_redirect:
        errors.append("research-hub/vercel.json missing /observatory -> /observatory/ redirect")

    rewrites = cfg.get("rewrites", [])
    has_guarded_spa = any(
        isinstance(r, dict)
        and "observatory" in str(r.get("source", ""))
        and "assets/" in str(r.get("source", ""))
        and r.get("destination") == "/index.html"
        for r in rewrites
    )
    if not has_guarded_spa:
        errors.append(
            "research-hub/vercel.json SPA rewrite must exclude both /assets/ and /observatory/ before /index.html"
        )

    ignore_cmd = str(cfg.get("ignoreCommand", ""))
    for token in (
        "git cat-file -e",
        "VERCEL_GIT_PREVIOUS_SHA",
        "git diff --quiet",
        "../visualizer",
        "|| exit 1",
    ):
        if token not in ignore_cmd:
            errors.append(f"research-hub/vercel.json ignoreCommand missing required guard token {token!r}")

    return errors


def validate_observatory_mount(mount_src: str, vis_dir: Path, hub_readme: str) -> list[str]:
    """Validate `mount-observatory.mjs`, `visualizer/` assets, and single-project documentation."""
    errors: list[str] = []

    if "client/public/observatory" not in mount_src:
        errors.append("mount-observatory.mjs does not target client/public/observatory")
    if "../visualizer" not in mount_src:
        errors.append("mount-observatory.mjs does not source from ../visualizer")

    for name in OBSERVATORY_FILES:
        if f'"{name}"' not in mount_src and f"'{name}'" not in mount_src:
            errors.append(f"mount-observatory.mjs does not copy required asset {name!r}")
        asset = vis_dir / name
        if not asset.is_file() or asset.stat().st_size == 0:
            errors.append(f"visualizer/{name} is missing or empty")
        elif name.endswith(".json"):
            try:
                parsed = json.loads(asset.read_text(encoding="utf-8"))
                if not parsed:
                    errors.append(f"visualizer/{name} parsed to empty JSON payload")
            except Exception as exc:
                errors.append(f"visualizer/{name} invalid JSON: {exc}")

    for phrase in ("res-nova-atlas", "/observatory/", "mount-observatory.mjs"):
        if phrase not in hub_readme:
            errors.append(f"research-hub/README.md missing single-project alignment note {phrase!r}")

    return errors


def validate_workflows_and_doc(
    static_yml: str,
    verify_yml: str,
    sync_hf_yml: str,
    alignment_doc: str | None,
) -> list[str]:
    """Validate GitHub Actions workflow invariants and the Issue #185 alignment record."""
    errors: list[str] = []

    # static.yml: two-job build -> deploy split (#274)
    for token in ("actions/upload-pages-artifact", "needs: build", "actions/deploy-pages"):
        if token not in static_yml:
            errors.append(f".github/workflows/static.yml missing {token!r}")

    # verify.yml: full history checkout + local_gate.sh + lean-gate
    for token in ("fetch-depth: 0", "bash scripts/local_gate.sh", "lean-gate:", "verify_all_proofs.sh"):
        if token not in verify_yml:
            errors.append(f".github/workflows/verify.yml missing {token!r}")

    # sync-huggingface.yml: fail-closed dataset card check before sync
    for token in ("python3 scripts/test_hf_card.py", "scripts/sync_huggingface.py"):
        if token not in sync_hf_yml:
            errors.append(f".github/workflows/sync-huggingface.yml missing {token!r}")

    if alignment_doc is None:
        errors.append(f"Missing alignment document: {ALIGNMENT_DOC.relative_to(ROOT)}")
    else:
        required_doc_tokens = (
            "build-rate-limit",
            "093349db",
            "8a11eee3",
            "mount-observatory.mjs",
            "res-nova-atlas",
            "res-nova-observatory",
            "dpl_8kDSwVn9aK9etJVfZNVrzU2Cbe52",
            "https://res-nova-atlas.vercel.app/",
            "https://res-nova-atlas.vercel.app/observatory/",
            "7b65744b",
            "R.W. Yett",
        )
        for tok in required_doc_tokens:
            if tok not in alignment_doc:
                errors.append(f"{ALIGNMENT_DOC.name} missing required operational token {tok!r}")

    return errors


def test_ignore_command_shell_semantics(ignore_cmd: str) -> list[str]:
    """Execute `ignoreCommand` in throwaway temporary git repos to verify exit codes:
    - Exit 0 (skip build) when previous SHA exists and neither research-hub/ nor visualizer/ changed.
    - Exit 1 (run build) when visualizer/ or research-hub/ changed.
    - Exit 1 (run build, fail-open) when VERCEL_GIT_PREVIOUS_SHA is missing (shallow clone).
    """
    errors: list[str] = []
    with tempfile.TemporaryDirectory() as tmp:
        repo = Path(tmp) / "repo"
        (repo / "research-hub").mkdir(parents=True)
        (repo / "visualizer").mkdir(parents=True)
        (repo / "docs").mkdir(parents=True)

        def git(*args: str) -> str:
            res = subprocess.run(
                ["git", "-C", str(repo), *args],
                check=True,
                capture_output=True,
                text=True,
            )
            return res.stdout.strip()

        git("init", "-q")
        git("config", "user.email", "verify@example.com")
        git("config", "user.name", "Verify")

        (repo / "research-hub" / "index.html").write_text("<h1>v1</h1>\n", encoding="utf-8")
        (repo / "visualizer" / "index.html").write_text("<h1>obs v1</h1>\n", encoding="utf-8")
        (repo / "docs" / "note.md").write_text("v1\n", encoding="utf-8")
        git("add", ".")
        git("commit", "-q", "-m", "c1")
        sha1 = git("rev-parse", "HEAD")

        # Commit 2: docs-only edit -> ignoreCommand MUST exit 0 (skip unneeded Vercel build)
        (repo / "docs" / "note.md").write_text("v2\n", encoding="utf-8")
        git("add", ".")
        git("commit", "-q", "-m", "c2 docs only")
        r_skip = subprocess.run(
            ["bash", "-c", ignore_cmd],
            cwd=repo / "research-hub",
            env={"PATH": "/usr/bin:/bin", "VERCEL_GIT_PREVIOUS_SHA": sha1},
            capture_output=True,
        )
        if r_skip.returncode != 0:
            errors.append(
                f"ignoreCommand exited {r_skip.returncode} on docs-only commit (expected 0 to skip build)"
            )

        # Commit 3: visualizer edit -> ignoreCommand MUST exit 1 (trigger Vercel build)
        sha2 = git("rev-parse", "HEAD")
        (repo / "visualizer" / "index.html").write_text("<h1>obs v2</h1>\n", encoding="utf-8")
        git("add", ".")
        git("commit", "-q", "-m", "c3 visualizer update")
        r_build = subprocess.run(
            ["bash", "-c", ignore_cmd],
            cwd=repo / "research-hub",
            env={"PATH": "/usr/bin:/bin", "VERCEL_GIT_PREVIOUS_SHA": sha2},
            capture_output=True,
        )
        if r_build.returncode != 1:
            errors.append(
                f"ignoreCommand exited {r_build.returncode} on visualizer change (expected 1 to trigger build)"
            )

        # Missing VERCEL_GIT_PREVIOUS_SHA (shallow clone) -> MUST exit 1 cleanly (trigger build, not 128 error)
        fake_missing_sha = "deadbeef" * 5
        r_shallow = subprocess.run(
            ["bash", "-c", ignore_cmd],
            cwd=repo / "research-hub",
            env={"PATH": "/usr/bin:/bin", "VERCEL_GIT_PREVIOUS_SHA": fake_missing_sha},
            capture_output=True,
        )
        if r_shallow.returncode != 1:
            errors.append(
                f"ignoreCommand exited {r_shallow.returncode} on missing SHA in shallow clone (expected 1)"
            )

    return errors


def check_offline() -> list[str]:
    errors: list[str] = []
    if not HUB_VERCEL.is_file():
        return [f"Missing {HUB_VERCEL.relative_to(ROOT)}"]

    cfg = json.loads(HUB_VERCEL.read_text(encoding="utf-8"))
    errors.extend(validate_hub_vercel_config(cfg))
    errors.extend(
        validate_observatory_mount(
            MOUNT_SCRIPT.read_text(encoding="utf-8") if MOUNT_SCRIPT.is_file() else "",
            VISUALIZER_DIR,
            HUB_README.read_text(encoding="utf-8") if HUB_README.is_file() else "",
        )
    )
    errors.extend(
        validate_workflows_and_doc(
            STATIC_YML.read_text(encoding="utf-8") if STATIC_YML.is_file() else "",
            VERIFY_YML.read_text(encoding="utf-8") if VERIFY_YML.is_file() else "",
            SYNC_HF_YML.read_text(encoding="utf-8") if SYNC_HF_YML.is_file() else "",
            ALIGNMENT_DOC.read_text(encoding="utf-8") if ALIGNMENT_DOC.is_file() else None,
        )
    )
    if "ignoreCommand" in cfg:
        errors.extend(test_ignore_command_shell_semantics(str(cfg["ignoreCommand"])))
    return errors


def self_test() -> int:
    errors = check_offline()
    if errors:
        print("SELF-TEST FAIL: offline repository invariants failed:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    base_cfg = json.loads(HUB_VERCEL.read_text(encoding="utf-8"))
    sabotages = [
        (
            "drop git cat-file shallow-clone guard from ignoreCommand",
            lambda c: c.__setitem__(
                "ignoreCommand",
                'git diff --quiet "${VERCEL_GIT_PREVIOUS_SHA:-HEAD^}" HEAD -- . ../visualizer',
            ),
        ),
        (
            "drop ../visualizer from ignoreCommand watch paths",
            lambda c: c.__setitem__(
                "ignoreCommand",
                'git cat-file -e "${VERCEL_GIT_PREVIOUS_SHA:-HEAD^}^{commit}" 2>/dev/null && git diff --quiet "${VERCEL_GIT_PREVIOUS_SHA:-HEAD^}" HEAD -- . || exit 1',
            ),
        ),
        (
            "let SPA rewrite swallow /observatory/",
            lambda c: c.__setitem__("rewrites", [{"source": "/(.*)", "destination": "/index.html"}]),
        ),
        (
            "drop mount-observatory.mjs from buildCommand",
            lambda c: c.__setitem__("buildCommand", "pnpm exec vite build"),
        ),
    ]

    fails = 0
    for name, mutate in sabotages:
        bad_cfg = copy.deepcopy(base_cfg)
        mutate(bad_cfg)
        if not validate_hub_vercel_config(bad_cfg):
            print(f"SELF-TEST FAIL: sabotage {name!r} was not caught", file=sys.stderr)
            fails += 1

    if fails:
        return 1

    print(
        f"verify_ops_deployments_185 self-test: PASS "
        f"(offline config + {len(OBSERVATORY_FILES)} observatory assets + 3 git ignoreCommand states + "
        f"{len(sabotages)}/{len(sabotages)} sabotages caught)"
    )
    return 0


def run_live() -> int:
    errors = check_offline()
    results: list[str] = []

    for label, url, expected_ctype, min_bytes in LIVE_ENDPOINTS:
        req = urllib.request.Request(
            url,
            headers={"User-Agent": "Res-Nova-Ops-Verifier/1.0 (Issue-185)"},
            method="GET",
        )
        try:
            with urllib.request.urlopen(req, timeout=15) as resp:
                status = resp.status
                ctype = resp.headers.get("Content-Type", "")
                body = resp.read()
        except urllib.error.HTTPError as exc:
            errors.append(f"{label} ({url}): HTTP {exc.code}")
            continue
        except Exception as exc:
            errors.append(f"{label} ({url}): request failed ({exc})")
            continue

        if status != 200:
            errors.append(f"{label} ({url}): HTTP {status} != 200")
        if expected_ctype not in ctype.lower():
            errors.append(f"{label} ({url}): Content-Type {ctype!r} missing {expected_ctype!r}")
        if len(body) < min_bytes:
            errors.append(f"{label} ({url}): body length {len(body)} < {min_bytes} bytes")

        if expected_ctype == "text/html":
            text_low = body.decode("utf-8", errors="replace").lower()
            if "<html" not in text_low and "<!doctype html" not in text_low:
                errors.append(f"{label} ({url}): response body lacks HTML doctype/root tag")
        elif expected_ctype == "application/json":
            try:
                parsed = json.loads(body.decode("utf-8"))
                if not parsed:
                    errors.append(f"{label} ({url}): JSON payload is empty")
            except Exception as exc:
                errors.append(f"{label} ({url}): invalid JSON payload ({exc})")

        results.append(f"  {label:<22} HTTP {status}  {ctype:<31} {len(body):>7} bytes  ({url})")

    print("VERCEL DEPLOYMENT & OPS ALIGNMENT CHECK (#185)")
    print("-" * 46)
    for line in results:
        print(line)
    if errors:
        print(f"\nFAIL: {len(errors)} check(s) failed:", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1
    print("STATUS: PASS (offline invariants + live HTTP 200 smoke checks green)")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description="Verify Vercel ops deployment alignment for Issue #185")
    ap.add_argument("--self-test", action="store_true", help="Fast offline invariant + sabotage self-test")
    ap.add_argument("--live", action="store_true", help="Run offline checks plus live HTTP 200 smoke checks")
    args = ap.parse_args()

    if args.self_test and not args.live:
        return self_test()
    if args.live:
        if self_test() != 0:
            return 1
        return run_live()

    errs = check_offline()
    if errs:
        for err in errs:
            print(f"FAIL: {err}", file=sys.stderr)
        return 1
    print("verify_ops_deployments_185 offline check: PASS")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
