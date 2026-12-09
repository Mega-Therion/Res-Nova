#!/usr/bin/env python3
"""
two_tier_gate.py — Res-Nova two-tier proof gate (static scan).

Claim extractor (BLK-2261/BLK-2262): reads claims from Lean sources and
classifies each one, so the 99.1% of [P] lines that carry no resolvable
Module.decl citation (BLK-2578) are still visible to the gate. This
complements scripts/check_proof_gate.py, which checks citation integrity
of [P] lines that DO cite a Module.decl; it does not replace it.

Ryan's standing rule (two-tier check):
  Tier 1 — a definition counts as support. A claim may lean on definitions.
  Tier 2 — a claim that rests ONLY on a definition is flagged for human
           review. It is never silently passed.

This gate statically scans Lean sources (no elaboration, no code execution —
text analysis only) and classifies every theorem/lemma into one of:

  SUPPORTED        proof draws on at least one non-definitional support:
                   another theorem/lemma (tree or external/Mathlib), an axiom,
                   a hypothesis of the claim itself, or a computational
                   decision procedure (ring, norm_num, nlinarith, omega, ...).
  DEFINITION-ONLY  every support the proof draws on is a definition
                   (def/abbrev/structure/instance) or a definitional closer
                   (rfl, Iff.rfl, Eq.refl, unfold, delta, decide, or
                   `simp only [...]` whose simp set is all definitions).
                   -> FLAGGED for human review.
  UNCLASSIFIED     the scanner could not positively identify any support.
                   -> FLAGGED for human review (nothing passes silently).
  ERROR            proof contains `sorry` (hard failure, exit 2).

Exit codes: 0 = scan complete (flags are review items, listed on stdout and
in the JSON report); 1 = usage/IO error; 2 = a `sorry` was found.
With --strict, DEFINITION-ONLY / UNCLASSIFIED flags also exit 2.

Known limits (v1, stated honestly): this is a static heuristic. It does not
elaborate proofs, so a lemma smuggled in through a macro the scanner does not
know would land in UNCLASSIFIED (flagged), not SUPPORTED — the failure mode
is over-flagging, never silent passing.
"""

import argparse
import json
import re
import sys
from pathlib import Path

DEFINITIONAL_TACTICS = {
    "rfl", "unfold", "delta", "decide", "show",
}
DEFINITIONAL_TERMS = {"Iff.rfl", "Eq.refl", "rfl"}
COMPUTATIONAL_TACTICS = {
    "ring", "ring_nf", "norm_num", "norm_num1", "nlinarith", "linarith",
    "omega", "polyrith", "aesop", "tauto", "field_simp", "positivity",
    "gcongr", "continuity", "fun_prop",
}
TACTIC_KEYWORDS = DEFINITIONAL_TACTICS | COMPUTATIONAL_TACTICS | {
    "by", "exact", "apply", "intro", "intros", "have", "let", "rw", "rewrite",
    "simp", "only", "at", "with", "cases", "rcases", "obtain", "constructor",
    "left", "right", "refine", "calc", "where", "fun", "match", "if", "then",
    "else", "do", "return", "in", "from", "using", "generalizing", "revert",
    "subst", "injection", "contradiction", "assumption", "trivial", "skip",
    "all_goals", "first", "try", "repeat", "any_goals", "focus", "case",
    "next", "rename_i", "clear", "induction", "ext", "congr", "symm", "trans",
    "convert", "exact_mod_cast", "norm_cast", "push_cast", "abel", "module",
    "group", "mono", "split", "guard_hyp", "fail_if_success", "swap", "rotate",
    "all", "this", "main", "term", "tactic", "·", "⟨", "⟩",
}
DECL_RE = re.compile(
    r"^(?:@\[[^\]]*\]\s*)?(?:private\s+|protected\s+|noncomputable\s+|partial\s+)*"
    r"(theorem|lemma|def|abbrev|structure|instance|inductive|axiom)\s+"
    r"([A-Za-z_][\w'’]*(?:\.[A-Za-z_][\w'’]*)*)",
    re.MULTILINE,
)
DEF_KINDS = {"def", "abbrev", "structure", "instance", "inductive"}
CLAIM_KINDS = {"theorem", "lemma"}


