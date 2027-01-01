#!/usr/bin/env python3
"""Fail-closed canary for check_hosted_runners.py: the guard MUST fail on
hosted labels and MUST pass on self-hosted ones. If this test ever passes
while the guard is broken, the guard is theater. Exit 0 = all checks correct."""
import subprocess, sys, tempfile
from pathlib import Path

GUARD = Path(__file__).with_name("check_hosted_runners.py")

CASES = [
    # (name, workflow_yaml, expected_exit)
    ("bare ubuntu-latest must FAIL", "jobs:\n  a:\n    runs-on: ubuntu-latest\n", 1),
    ("bare windows-2022 must FAIL", "jobs:\n  a:\n    runs-on: windows-2022\n", 1),
    ("array macos-14 must FAIL", "jobs:\n  a:\n    runs-on: [macos-14, x64]\n", 1),
    ("matrix hosted axis must FAIL",
     "jobs:\n  a:\n    strategy:\n      matrix:\n        os: [ubuntu-latest]\n    runs-on: ${{ matrix.os }}\n", 1),
    ("self-hosted array PASS", "jobs:\n  a:\n    runs-on: [self-hosted, Linux, X64]\n", 0),
    ("custom label chyren-local PASS", "jobs:\n  a:\n    runs-on: chyren-local\n", 0),
    ("self-hosted+macOS arch selector PASS", "jobs:\n  a:\n    runs-on: [self-hosted, macOS]\n", 0),
    ("self-hosted matrix PASS",
     "jobs:\n  a:\n    strategy:\n      matrix:\n        os: [chyren-local]\n    runs-on: ${{ matrix.os }}\n", 0),
]

def run_guard(root):
    return subprocess.run([sys.executable, str(GUARD), str(root)],
                          capture_output=True, text=True).returncode

fails = []
for name, body, want in CASES:
    with tempfile.TemporaryDirectory() as td:
        wf = Path(td) / ".github" / "workflows"
        wf.mkdir(parents=True)
        (wf / "w.yml").write_text("name: t\non: push\n" + body)
        got = run_guard(td)
    ok = got == want
    print(("PASS" if ok else "FAIL"), f"- {name} (exit {got}, want {want})")
    if not ok:
        fails.append(name)
if fails:
    print(f"guard self-test FAILED: {len(fails)} case(s)")
    sys.exit(1)
print(f"guard self-test PASS ({len(CASES)}/{len(CASES)})")
