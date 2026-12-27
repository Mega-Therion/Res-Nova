#!/usr/bin/env python3
"""lint_epistemic.py — the epistemic lint gate for the monograph canon.

Armor against the attack classes that kill credentialless theories:
  R1 BANNED-TOKEN      — banned notation (chi_s and variants) -> ERROR
  R2 LABEL-VALID       — bracket tokens that look epistemic but are not in the approved set -> ERROR
  R3 D-RECEIPT         — [D] claims in a document with no verifier receipt reference anywhere -> ERROR
  R4 FS-GUARD          — fine-structure 137 mentions without kill/honest-negative context -> ERROR
  R5 CHI-THETA-GUARD   — chi/theta collision patterns (the |chi - 0.70| = 0.0071 trap) -> ERROR
  R6 AXIOM-LETTER      — 'axiom'/'postulate' language with no lettered A-reference in document -> WARN
  R8 EPSILON-PRECISION — truncated epsilon* constants (0.137 not carried to full precision) -> WARN

Usage: lint_epistemic.py FILE [FILE ...]
Exit 0 = no ERRORs (WARNs allowed). Exit 1 = at least one ERROR.
stdlib only."""
import re
import sys

APPROVED_LABELS = {"P", "D", "E", "C", "O", "X", "A"}

BANNED_TOKENS = [
    (re.compile(r"χ_s|\\chi_s|chi_s\b", re.IGNORECASE), "χ_s is banned (R3 ruling)"),
]

LABEL_RE = re.compile(r"\[([A-Z]{1,2})\]")
RECEIPT_RE = re.compile(r"verify_|\.out\b|hood/artifacts|artifacts/2026|exit 0|[0-9a-f]{10}\b|sha256", re.IGNORECASE)
FS_RE = re.compile(r"(?<![\d.])137\.0|(?<![\d.])137\b|alpha_fs|α_fs|fine.structure", re.IGNORECASE)  # decimal-context negative lookbehind: epsilon* must never trip the guard
FS_KILL_RE = re.compile(r"\[X[^\]]*\]|kill|excluded|honest negative|not derived|no.{0,20}class|does not predict|cannot predict|fails to predict|nothing in this round derives|deliberately omitted|does not derive|no derivation of|we do not derive|cannot derive|not an identification|deliberate non-promotion|not.{0,25}allowed|no.{0,20}contact|proved.{0,15}not|not.{0,25}in that set|distance.{0,30}from the nearest|not.{0,30}prediction|no.{0,20}match|not a consequence", re.IGNORECASE)
CHI_THETA_PATTERNS = [
    (re.compile(r"χ\s*=\s*0\.70|chi\s*=\s*0\.70\b|χ\s*≈\s*0\.70"), "χ equated to 0.70 — the collision trap (χ = 1/√2, θ = chiral band; they are NOT the same)"),
    (re.compile(r"θ\s*=\s*1/√2|theta\s*=\s*1/sqrt\(2\)", re.IGNORECASE), "θ equated to 1/√2 — θ is the chiral band, χ is the symmetric-point invariant"),
]
AXIOM_WORD_RE = re.compile(r"\b(axiom|postulate)\b", re.IGNORECASE)
AXIOM_LETTER_RE = re.compile(r"\bA[1-9]\b")
EPSILON_TRUNC_RE = re.compile(r"(?<![\d.])0\.137(?![\d])")  # 0.137 NOT followed by more digits, not part of longer decimal
EPSILON_FULL_RE = re.compile(r"0\.1374409666")


SUPPRESS_RE = re.compile(r"lintgate:allow=(R\d+)", re.IGNORECASE)

def suppressed_lines(lines):
    out = {}
    for i, line in enumerate(lines, 1):
        for m in SUPPRESS_RE.finditer(line):
            out.setdefault(m.group(1).upper(), set()).add(i)
    return out

def doc_suppressed(text):
    return {m.group(1).upper() for m in SUPPRESS_RE.finditer(text)}

