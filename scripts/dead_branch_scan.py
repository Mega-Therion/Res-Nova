#!/usr/bin/env python3
"""Fail the build when a retired construction appears on a live surface.

CURRENT_STATE_READ_THIS_FIRST.md exists because an external agent built a brief
from cached material and wrote four papers on a function that had been falsified
two hours earlier. The countermeasure was a document agents are told to read.

A document is not a countermeasure. On 2026-09-20 a fresh Claude session
re-derived the internal-gauge soldering no-go -- retracted seven weeks earlier,
with an audit already on disk -- and published three canonical notes on top of
it. The instruction to read the file was in place. It did not help, partly
because the dispatch rule pointed at a path that did not exist.

This makes the same rule mechanical: retired entities fail the gate.

    python3 scripts/dead_branch_scan.py            # report
    python3 scripts/dead_branch_scan.py --check    # exit 1 on a live hit
    python3 scripts/dead_branch_scan.py --self-test
"""
from __future__ import annotations

import argparse
import re
import subprocess
import sys
import hashlib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import corpus_surfaces  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
BASELINE = ROOT / "docs" / "dead_branch_baseline.txt"

# Written forms of sqrt(1+x^2) and x/(1+x), for the mu-name entity in RETIRED.
_SQRT = (r"(?:\\sqrt\s*\{\s*1\s*\+\s*x\s*\^\s*\{?2\}?\s*\}"
         r"|sqrt\s*\(\s*1\s*\+\s*x\s*(?:(?:\*\*|\^)\s*2|²)\s*\)"
         r"|√\s*\(?\s*1\s*\+\s*x\s*(?:²|\^\s*2))")
_LIN = r"(?:x\s*/\s*\(\s*1\s*\+\s*x\s*\)|\\frac\s*\{\s*x\s*\}\s*\{\s*1\s*\+\s*x\s*\})"
# Between a formula and a name that FOLLOWS it, a comma or "and" means the name
# starts the next item of a list ("x/(1+x), the standard ..."), not a label.
_TAIL = r"(?:(?!standard|std|simple|=|,|\band\b)[^\n]){0,15}?"

