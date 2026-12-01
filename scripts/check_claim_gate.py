#!/usr/bin/env python3
"""Claim gate: every [P] in a claim-bearing document must resolve to a kernel-checked module.

Scope rule: only claim-bearing files are gated (manuscripts, claims tables, STATE).
Seedlings live at [S] and are ignored entirely. Promotion [S] -> [P] is the only gate point.

  python3 scripts/check_claim_gate.py [files...]
Env: RES_NOVA (default: this repo). Exit 1 on any unresolved [P].
"""
import re, sys, json, pathlib, os, subprocess

RN = pathlib.Path(os.environ.get('RES_NOVA', str(pathlib.Path(__file__).resolve().parent.parent)))
mods = {}
if (RN / '.git').exists():
    paths = [l for l in subprocess.run(['git', '-C', str(RN), 'ls-tree', '-r', '--name-only', 'origin/main'],
             capture_output=True, text=True).stdout.splitlines() if l.endswith('.lean') and not l.startswith('imports/')]
    for q in paths:
        mods.setdefault(pathlib.Path(q).stem, '')
        mods[pathlib.Path(q).stem] += subprocess.run(['git', '-C', str(RN), 'show', 'origin/main:' + q],
                                                     capture_output=True, text=True).stdout
else:
    for p in RN.rglob('*.lean'):
        if 'imports' in p.relative_to(RN).parts: continue
        mods.setdefault(p.stem, '')
        mods[p.stem] += p.read_text(errors='ignore')

def strip(t):
    return re.sub(r'--[^\n]*', '', re.sub(r'/-.*?-/', '', t, flags=re.S))
sor = {m: len(re.findall(r'\bsorry\b', strip(t))) for m, t in mods.items()}

CLAIM_BEARING = re.compile(r'(manuscript|claims|STATE|PEER_REVIEW|READ_THIS_FIRST)', re.I)
args = sys.argv[1:]
if args:
    targets = [pathlib.Path(a) for a in args]
else:
    targets = [p for p in pathlib.Path('.').rglob('*.tex') if CLAIM_BEARING.search(p.name)]
    targets += [p for p in pathlib.Path('.').rglob('*.md') if CLAIM_BEARING.search(p.name)]
    # imports/ is quarantine: neither gated nor allowed to satisfy a citation (BLK-1724 rule 1).
    targets = [p for p in targets if 'imports' not in p.parts]

err, n = [], 0
for f in targets:
    L = f.read_text(errors='ignore').replace('\\_', '_').replace('\\allowbreak{}', '').splitlines()
    i = 0
    while i < len(L):
        l = L[i]
        if '[S]' in l or '\\tierS' in l:
            i += 1
            continue
        if ('[P]' in l or '\\tierP' in l) and 'newcommand' not in l:
            n += 1
            if 'keyeqbox' in l:
                j, blk = i, []
                while j < len(L) and 'end{keyeqbox}' not in L[j]:
                    blk.append(L[j]); j += 1
                b = '\n'.join(blk)
                if not re.search(r'[A-Z][A-Za-z0-9_]+\.lean', b):
                    err.append(f'{f}:{i+1} [P] with no Lean citation: {l.strip()[:70]}')
                for m in re.findall(r'([A-Z][A-Za-z0-9_]+)\.lean', b):
                    if m not in mods:
                        err.append(f'{f}:{i+1} cites missing {m}.lean')
                    elif sor.get(m, 0):
                        err.append(f'{f}:{i+1} cites {m}.lean with {sor[m]} sorry')
            else:
                for m in re.findall(r'([A-Z][A-Za-z0-9_]+)\.lean', l):
                    if m not in mods:
                        err.append(f'{f}:{i+1} cites missing {m}.lean')
                    elif sor.get(m, 0):
                        err.append(f'{f}:{i+1} cites {m}.lean with {sor[m]} sorry')
        i += 1
print(json.dumps({'files': len(targets), 'P_claims': n, 'errors': len(err), 'detail': err[:20]}, indent=1))
sys.exit(1 if err else 0)
