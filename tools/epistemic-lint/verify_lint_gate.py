#!/usr/bin/env python3
"""verify_lint_gate.py — proof-test range for the epistemic lint gate.
Fires every attack class at the gate and checks the armor holds; also verifies the
clean fixture passes untouched and real canon artifacts smoke-test without crashes.
stdlib only. exit 0 = armor holds."""
import subprocess
import sys

PASS, FAIL = [], []
def check(name, ok, detail=""):
    (PASS if ok else FAIL).append(name)
    print(f"[{'PASS' if ok else 'FAIL'}] {name}" + (f" -- {detail}" if detail else ""))

def run_lint(path):
    p = subprocess.run([sys.executable, "lint_epistemic.py", path], capture_output=True, text=True)
    return p.returncode, p.stdout

# --- clean fixture passes ---
rc, out = run_lint("fixtures/clean_canon_example.md")
check("clean canon fixture passes with 0 ERROR 0 WARN and exit 0", rc == 0 and "0 ERROR, 0 WARN" in out, f"rc={rc}")

# --- violation fixtures fail with correct rule ---
expectations = {
    "fixtures/viol_r1_banned.md": ("R1", True),
    "fixtures/viol_r2_label.md": ("R2", True),
    "fixtures/viol_r3_noreceipt.md": ("R3", True),
    "fixtures/viol_r4_fs.md": ("R4", True),
    "fixtures/viol_r5_chitheta.md": ("R5", True),
    "fixtures/viol_r6_axiom.md": ("R6", False),   # WARN-level: gate stays green but warning must fire
    "fixtures/viol_r8_epsilon.md": ("R8", False),
}
for path, (rule, is_error) in expectations.items():
    rc, out = run_lint(path)
    rule_fired = rule in out
    if is_error:
        ok = rc == 1 and rule_fired and "[ERROR]" in out
        check(f"{path}: exit 1 with [ERROR] {rule}", ok, f"rc={rc}, rule_fired={rule_fired}")
    else:
        ok = rule_fired and "[WARN]" in out
        check(f"{path}: [WARN] {rule} fires", ok, f"rc={rc}, rule_fired={rule_fired}")

# --- epsilon* full precision must NOT trip R4 (the 0.137/137 collision trap) ---
rc, out = run_lint("fixtures/clean_canon_example.md")
check("epsilon* = 0.1374409666 in clean fixture does not trip R4 (negative lookbehind works)",
      "R4" not in out, "clean fixture R4-free")

# --- smoke test: real campaign artifacts lint without crashing ---
import glob
canon = sorted(glob.glob("../2026-12-26__devin__gate1-laneA-u1-unique-point/*.md"))
if canon:
    rc, out = run_lint(canon[0])
    check("smoke: gate1-laneA memo lints without crash (exit 0 or findings, no exception)",
          "LINT GATE" in out, f"file {canon[0].split('/')[-1]}")
    # that memo discusses fine-structure as killed — should not R4-error
    check("smoke: gate1-laneA memo produces no R4 false positive (honest-negative context present)",
          "R4" not in out or "[WARN]" in out, "R4 clean")

# --- live-fire lessons: honest-negative phrasing and suppression fixtures pass ---
for f, desc in [
    ("fixtures/clean_honest_negative_phrasing.md", "honest-negative phrasing ('nothing derives', 'deliberately omitted') does not trip R4"),
    ("fixtures/clean_suppression_meta.md", "suppression comment correctly silences documented meta-mention"),
]:
    rc, out = run_lint(f)
    check(f"{f}: {desc}", rc == 0 and "0 ERROR" in out, f"rc={rc}")

# --- negative control: suppression must NOT silence a bare usage on a different line ---
import tempfile, os
with tempfile.NamedTemporaryFile("w", suffix=".md", delete=False) as tf:
    tf.write("# doc\n- token chi_s banned; <!-- lintgate:allow=R1 -- meta -->\nWe use χ_s = 0.91 in the model.\n")
    tmpname = tf.name
rc, out = run_lint(tmpname)
os.unlink(tmpname)
check("suppression is line-scoped: bare chi_s usage on a DIFFERENT line still errors",
      rc == 1 and "R1" in out and ":3" in out, f"rc={rc}")

print(f"\n{len(PASS)} PASS / {len(FAIL)} FAIL")
sys.exit(0 if not FAIL else 1)