# (label, pattern, what to use instead)
RETIRED = [
    # The Unicode forms (μ_dual, μ(x) = x/(1+x)) were added 2026-10-09. Until then the
    # pattern matched only LaTeX "\\mu" and ASCII "mu_dual", so a public book chapter
    # presenting x/(1+x) as "the core of Res Nova" in plain Unicode passed the gate.
    ("mu_dual interpolating function",
     re.compile(r"\\mu_\{?\\?(?:text|mathrm)?\{?dual\}?|mu_dual|μ_\{?\\?(?:text|mathrm)?\{?dual|"
                r"(?:\\mu|μ)\s*\(\s*x\s*\)\s*=\s*x\s*/\s*\(\s*1\s*\+\s*x\s*\)"),
     "mu_std(x) = x/sqrt(1+x^2); mu_dual falsified 2026-09-12"),
    ("F_dual kinetic function",
     # \mathcal{F}_{\text{dual}} is the form the LaTeX actually uses and the
     # old pattern missed it entirely: there is no contiguous "F_" in
     # "\mathcal{F}_{\text{dual}}", so the dead entity's commonest written
     # form slipped the gate completely. Allow a "}" between F and "_".
     # The explicit Unicode formula was added 2026-10-09 with the mu_dual forms.
     re.compile(r"F\}?_\{?\\?(?:text|mathrm|rm)?\s*\{?dual\}?|F_dual|"
                r"(?:x²\s*/\s*2|½\s*x²)\s*[-−]\s*x\s*\+\s*ln\s*\(\s*1\s*\+\s*x\s*\)"),
     "the mu_std branch; F_dual falsified with mu_dual"),
    ("V_240 big-dimension substrate",
     re.compile(r"V_\{?240\}?|57,?600\s*[-\s]*dimensional|"
                r"V_m\(\\mathbb\{R\}\^N\).{0,40}240"),
     "V_2(R^3) via Cartan triality; V_240 retired 2026-08-25"),
    ("generalized Einstein-aether completion",
     re.compile(r"generali[sz]ed Einstein[- ]aether|disformal coupling.{0,30}"
                r"vector field"),
     "AeST (Skordis-Zlosnik, arXiv:2007.00082); retired 2026-09-12"),
    ("internal-gauge soldering",
     re.compile(r"internal[- ]gauge soldering|baryon[- ]to[- ]internal[- ]curvature"),
     "AeST covariant completion; retracted 2026-08-02"),
    ("fabricated a0(z) figure",
     re.compile(r"a0_z_analysis\.png"),
     "do not cite -- 3 of 5 points fabricated"),
    # Added 2026-10-09. The mu_dual-era SPARC benchmark sat on the canonical manuscript,
    # FOR_REFEREES.md and the parameter budget for three weeks after PARAMETER_LEDGER.json
    # was recomputed under mu_std, and under mu_std the Tier 0 order reverses. Those tables
    # are now generated (scripts/sparc_benchmark_tables.py). This catches the old numbers
    # wherever they are typed back in by hand.
    ("mu_dual-era SPARC benchmark numbers",
     re.compile(r"\b9\.20\b[^\n]{0,80}\b11\.35\b|\b11\.35\b[^\n]{0,80}\b9\.20\b|"
                r"\b2\.95\b[^\n]{0,80}\b2\.89\b|(?:GOD|Tier)[^\n|]{0,60}\|[^\n]{0,40}\b(?:9\.20|2\.95)\b|"
                r"median[^\n]{0,30}\b(?:9\.20|2\.95)\b"),
     "PARAMETER_LEDGER.json under mu_std (Tier 0 GOD 11.08 / MOND 9.93; Tier 1 3.36 / 3.41); "
     "generated tables: scripts/sparc_benchmark_tables.py"),
    # Added 2026-10-09. The withdrawn claim: the model, a0 or mu has no free parameter.
    # The standing position is two irreducible inputs, the a0 scale and the choice of mu.
    # Most live mentions are negations ("is not parameter-free"), so this entity also
    # has a per-line filter (NEGATED below). "Zero parameters re-fitted at the test"
    # describes a held-out test, not the model, and does not fire.
    ("zero-free-parameter claim",
     re.compile(r"zero[- ]free[- ]param|\b0 free param|"
                r"zero[- ]param(?:eter)?s?\b(?![^\n]{0,25}re-?fit)|no free param|"
                r"parameter[- ]free|without (?:any )?(?:free|adjustable) param|"
                r"no adjustable param|zero adjustable|no free inputs?\b|"
                r"free of (?:free|adjustable) param", re.I),
     "name the two irreducible inputs (the a0 scale and the mu choice), or the tier "
     "definition, e.g. 'no per-galaxy fitted parameters'"),
    # Added 2026-10-09. The MOND literature calls x/(1+x) the "simple" mu and
    # x/sqrt(1+x^2) the "standard" mu (Famaey & McGaugh 2012, Living Rev. Relativ.
    # 15, 10, Eqs. 42 and 49); the corpus's mu_std is the standard one. Several
    # surfaces had the two names swapped. A line naming both correctly does not
    # fire: the other name sits between the word and its formula.
    ("swapped MOND mu names",
     re.compile(r"simple(?:(?!standard|std)[^\n]){0,60}?" + _SQRT
                + r"|" + _SQRT + _TAIL + r"\bsimple"
                + r"|standard(?:(?!simple)[^\n]){0,40}?" + _LIN
                + r"|" + _LIN + _TAIL + r"\bstandard", re.I),
     "simple = x/(1+x); standard = x/sqrt(1+x^2) = mu_std (Famaey & McGaugh 2012, Eqs. 42, 49)"),
    # Added 2026-10-11 from the Zenodo claim audit (1,102 claims, 25 live papers). The published
    # Information Tension Theory paper (all 12 versions) names 0.9539 "chi_s"; that value is kappa.
    ("0.9539 named chi_s",
     re.compile(r"(?:\\chi_\{?s\}?|χ_s|χₛ|\bchi_s)\s*(?:=|≈|\\approx|~)\s*0\.9539"),
     "0.9539 is kappa (theta = 0.70, settled 2026-09-26); chi_s = sqrt(sqrt2 - 1/2) = 0.956145 is a different constant"),
    # The same paper reports the Trinity 2.0 substitution value as a measured boost. The methods
    # note (03_observer_jwst/Trinity_2_0_Methods_Note.md) records it as an input, not a measurement;
    # that note names 141.99x without "boost" and does not fire.
    ("Trinity 2.0 cited as a measurement",
     re.compile(r"141\.99\d*\s*(?:x|×|\\times)[^\n]{0,40}\bboost\b"
                r"|Trinity\s*2\.0[^\n]{0,80}\b(?:confirm\w*|evidence|resolv\w*)\b", re.I),
     "Trinity 2.0 is a forward-substitution consistency check; 141.99x is its input, not a measurement "
     "(03_observer_jwst/Trinity_2_0_Methods_Note.md)"),
    # The same paper writes v = v_N * T(r) with T(r) carrying the formula of tau = 1 + 2/chi.
    # With a_tot = g_N * tau, the historical tau law reads v = v_N * sqrt(tau).
    ("v_N * T(r) velocity law",
     re.compile(r"v_\{?(?:yett|Yett|ITT)\}?\s*=\s*v_\{?(?:newton|Newton|N)\}?\s*"
                r"(?:\\times|×|\*|\\cdot|·)\s*T\(r\)"),
     "historical tau law: v = v_N sqrt(tau) (docs/corrections/ITT_VELOCITY_LAW_2026-10-11.md); "
     "the live galaxy law is quasistatic AQUAL with mu_std"),
    # Added 2026-12-02 (CANON.md / RULINGS.md R1). The 2026-11-21 scope ruling
    # (E-16) makes the solar system Newton/GR: Cassini is not a gate on mu_std.
    # Agents kept re-importing "mu_std fails Cassini (+8.7 sigma)" from older
    # files and from an always-on rules file. Existing mentions are baselined
    # (ratchet); new ones fail unless the line is framed as out-of-domain,
    # extrapolation, not-a-gate, E-16, withdrawn or superseded.
    ("mu_std fails Cassini claim",
     re.compile(r"(?:\bfails?\b|\bfailing\b|exclud\w*|exclusion|conflict)[^\n]{0,60}cassini|"
                r"cassini[^\n]{0,80}(?:exclud\w*|(?<!pass/)(?<!pass-)(?<!pass–)\bfails?\b|conflict)|"
                r"\+\s?8\.7\s*(?:σ|\\sigma|sigma)", re.I),
     "scope ruling 2026-11-21 (E-16): Cassini Q2 is an out-of-domain solar-system measurement, "
     "not a gate on mu_std; see CANON.md and RULINGS.md R1"),
]

