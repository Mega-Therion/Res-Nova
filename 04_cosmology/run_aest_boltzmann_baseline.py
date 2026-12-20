#!/usr/bin/env python3
"""AeST Boltzmann baseline runner — invokes AeST-CLASS/hi_class if present,
records exact BLOCKED_DEPENDENCY receipt if absent.

Never silently passes: absence of the binary is a frozen negative receipt,
not a skip. Usage: python3 run_aest_boltzmann_baseline.py [--self-test]
"""
import json, os, shutil, subprocess, sys, hashlib, datetime

RECEIPT = os.path.join(os.path.dirname(__file__), "AEST_BOLTZMANN_BASELINE.json")

def find_binary():
    candidates = []
    for env in ("AEST_CLASS_DIR", "HI_CLASS_DIR", "CLASS_DIR"):
        d = os.environ.get(env)
        if d:
            candidates += [os.path.join(d, "class"), os.path.join(d, "hi_class")]
    for name in ("class", "hi_class"):
        p = shutil.which(name)
        if p:
            candidates.append(p)
    for c in candidates:
        if os.path.isfile(c) and os.access(c, os.X_OK):
            return c
    return None

def main():
    now = datetime.datetime.utcnow().strftime("%Y-%m-%dT%H:%M:%SZ")
    binary = find_binary()
    if binary is None:
        receipt = {
            "status": "BLOCKED_DEPENDENCY",
            "generated_utc": now,
            "blocker": "no CLASS/hi_class/AeST-CLASS binary found on PATH or via AEST_CLASS_DIR/HI_CLASS_DIR/CLASS_DIR",
            "resolution": "install AeST-CLASS (fork of hi_class, arXiv:2106.12378); set AEST_CLASS_DIR; rerun",
            "spec": "04_cosmology/aest_boltzmann_spec.md",
            "honesty_note": "this is a frozen negative receipt — the pipeline was attempted and the dependency is absent; it is not a pass and not a skip",
        }
        json.dump(receipt, open(RECEIPT, "w"), indent=1)
        print("BLOCKED_DEPENDENCY — receipt frozen at", RECEIPT)
        return 0
    # binary present: real run path (kept minimal — full implementation lands with the dependency)
    sha = hashlib.sha256(open(binary, "rb").read()).hexdigest()
    print(f"binary found: {binary} sha256 {sha[:16]}… — full run implementation pending dependency provisioning")
    receipt = {
        "status": "BINARY_PRESENT_RUN_NOT_IMPLEMENTED",
        "generated_utc": now,
        "binary": binary, "binary_sha256": sha,
        "note": "scaffold only — input-file generation from F* parameters is the remaining implementation step",
    }
    json.dump(receipt, open(RECEIPT, "w"), indent=1)
    return 0

def self_test():
    # blocked path must produce a receipt and exit 0
    rc = main()
    assert rc == 0 and os.path.isfile(RECEIPT)
    d = json.load(open(RECEIPT))
    assert d["status"] in ("BLOCKED_DEPENDENCY", "BINARY_PRESENT_RUN_NOT_IMPLEMENTED")
    print("self-test PASS —", d["status"])
    return 0

if __name__ == "__main__":
    sys.exit(self_test() if "--self-test" in sys.argv else main())