def lint_text(text, path):
    findings = []
    lines = text.splitlines()
    line_supp = suppressed_lines(lines)
    doc_supp = doc_suppressed(text)

    def is_suppressed(rule, lineno):
        # line-scoped for line-based rules; doc-wide only for doc-level rules (lineno 0)
        if lineno in line_supp.get(rule, set()):
            return True
        return lineno == 0 and rule in doc_supp

    # R1 banned tokens
    for rx, msg in BANNED_TOKENS:
        for i, line in enumerate(lines, 1):
            if rx.search(line) and not is_suppressed("R1", i):
                findings.append(("ERROR", "R1", i, f"{msg}"))

    # R2 invalid epistemic-looking labels
    for i, line in enumerate(lines, 1):
        for m in LABEL_RE.finditer(line):
            tok = m.group(1)
            if tok not in APPROVED_LABELS and len(tok) == 1 and not is_suppressed("R2", i):
                findings.append(("ERROR", "R2", i, f"[{tok}] looks epistemic but is not in the approved set {{P,D,E,C,O,X,A}}"))
            elif tok not in APPROVED_LABELS and len(tok) == 2 and tok[0] in APPROVED_LABELS:
                findings.append(("WARN", "R2", i, f"[{tok}] — two-letter epistemic-looking token; confirm intent"))

    # R3 [D] claims require receipt reference somewhere in the document
    has_d = re.search(r"\[D[\]\-]", text) or re.search(r"\[D\]", text)
    if has_d and not RECEIPT_RE.search(text) and not is_suppressed("R3", 0):
        findings.append(("ERROR", "R3", 0, "document carries [D] claims but no verifier receipt (verify_/.out/artifact/commit/exit 0) anywhere"))

    # R4 fine-structure guard — windowed context
    LATEX_STRIP_RE = re.compile(r"\\[a-zA-Z]+|[{}$]|~")
    for m in FS_RE.finditer(text):
        window = text[max(0, m.start() - 400): m.end() + 400]
        window_norm = LATEX_STRIP_RE.sub(" ", window)  # markup must not inflate honest-negative distance
        if not FS_KILL_RE.search(window_norm):
            lineno = text[: m.start()].count("\n") + 1
            if not is_suppressed("R4", lineno):
                findings.append(("ERROR", "R4", lineno, "fine-structure mention without kill/honest-negative context within ±400 chars — see Gate 2 machine exclusion"))

    # R5 chi/theta collision
    for rx, msg in CHI_THETA_PATTERNS:
        for i, line in enumerate(lines, 1):
            if rx.search(line) and not is_suppressed("R5", i):
                findings.append(("ERROR", "R5", i, msg))

    # R6 axiom language without lettered reference
    if AXIOM_WORD_RE.search(text) and not AXIOM_LETTER_RE.search(text) and not is_suppressed("R6", 0):
        findings.append(("WARN", "R6", 0, "axiom/postulate language with no lettered A1–A9 reference — ledger rule: every postulate gets a letter"))

    # R8 truncated epsilon precision
    for m in EPSILON_TRUNC_RE.finditer(text):
        lineno = text[: m.start()].count("\n") + 1
        if not EPSILON_FULL_RE.search(text):
            findings.append(("WARN", "R8", lineno, "epsilon* truncated to 0.137 — canon precision is 0.1374409666"))

    return findings


def main(paths):
    total_err = 0
    total_warn = 0
    for path in paths:
        try:
            text = open(path, encoding="utf-8", errors="replace").read()
        except OSError as e:
            print(f"[ERROR] R0:0 {path}: cannot read: {e}")
            total_err += 1
            continue
        findings = lint_text(text, path)
        for level, rule, lineno, msg in findings:
            loc = f"{path}:{lineno}" if lineno else path
            print(f"[{level}] {rule} {loc}: {msg}")
        ne = sum(1 for f in findings if f[0] == "ERROR")
        nw = sum(1 for f in findings if f[0] == "WARN")
        total_err += ne
        total_warn += nw
        print(f"  -> {path}: {ne} ERROR, {nw} WARN")
    print(f"\nLINT GATE: {total_err} ERROR, {total_warn} WARN across {len(paths)} file(s)")
    return 1 if total_err else 0


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("usage: lint_epistemic.py FILE [FILE ...]")
        sys.exit(2)
    sys.exit(main(sys.argv[1:]))