# Surfaces where a retired entity is a defect. Everything else -- archives,
# logs, retracted papers, audit scripts, this file -- may name them freely.
# zenodo*.json is here because it is a PUBLISHED DESCRIPTION -- it becomes the
# public deposit record -- and C-04 sat open in it for weeks precisely because
# this gate only ever looked at prose. Measurement artifacts (A0_REEXTRACTION_*,
# PARAMETER_LEDGER, claims.json) are deliberately NOT globbed: a data file that
# records a0 under mu_dual as the falsified control must name it, and scanning
# those would punish correct provenance.
# visualizer/ added 2026-09-30: it is deployed publicly on Vercel, and it was
# still computing rotation curves with the falsified mu_dual and presenting
# F_dual as [P] -- invisible to this gate, which only read prose.
# .zenodo.json and CITATION.cff added 2026-10-09. Zenodo's GitHub integration publishes the
# deposit from .zenodo.json, and "zenodo*.json" never matched the dotfile, so the description
# that actually goes public was outside the gate.
LIVE_GLOBS = ("*.tex", "*.md", "zenodo*.json", ".zenodo.json", "CITATION.cff",
              "visualizer/*.html", "visualizer/*.js")
EXEMPT = (
    "raw/Logs/", "imports/", "records/imported_", "80_Archive/", "obsidian_vault_legacy/", "archive/",
    "docs/recovered/", "archive_previous_iterations/", "Tier_2_Physics_Attempt/",
    "CURRENT_STATE_READ_THIS_FIRST.md", "scripts/", "SOLDERING_",
    "PEER_REVIEW_READINESS.md", "TARGET_D7_COVARIANT_COMPLETION.md",
    "TARGET_D1_SUPPLEMENT", "TARGET_D2_SUPPLEMENT", "_AUDIT_", "AUDIT_LEDGER",
    "CHANGELOG", "OPEN_PROBLEMS", "VERIFICATION_RUN",
    # Audit artifacts whose SUBJECT is the retired entities. Naming a dead
    # branch in order to flag it is the intended use, not a violation.
    "RES_NOVA_INVENTORY_", "RES_NOVA_CONTRADICTION_LOG_",
    # The record of mu_dual's falsification. Its subject is the retired function.
    "MU_DUAL_SOLAR_SYSTEM_RECONCILIATION_",
)
# A line that marks the entity as dead is a correct mention, not a violation.
# A document-level notice remediates the mentions it actually covers. Local
# +/-3-line context cannot see a banner 200 lines above, so the head of the
# file is checked separately -- but PER ENTITY. A V_240 substrate banner does
# NOT license an unqualified F_dual claim later in the same file; an earlier
# version of this rule exempted whole files and silenced 28 of them.
# "STATUS NOTICE" and a dated "Status (YYYY-MM-DD):" header were added 2026-10-09:
# PRD_supplementary/README.md withdrew its "parameter-free" framing in a notice the
# gate could not recognise. Both are explicit notice markers, not prose.
FILE_NOTICE = re.compile(
    r"BRANCH NOTICE|BRANCH NOTE|SUBSTRATE NOTICE|STATUS NOTICE|SUPERSEDED|RETRACTED|"
    r"\bstatus \(\d{4}-\d{2}-\d{2}\)|"
    r"retired (branch|substrate)|falsified .{0,30}(branch|function)", re.I)
