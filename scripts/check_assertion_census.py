#!/usr/bin/env python3
"""Assertion census: catch the pattern of assuming the result and calling it Complete.

Three failure modes, all mechanical:

  CIRCULAR     an axiom whose name or statement restates a famous open result.
               `axiom riemann_hypothesis` proves nothing about the Riemann hypothesis.
  HOLLOW       a file named Complete / Final / Proven / Solution that still carries
               axioms or sorry. The name is the claim; the body does not support it.
  SCAFFOLD     axioms present under an ordinary name. Legitimate, but it must be
               labelled as conditional, never cited as a result.

  python3 scripts/check_assertion_census.py [paths...]
Exit 1 only with --fail-on-circular, so the census can run in CI as a report first.
"""
import re, sys, json, pathlib

# Open problems: assuming one of these IS the circularity.
OPEN = re.compile(r'(riemann_hypothesis|p_neq_np|p_vs_np|hodge_conjecture|yang_mills_gap|mass_gap|'
                  r'navier_stokes_global|global_regularity|bsd_conjecture|bsd_hard|bsd_easy|'
                  r'collatz|goldbach|twin_prime|continuum_hypothesis)', re.I)
# Proved results: axiomatizing these is normal formalization practice, not circularity.
ESTABLISHED = re.compile(r'(modularity|kolyvagin|gross_zagier|mazur|lefschetz|serrin|hardy|'
                         r'borel|cook_levin|karp|weil|faltings)', re.I)
NAMED_COMPLETE = re.compile(r'(complete|final|proven|solution|solved)', re.I)
AXIOM = re.compile(r'^\s*axiom\s+([A-Za-z0-9_\'.]+)', re.M)
THEOREM = re.compile(r'^\s*(?:theorem|lemma)\s+([A-Za-z0-9_\'.]+)', re.M)

args = [a for a in sys.argv[1:] if not a.startswith('--')]
EXCL = []
if '--exclude' in sys.argv:
    EXCL = [x for x in sys.argv[sys.argv.index('--exclude') + 1].split(',') if x]
fail_on = '--fail-on-circular' in sys.argv
roots = [pathlib.Path(a) for a in args] or [pathlib.Path('.')]

rows, tally = [], {'CLEAN': 0, 'CIRCULAR': 0, 'HOLLOW': 0, 'SCAFFOLD': 0}
for root in roots:
    files = [root] if root.is_file() else [p for p in root.rglob('*.lean')
             if '.git' not in p.parts and not any(e in str(p) for e in EXCL)]
    for p in files:
        try:
            src = p.read_text(errors='ignore')
        except Exception:
            continue
        body = re.sub(r'--[^\n]*', '', re.sub(r'/-.*?-/', '', src, flags=re.S))
        axioms = AXIOM.findall(body)
        thms = THEOREM.findall(body)
        sorry = len(re.findall(r'\bsorry\b', body))
        verdict, why = 'CLEAN', []
        circ = [a for a in axioms if OPEN.search(a) and not ESTABLISHED.search(a)]
        cited = [a for a in axioms if ESTABLISHED.search(a)]
        if circ:
            verdict = 'CIRCULAR'
            why.append('assumes an OPEN problem: ' + ', '.join(circ))
        if NAMED_COMPLETE.search(p.name) and (axioms or sorry):
            verdict = 'HOLLOW' if verdict != 'CIRCULAR' else verdict
            why.append(f'name claims completeness but has {len(axioms)} axioms and {sorry} sorry')
        if axioms and verdict == 'CLEAN':
            verdict = 'SCAFFOLD'
            why.append(f'{len(axioms)} axioms, conditional only' + (f'; cites proved theorems: {", ".join(cited[:3])}' if cited else ''))
        tally[verdict] += 1
        if verdict != 'CLEAN':
            rows.append({'file': str(p), 'verdict': verdict, 'axioms': axioms[:6],
                         'theorems': len(thms), 'sorry': sorry, 'why': why})

rows.sort(key=lambda r: {'CIRCULAR': 0, 'HOLLOW': 1, 'SCAFFOLD': 2}[r['verdict']])
print(json.dumps({'files_scanned': sum(tally.values()), 'tally': tally,
                  'findings': len(rows), 'detail': rows[:40]}, indent=1))
if fail_on and tally['CIRCULAR']:
    sys.exit(1)
