#!/usr/bin/env python3
"""Regression test for the two-tier rule in check_proof_gate.py.

RY, 2026-11-27: definitions count as support, but a [P] resting ONLY on a
definition is flagged for human review, never passed silently as proved.

This test exists so that behaviour cannot regress quietly. It builds a throwaway
git repo with fixtures whose correct bucket is known by construction, runs the
real gate against it, and asserts the buckets.

Run: python3 scripts/test_two_tier_gate.py
"""
import json, os, pathlib, subprocess, sys, tempfile

GATE = pathlib.Path(__file__).with_name("check_proof_gate.py")

LEAN = {
    # a real proof: theorem
    "Alpha.lean": "def alpha_def : Nat := 1\ntheorem alpha_thm : 1 = 1 := rfl\n",
    # definition only: no theorem, no lemma
    "Beta.lean": "def beta_only : Nat := 2\nabbrev beta_alias : Nat := beta_only\n",
    # a module carrying sorry must be an ERROR when cited
    "Gamma.lean": "theorem gamma_thm : 1 = 2 := by sorry\n",
}
DOCS = {
    "ok.md": "[P] Supported claim — see Alpha.alpha_thm.\n",
    "defonly.md": "[P] Definition-only claim — see Beta.beta_only.\n",
    "unresolvable.md": "[P] Unresolvable claim — see Beta.no_such_decl.\n",
    "sorry.md": "[P] Sorry-backed claim — see Gamma.gamma_thm.\n",
}


def build(tmp):
    (pathlib.Path(tmp) / "05_lean_formalization").mkdir(parents=True)
    for name, body in LEAN.items():
        (pathlib.Path(tmp) / "05_lean_formalization" / name).write_text(body)
    for name, body in DOCS.items():
        (pathlib.Path(tmp) / name).write_text(body)
    for cmd in (["git", "init", "-q"],
                ["git", "config", "user.email", "gate@test.local"],
                ["git", "config", "user.name", "gate-test"],
                ["git", "add", "-A"],
                ["git", "commit", "-q", "-m", "fixtures"]):
        subprocess.run(cmd, cwd=tmp, check=True, capture_output=True)


def run(tmp, *args):
    env = dict(os.environ, RES_NOVA=tmp, PROOF_GATE_REF="HEAD")
    r = subprocess.run([sys.executable, str(GATE), *args], cwd=tmp, env=env,
                       capture_output=True, text=True)
    try:
        out = json.loads(r.stdout)
    except json.JSONDecodeError:
        out = None
    return r.returncode, out, r.stdout, r.stderr


def main():
    fails = []
    with tempfile.TemporaryDirectory() as tmp:
        build(tmp)
        code, out, raw, err = run(tmp)
        if out is None:
            print("FAIL: gate did not emit JSON\n" + raw + err)
            return 1

        def check(label, got, want):
            ok = got == want
            print(("PASS  " if ok else "FAIL  ") + f"{label}: got {got!r}, want {want!r}")
            if not ok:
                fails.append(label)

        detail = " | ".join(out.get("definition_only_detail", []))
        errors = " | ".join(out.get("detail", []))

        check("theorem-backed [P] counted as supported", out.get("supported_P_lines"), 1)
        check("definition-only [P] flagged", out.get("definition_only"), 1)
        check("definition-only names the claim", "defonly.md" in detail and "Beta.beta_only" in detail, True)
        check("unresolvable + sorry citations are errors", out.get("errors"), 2)
        check("unresolvable citation named", "no_such_decl" in errors, True)
        check("sorry-backed citation named", "Gamma" in errors, True)
        # errors present, so exit 1 is the pre-existing behaviour, unchanged by the tier
        check("hard errors still exit 1", code, 1)

        scode, sout, _, _ = run(tmp, "--strict")
        check("--strict fails on definition-only", scode, 1)
        check("--strict still reports both buckets", (sout.get("definition_only"), sout.get("errors")), (1, 2))

    # CI-neutrality: a tree whose only finding is definition-only must still exit 0,
    # because the tier flags for human review and does not break the green build.
    with tempfile.TemporaryDirectory() as tmp2:
        build(tmp2)
        for name in ("unresolvable.md", "sorry.md", "ok.md"):
            (pathlib.Path(tmp2) / name).unlink()
        for cmd in (["git", "add", "-A"], ["git", "commit", "-q", "-m", "clean"]):
            subprocess.run(cmd, cwd=tmp2, check=True, capture_output=True)
        ccode, cout, raw2, err2 = run(tmp2)
        if cout is None:
            print("FAIL: gate did not emit JSON on clean tree\n" + raw2 + err2)
            return 1
        check("definition-only alone leaves exit 0 (CI-neutral)", ccode, 0)
        check("definition-only still flagged on a green tree", cout.get("definition_only"), 1)
        check("green tree has zero hard errors", cout.get("errors"), 0)

    print()
    if fails:
        print(f"{len(fails)} assertion(s) FAILED: {', '.join(fails)}")
        return 1
    print("REGRESSION TEST PASS — 11/11 assertions")
    return 0


if __name__ == "__main__":
    sys.exit(main())