# 200, not 40: a LaTeX preamble routinely runs past 100 lines, so a banner
# placed correctly right after \maketitle sat OUTSIDE a 40-line window and the
# gate could not see it. This is safe only because the exemption is
# entity-scoped -- head_notice_covers() still requires the notice to name the
# very entity being flagged, so a V_240 banner never licenses an F_dual claim
# no matter how wide this window is.
FILE_NOTICE_HEAD_LINES = 200


NOTICE_BLOCK_LINES = 14


def head_notice_covers(head: str, label: str) -> bool:
    """True only if a notice BLOCK in the head names this very entity.

    The entity must appear inside the notice itself, not merely somewhere in
    the head. Requiring only "somewhere in the head" was wrong: once the head
    window grew past a LaTeX preamble, ordinary body prose mentioning F_dual
    satisfied it, and a V_240 banner silently licensed an F_dual claim -- the
    exact over-permissiveness this function exists to prevent."""
    lines = head.splitlines()
    pats = [pat for lbl, pat, _ in RETIRED if lbl == label]
    if not pats:
        return False
    for i, line in enumerate(lines):
        if not FILE_NOTICE.search(line):
            continue
        # Bound the block by the notice's OWN structure, not a fixed window.
        # A fixed window absorbed ordinary prose that followed a short banner,
        # which is how a V_240 notice could still cover an F_dual mention.
        # Terminate on: a blank line; the line closing a \fbox/\parbox group
        # ("}}"); or leaving a markdown blockquote run.
        quoted = line.lstrip().startswith(">")
        span = []
        for ln in lines[i:i + NOTICE_BLOCK_LINES]:
            if span:
                if not ln.strip():
                    break
                if quoted and not ln.lstrip().startswith(">"):
                    break
            span.append(ln)
            # "}}" closes a LaTeX \fbox{\parbox{...}} banner. Inside a markdown
            # blockquote it is usually math ("\mathcal{F}_{\text{dual}}"), and ending
            # the block there cut a TTEY notice off before the mu(x) = x/(1+x) it names.
            if "}}" in ln and not quoted:
                break
        block = "\n".join(span)
        if any(p.search(block) for p in pats):
            return True
    return False

RETIRED_CONTEXT = re.compile(
    r"retire|retract|falsif|dead|do not use|superseded|obsolete|"
    r"no[- ]go|historical|deprecat|\[X\]|void|predates|"
    r"ruled out|excluded by|withdr[ae]wn?|misreading|"
    r"\bcorrection \(\d{4}-\d{2}-\d{2}\)", re.I)