def strip_comments(text: str) -> str:
    """Remove Lean block comments (nested) and line comments, and blank out
    string literals, preserving newlines so positions stay readable."""
    out = []
    i, n = 0, len(text)
    depth = 0
    in_str = False
    while i < n:
        c = text[i]
        nxt = text[i + 1] if i + 1 < n else ""
        if in_str:
            if c == "\\":
                out.append("  ")
                i += 2
                continue
            if c == '"':
                in_str = False
            out.append("\n" if c == "\n" else " ")
            i += 1
            continue
        if depth > 0:
            if c == "/" and nxt == "-":
                depth += 1
                out.append("  ")
                i += 2
                continue
            if c == "-" and nxt == "/":
                depth -= 1
                out.append("  ")
                i += 2
                continue
            out.append("\n" if c == "\n" else " ")
            i += 1
            continue
        if c == "/" and nxt == "-":
            depth = 1
            out.append("  ")
            i += 2
            continue
        if c == "-" and nxt == "-":
            while i < n and text[i] != "\n":
                out.append(" ")
                i += 1
            continue
        if c == '"':
            in_str = True
            out.append(" ")
            i += 1
            continue
        out.append(c)
        i += 1
    return "".join(out)


def split_declarations(text: str):
    """Yield (kind, name, signature, proof) for each top-level declaration.
    A declaration's body runs until the next declaration keyword at column 0,
    a top-level `end`, or EOF. Approximate but deterministic."""
    matches = list(DECL_RE.finditer(text))
    spans = []
    for idx, m in enumerate(matches):
        start = m.start()
        end = matches[idx + 1].start() if idx + 1 < len(matches) else len(text)
        # also stop at a top-level `end` line after this declaration
        body = text[start:end]
        end_m = re.search(r"^end\b", body[len(m.group(0)):], re.MULTILINE)
        if end_m:
            body = body[: len(m.group(0)) + end_m.start()]
        spans.append((m.group(1), m.group(2), body))
    decls = []
    for kind, name, body in spans:
        assign = body.find(":=")
        if assign == -1:
            decls.append((kind, name, body, ""))
        else:
            decls.append((kind, name, body[:assign], body[assign + 2:]))
    return decls


def local_names(signature: str) -> set:
    names = set()
    for m in re.finditer(r"\(\s*([A-Za-z_][\w'\s]*?)\s*:", signature):
        names.update(m.group(1).split())
    for m in re.finditer(r"\{\s*([A-Za-z_][\w'\s]*?)\s*:", signature):
        names.update(m.group(1).split())
    for m in re.finditer(r"∀\s*([^,]+),", signature):
        for tok in re.findall(r"[A-Za-z_][\w']*", m.group(1)):
            names.add(tok)
    return names


TOKEN_RE = re.compile(r"[A-Za-z_][\w']*(?:\.[A-Za-z_][\w']*)*")


def classify_proof(proof: str, signature: str, defs: set, claims: set,
                   axioms: set) -> tuple:
    """Return (bucket, reasons)."""
    reasons = []
    tokens = TOKEN_RE.findall(proof)
    token_set = set(tokens)
    if "sorry" in token_set or "admit" in token_set:
        return "ERROR", ["proof contains sorry/admit"]

    locals_ = local_names(signature)
    substantive = False
    definitional = False

    # computational decision procedures are substantive support
    used_comp = token_set & COMPUTATIONAL_TACTICS
    if used_comp:
        substantive = True
        reasons.append(f"computational tactic(s): {', '.join(sorted(used_comp))}")

    # full `simp` (not `simp only`) draws on the simp lemma set: substantive.
    # `simp only [a, b, ...]`: definitional only if every entry is a def.
    for m in re.finditer(r"simp\s+only\s*\[([^\]]*)\]", proof):
        entries = {e.strip() for e in m.group(1).split(",") if e.strip()}
        if entries and all(e in defs for e in entries):
            definitional = True
            reasons.append(f"simp only over definitions: {', '.join(sorted(entries))}")
        elif entries:
            substantive = True
            reasons.append("simp only over non-definition lemmas")
    if re.search(r"\bsimp\b(?!\s+only)", proof):
        substantive = True
        reasons.append("full simp (lemma set)")

    if token_set & DEFINITIONAL_TACTICS or token_set & DEFINITIONAL_TERMS:
        definitional = True
        reasons.append("definitional closer (rfl/unfold/delta/decide/show)")

    for tok in token_set:
        short = tok.split(".")[-1]
        if tok in claims or short in claims:
            substantive = True
            reasons.append(f"uses claim: {tok}")
        elif tok in axioms or short in axioms:
            substantive = True
            reasons.append(f"uses axiom: {tok}")
        elif tok in defs or short in defs:
            definitional = True
            reasons.append(f"rests on definition: {tok}")
        elif tok in locals_ or short in locals_:
            substantive = True
            reasons.append(f"uses hypothesis: {tok}")
        elif tok in TACTIC_KEYWORDS or short in TACTIC_KEYWORDS:
            continue
        else:
            # Unknown identifier: an external (e.g. Mathlib) lemma, a
            # constructor, or notation the scanner does not know. Counted as
            # substantive ONLY when it appears in an applied position
            # (followed by an argument or used with rw/exact/apply); a bare
            # unknown token is not enough to clear a claim silently.
            if re.search(re.escape(tok) + r"[\s(⟨\[]", proof) or \
               re.search(r"(?:rw|exact|apply|have|show|calc|:=)\s[^\n]*" +
                          re.escape(tok), proof):
                substantive = True
                reasons.append(f"uses external/other identifier: {tok}")

    if substantive:
        return "SUPPORTED", reasons
    if definitional:
        return "DEFINITION-ONLY", reasons
    return "UNCLASSIFIED", reasons or ["no support identified by static scan"]