# Per-entity filter for mentions that are correct as written. The free-parameter
# claim is the first entity whose live mentions are mostly negations ("no claim of
# zero free parameters") or quotations of the phrase itself ("replace ambiguous
# 'zero-parameter' language"), so for it a match preceded by a negation, or opened
# by a quote mark, is a mention and not a use.
# The negation has to govern the phrase: at most three words between them, with no
# clause punctuation in between. A 45-character window was too loose. It let "This is
# not a fit: the model has zero free parameters" through, and also "Rather than fitting
# a0, we use a parameter-free scale" (both are self-test cases).
_WORD = r"(?:[^\s;:!?.]|\.(?=\d))+"
NEGATED = {
    "zero-free-parameter claim": re.compile(
        r"(?:\bno claim of|\bnot\b|\bnever\b|\bnor\b|n't\b|\bneither\b|\bno longer\b|"
        r"\bdrop(?:s|ped)?\b|\brather than\b|\binstead of\b)"
        r"(?:[ \t,]+" + _WORD + r"){0,3}[ \t,]*$", re.I),
}
_QUOTES = "\"'`\u201c\u201d\u2018\u2019"


def entity_match(label: str, pat: re.Pattern, line: str):
    """First match of an entity on a line that is a use, not a negated mention."""
    neg = NEGATED.get(label)
    for m in pat.finditer(line):
        before = line[:m.start()]
        if neg is not None and (neg.search(before) or (before and before[-1] in _QUOTES)):
            continue
        return m
    return None


# Surface enumeration lives in scripts/corpus_surfaces.py -- the single place
# that binds this submodule to 00_CANONICAL. Three gates were each written with
# their own `git -C <submodule> ls-files` and all three were blind to the
# canonical directory; sharing the helper stops the next one repeating it.
def tracked() -> list[tuple[Path, str]]:
    """(absolute path, display path) for every live surface this gate owns."""
    return corpus_surfaces.surfaces(LIVE_GLOBS, EXEMPT)


# Per-entity context that marks a mention as correctly framed. Global
# RETIRED_CONTEXT words (withdrawn, superseded, ...) already exempt a line;
# these are the extra framings that are correct for one entity only.
ENTITY_CONTEXT = {
    "mu_std fails Cassini claim": re.compile(
        r"out[- ]of[- ]domain|extrapolat|not a gate|\bE-16\b|GALAXY_LAW_SCOPE|"
        r"scope ruling|v1\.7\.0|neither said to fail|nor claimed to clear", re.I),
}


def baseline_key(rel: str, label: str, line: str) -> str:
    """Key a baselined mention by its CONTENT, not its line number.

    Keying on file:line meant that inserting text anywhere above a baselined
    mention shifted it and the gate reported a phantom new violation -- which
    is exactly what happened when D3 gained its citation block. The hash of
    the normalised line survives edits elsewhere in the file and still changes
    if the mention itself is edited."""
    digest = hashlib.sha1(" ".join(line.split()).encode("utf-8")).hexdigest()[:12]
    return f"{rel}::{label}::{digest}"


def load_baseline() -> set[str]:
    if not BASELINE.exists():
        return set()
    return {l.strip() for l in BASELINE.read_text(encoding="utf-8").splitlines()
            if l.strip() and not l.startswith("#")}


def scan_lines(lines: list[str], rel: str, base: set[str]) -> list[str]:
    """Decide every line of ONE surface.

    Split out of scan() so the permissiveness regression (--regression) can
    drive the REAL decision path over synthetic fixtures. If the test had its
    own copy of this logic it could pass while scan() rotted, which is the
    failure mode the regression exists to catch."""
    hits = []
    head = "\n".join(lines[:FILE_NOTICE_HEAD_LINES])
    for n, line in enumerate(lines, 1):
        window = "\n".join(lines[max(0, n - 3):n + 2])
        if RETIRED_CONTEXT.search(window):
            continue
        for label, pat, instead in RETIRED:
            m = entity_match(label, pat, line)
            if m:
                ectx = ENTITY_CONTEXT.get(label)
                if ectx is not None and ectx.search(window):
                    break
                if head_notice_covers(head, label):
                    break
                if baseline_key(rel, label, line) in base:
                    break
                hits.append(f"{rel}:{n}: {label} -- {m.group(0)[:40]!r}\n"
                            f"      use instead: {instead}")
                break
    return hits


def scan(skip_baseline: bool = False) -> list[str]:
    base = load_baseline() if skip_baseline else set()
    hits = []
    for path, rel in tracked():
        try:
            lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
        except OSError:
            continue
        hits.extend(scan_lines(lines, rel, base))
    return hits


# --------------------------------------------------------------------------
# Permissiveness regression.
#
# This rule has failed OPEN twice, both times silently, and both times it was
# an ad-hoc manual injection test that caught it -- never the self-test:
#
#   1. The first file-notice rule exempted the WHOLE file once any notice
#      appeared in its head. A V_240 banner in PAPER_02 then silenced an
#      injected F_dual claim, and 28 of 130 files were wholly blind.
#   2. Fixing that, the head window was later widened 40 -> 200 so banners
#      after a LaTeX \maketitle could be seen. head_notice_covers() asked only
#      whether the entity appeared ANYWHERE IN THE HEAD, so with a wide window
#      ordinary body prose naming F_dual satisfied it -- a V_240 banner again
#      licensed an F_dual claim.
#
# Both are the same failure: a notice about entity A excusing a live claim
# about entity B. These fixtures pin that shut. They run the real scan_lines()
# path and touch no tracked file, so the gate can never leave the repo dirty.
# --------------------------------------------------------------------------

_PREAMBLE = ["\\documentclass{article}"] + [f"% preamble filler {i}" for i in range(120)]
_V240_NOTICE = [
    "\\fbox{\\parbox{0.9\\textwidth}{\\textbf{SUBSTRATE NOTICE (2026-09-20).}",
    "This document states its substrate on the big-dimension frame",
    "$V_{240}(\\mathbb{R}^{57{,}600})$, which was \\textbf{retired 2026-08-25}.",
    "The live substrate is $V_2(\\mathbb{R}^3)$ via Cartan triality.}}",
]
_FDUAL_NOTICE = [
    "\\textbf{BRANCH NOTICE.} The results below are proved about",
    "$\\mathcal{F}_{\\text{dual}}$, a \\textbf{retired} branch falsified 2026-09-12.",
]
_FILLER = [f"Ordinary body text line {i}." for i in range(40)]
_CLAIM_FDUAL = ["We adopt $F_{dual}$ as the live kinetic function."]
_CLAIM_V240 = ["The substrate is $V_{240}(\\mathbb{R}^{57{,}600})$."]
_ZFP_NOTICE = ["% STATUS NOTICE (2026-10-09): SUPERSEDED in part. The zero-parameter framing",
               "% of this document gave way to two irreducible inputs (a0 scale, mu choice)."]
_CLAIM_ZFP = ["The fit uses zero free parameters."]
# Markdown notices (2026-10-09): a dated "Status (...)" header, and a blockquote
# BRANCH NOTICE whose first line closes LaTeX braces ("}}") before naming mu_dual.
_STATUS_MD_NOTICE = ["> **Status (2026-10-03): framing withdrawn.** Its \"parameter-free\" wording",
                     "> is withdrawn; the model carries two irreducible inputs."]
_TTEY_MD_NOTICE = ["> **BRANCH NOTICE (2026-09-20).** The results below concern",
                   "> $\\mathcal{F}_{\\text{dual}}(x) = \\tfrac12 x^2 - x + \\ln(1+x)$ and its constitutive",
                   "> ratio $\\mu(x) = x/(1+x)$, a branch falsified on 2026-09-12."]
_CLAIM_MUDUAL_MD = ["With `μ(x) = x/(1+x)`:"]