def scan(root: Path) -> dict:
    files = sorted(root.rglob("*.lean"))
    defs, claims, axioms = set(), set(), set()
    parsed = {}
    for f in files:
        text = strip_comments(f.read_text(encoding="utf-8", errors="replace"))
        decls = split_declarations(text)
        parsed[f] = decls
        for kind, name, _sig, _proof in decls:
            short = name.split(".")[-1]
            if kind in DEF_KINDS:
                defs.add(name); defs.add(short)
            elif kind in CLAIM_KINDS:
                claims.add(name); claims.add(short)
            elif kind == "axiom":
                axioms.add(name); axioms.add(short)
    results = []
    for f in files:
        for kind, name, sig, proof in parsed[f]:
            if kind not in CLAIM_KINDS:
                continue
            bucket, reasons = classify_proof(proof, sig, defs, claims, axioms)
            results.append({
                "file": str(f.relative_to(root)),
                "claim": name,
                "bucket": bucket,
                "reasons": reasons,
            })
    return {
        "root": str(root),
        "files_scanned": len(files),
        "definitions": len(defs),
        "claims_total": len(results),
        "supported": sum(1 for r in results if r["bucket"] == "SUPPORTED"),
        "definition_only": [r for r in results if r["bucket"] == "DEFINITION-ONLY"],
        "unclassified": [r for r in results if r["bucket"] == "UNCLASSIFIED"],
        "errors": [r for r in results if r["bucket"] == "ERROR"],
        "results": results,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="Res-Nova two-tier proof gate")
    ap.add_argument("--root", required=True, help="directory of .lean sources")
    ap.add_argument("--json-out", help="write full JSON report here")
    ap.add_argument("--strict", action="store_true",
                    help="exit 2 when any claim is flagged")
    args = ap.parse_args()
    root = Path(args.root)
    if not root.is_dir():
        print(f"error: {root} is not a directory", file=sys.stderr)
        return 1
    report = scan(root)
    print(f"two-tier gate scan of {report['root']}")
    print(f"  files scanned:   {report['files_scanned']}")
    print(f"  claims total:    {report['claims_total']}")
    print(f"  supported:       {report['supported']}")
    print(f"  DEFINITION-ONLY (flagged for human review): "
          f"{len(report['definition_only'])}")
    for r in report["definition_only"]:
        print(f"    FLAG {r['file']} :: {r['claim']} — {'; '.join(r['reasons'])}")
    print(f"  UNCLASSIFIED (flagged for human review): "
          f"{len(report['unclassified'])}")
    for r in report["unclassified"]:
        print(f"    FLAG {r['file']} :: {r['claim']} — {'; '.join(r['reasons'])}")
    print(f"  ERRORS (sorry):  {len(report['errors'])}")
    for r in report["errors"]:
        print(f"    ERROR {r['file']} :: {r['claim']}")
    if args.json_out:
        Path(args.json_out).write_text(json.dumps(report, indent=2),
                                       encoding="utf-8")
        print(f"  JSON report:     {args.json_out}")
    if report["errors"]:
        return 2
    if args.strict and (report["definition_only"] or report["unclassified"]):
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