def _regression_cases() -> list[tuple[str, list[str], str, bool]]:
    """(name, lines, entity-label-substring, must_fire)"""
    return [
        # The two historical escapes, in fixture form.
        ("V_240 notice must NOT license an F_dual claim",
         _PREAMBLE + _V240_NOTICE + _FILLER + _CLAIM_FDUAL, "F_dual", True),
        ("body prose naming F_dual in the head must NOT license it either",
         _PREAMBLE + _V240_NOTICE
         + ["Historically F_dual was studied here."] + _FILLER
         + _CLAIM_FDUAL, "F_dual", True),
        # The exemption must still work for the entity it names.
        ("V_240 notice DOES cover V_240 mentions",
         _PREAMBLE + _V240_NOTICE + _FILLER + _CLAIM_V240, "V_240", False),
        ("F_dual notice DOES cover F_dual mentions",
         _PREAMBLE + _FDUAL_NOTICE + _FILLER + _CLAIM_FDUAL, "F_dual", False),
        # A banner placed after a long preamble must be visible at all.
        ("notice past line 40 is still seen (head window)",
         _PREAMBLE + _FILLER + _V240_NOTICE + _FILLER + _CLAIM_V240, "V_240", False),
        # No notice anywhere: the claim must fire.
        ("unremediated F_dual claim fires",
         _PREAMBLE + _FILLER + _CLAIM_FDUAL, "F_dual", True),
        # Local remediation on the line itself still works.
        ("inline 'ruled out' remediates",
         _PREAMBLE + ["$F_{dual}$ is ruled out by solar-system screening."],
         "F_dual", False),
        # The free-parameter entity (2026-10-09): same per-entity rule.
        ("V_240 notice must NOT license a zero-free-parameter claim",
         _PREAMBLE + _V240_NOTICE + _FILLER + _CLAIM_ZFP, "zero-free-parameter", True),
        ("a notice naming the zero-parameter framing DOES cover it",
         _PREAMBLE + _ZFP_NOTICE + _FILLER + _CLAIM_ZFP, "zero-free-parameter", False),
        ("a dated markdown 'Status (...)' notice DOES cover what it names",
         _STATUS_MD_NOTICE + _FILLER + ["The fit is parameter-free."], "zero-free-parameter", False),
        ("a STATUS notice about the zero-parameter framing must NOT license V_240",
         _PREAMBLE + _ZFP_NOTICE + _FILLER + _CLAIM_V240, "V_240", True),
        ("a blockquote notice is not cut short by '}}' in its math",
         _TTEY_MD_NOTICE + _FILLER + _CLAIM_MUDUAL_MD, "mu_dual", False),
        ("without a notice the same Unicode mu_dual line fires",
         _FILLER + _CLAIM_MUDUAL_MD, "mu_dual", True),
        # Entities added 2026-10-11 (Zenodo claim audit): each fires on its published form
        # and stays quiet on the correct form.
        ("0.9539 named chi_s fires",
         _FILLER + ["The sovereign boundary is $\\chi_s = 0.9539$."], "0.9539 named chi_s", True),
        ("chi_s = 0.956145 beside kappa = 0.9539 does not fire",
         _FILLER + ["$\\chi_s = 0.956145$ and $\\kappa = 0.9539$ are different constants."],
         "0.9539 named chi_s", False),
        ("a 141.99x boost presented as a result fires",
         _FILLER + ["Results confirm a consistent 141.99x Information Tension boost."],
         "Trinity 2.0 cited", True),
        ("the methods note's substitution line does not fire",
         _FILLER + ["- Substituted void mean: 141.9991× (this is the **input** being checked, not an output)"],
         "Trinity 2.0 cited", False),
        ("v_yett = v_newton times T(r) fires",
         _FILLER + ["$v_{yett} = v_{newton} \\times T(r)$"], "v_N * T(r)", True),
        ("v = v_N sqrt(tau) does not fire",
         _FILLER + ["$v = v_N\\sqrt{\\tau}$ with $\\tau = 1 + 2/\\chi$"], "v_N * T(r)", False),
    ]


def regression() -> int:
    bad = 0
    for name, lines, entity, must_fire in _regression_cases():
        hits = scan_lines(lines, "fixture.tex", set())
        fired = any(entity in h for h in hits)
        if fired != must_fire:
            want = "FIRE" if must_fire else "stay silent"
            print(f"  REGRESSION FAIL: {name}\n"
                  f"    expected the gate to {want}; it did not.")
            bad += 1
    verdict = "PASS" if not bad else "FAIL"
    print(f"dead_branch permissiveness regression: {verdict} "
          f"({len(_regression_cases())} fixtures, 0 tracked files touched)")
    return 1 if bad else 0


def self_test() -> int:
    cases = [
        ("mu_dual(x) = x/(1+x) is the interpolating function", True),
        ("the V_240 substrate underlies the frame", True),
        ("see a0_z_analysis.png for the fit", True),
        ("| GOD | 0 | 9.20 | 51.45 | Tier 0 GOD 9.20 vs MOND 11.35", True),
        ("Tier 1 GOD median 2.95 / 374 parameters; MOND 2.89 / 374", True),
        ("Tier 1 GOD median 3.36 / 374 parameters; MOND 3.41 / 374", False),
        ("mu_std(x) = x/sqrt(1+x^2) is the live branch", False),
        ("mu_dual was falsified on 2026-09-12 and is retired", False),
        # Unicode mu_dual / F_dual forms (2026-10-09)
        ("its derivative μ(x) = x/(1+x) is the interpolation", True),
        ("the function F(x) = x²/2 - x + ln(1+x)", True),
        ("μ_dual is the live interpolating function", True),
        # zero-free-parameter claim (2026-10-09)
        ("The model contains zero free parameters.", True),
        ("| Tier 0 (0 free params) | mu_std |", True),
        ("which provides a parameter-free geometric derivation of a0", True),
        ("# Parameter-free environmental screening", True),
        ("No free parameters. No fitting.", True),
        ("ZERO parameters are re-fitted at the test redshift", False),
        ("No claim of zero free parameters is made.", False),
        ("a0 = cH0/2pi is not a parameter-free derivation", False),
        ("Replace ambiguous \u201czero-parameter\u201d language with the tier definition", False),
        ("Tier 0 fits no per-galaxy parameters; the a0 scale and mu are fixed in advance", False),
        ("This is not a fit: the model has zero free parameters.", True),
        ("Rather than fitting a0, we use a parameter-free scale.", True),
        ("This is not a fit and the model has zero free parameters.", True),
        ("rather than a parameter-free one", False),
        ("drop the 1.07/zero-param claim", False),
        # swapped MOND mu names (2026-10-09)
        ("the simple function $\\mu(x) = x/\\sqrt{1+x^2}$ is derived", True),
        ("the 'simple' form x/\u221a(1+x\u00b2), the 'standard' form x/(1+x)", True),
        ("mu_std(x) = x/\u221a(1+x\u00b2) \u2014 the \"simple\" interpolating function", True),
        ("the standard function $\\mu(x) = \\frac{x}{1+x}$ fits the disks", True),
        ("the simple mu is x/(1+x) and the standard mu is x/sqrt(1+x^2)", False),
        ("$\\mu_{\\text{simple}} = x/(1+x)$, $\\mu_{\\text{std}} = x/\\sqrt{1+x^2}$", False),
        # Zenodo claim audit (2026-10-11)
        ("the Sovereign Boundary $\\chi_s = 0.9539$", True),
        ("$\\chi_s = 0.956145$ and $\\kappa = 0.9539$ are different constants", False),
        ("Results confirm a consistent 141.99x Information Tension boost.", True),
        ("Substituted void mean: 141.9991× (this is the input being checked, not an output)", False),
        ("$v_{yett} = v_{newton} \\times T(r)$", True),
        ("$v = v_N\\sqrt{\\tau}$ with $\\tau = 1 + 2/\\chi$", False),
        # "pass/fail" is an ordering contrast, not a Cassini failure claim (2026-12-27).
        ("all Cassini margins are larger; no pass/fail ordering changes", False),
    ]
    fails = 0
    for text, should_hit in cases:
        hit = any(entity_match(l, p, text) for l, p, _ in RETIRED)
        ctx = bool(RETIRED_CONTEXT.search(text))
        flagged = hit and not ctx
        if flagged != should_hit:
            print(f"SELF-TEST FAIL: {text!r} -> flagged={flagged}, "
                  f"expected {should_hit}", file=sys.stderr)
            fails += 1
    if fails:
        return 1
    print(f"dead_branch_scan self-test: PASS ({len(cases)} cases, "
          f"{len(RETIRED)} retired entities tracked)")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    ap.add_argument("--regression", action="store_true",
                    help="permissiveness fixtures; touches no tracked file")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    if args.regression:
        return regression()

    hits = scan(skip_baseline=args.check)
    base = load_baseline()
    print("DEAD-BRANCH SCAN")
    print("-" * 16)
    print(f"{'retired entities tracked':<34}{len(RETIRED)}")
    print(f"{'live surfaces scanned':<34}{len(tracked())}")
    print(f"{'violations':<34}{len(hits)}")
    if args.check and base:
        print(f"{'baselined (triaged, accepted)':<34}{len(base)}")
    if hits:
        print()
        for h in hits[:20]:
            print("  " + h)
        if len(hits) > 20:
            print(f"  ... and {len(hits) - 20} more")
    return 1 if (hits and args.check) else 0


if __name__ == "__main__":
    raise SystemExit(main())
