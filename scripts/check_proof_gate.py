import re, sys, json, subprocess, pathlib, os
R = os.environ.get('RES_NOVA', '/tmp/res-nova')
def git(*a):
    return subprocess.run(['git', '-C', R] + list(a), capture_output=True, text=True).stdout
REF = os.environ.get('PROOF_GATE_REF', 'HEAD')  # PR merge commit includes base plus proposed changes.
paths = [l for l in git('ls-tree', '-r', '--name-only', REF).splitlines() if l]
mods = {}
for p in paths:
    if p.endswith('.lean') and not p.startswith('imports/'):  # quarantine never satisfies a citation
        stem = pathlib.Path(p).stem
        mods.setdefault(stem, '')
        mods[stem] += git('show', REF + ':' + p)
def strip_comments(t):
    t = re.sub(r'/-.*?-/', '', t, flags=re.S)
    return re.sub(r'--[^\n]*', '', t)
thms = {m: set(re.findall(r"^(?:theorem|lemma|def|abbrev|structure|instance)\s+([A-Za-z0-9_']+)", t, re.M)) for m, t in mods.items()}
# Two-tier rule (RY 2026-11-27): a definition counts as support, but a [P] resting
# ONLY on a definition is flagged for human review, never passed silently as proved.
KINDS = {m: {} for m in mods}
for m, t in mods.items():
    for kind, name in re.findall(r"^(theorem|lemma|def|abbrev|structure|instance)\s+([A-Za-z0-9_']+)", t, re.M):
        KINDS[m].setdefault(name, set()).add(kind)
PROOF_KINDS = ('theorem', 'lemma')
sorries = {m: len(re.findall(r'\bsorry\b', strip_comments(t))) for m, t in mods.items()}
docs = [p for p in paths if p.endswith('.md') and not any(x in p for x in ('node_modules/', 'research-hub/client/', 'legacy/', 'notes/', 'drafts/', 'seeds/', 'scratch/', 'ideas/', 'imports/'))]
errs, checked, phantom = [], 0, False
supported, defonly = 0, []
for p in docs:
    txt = git('show', REF + ':' + p)
    for i, line in enumerate(txt.splitlines(), 1):
        if 'phantom' in line.lower():
            phantom = True
        if not line.strip():
            phantom = False
        if phantom:
            continue
        if '[S]' in line:
            continue
        if '[P]' not in line:
            continue
        if any(w in line for w in ('Phantom','phantom','missing','Missing','Nowhere','Duplicate','Duplicates','Conflates','retired','planned')):
            continue
        checked += 1
        sorry_mods = []
        for m in re.findall(r'\b([A-Z][A-Za-z0-9_]+)\.lean\b', line):
            if m not in mods:
                errs.append(f'{p}:{i} cites missing {m}.lean')
            elif sorries.get(m, 0):
                errs.append(f'{p}:{i} cites {m}.lean with {sorries[m]} sorry')
                sorry_mods.append(m)
        cited = []
        for mod, th in re.findall(r'\b([A-Z][A-Za-z0-9_]+)\.([a-z][A-Za-z0-9_\']*)\b', line):
            if th in ('lean', 'md', 'json', 'tex', 'py'):
                continue
            if mod in thms and th not in thms[mod]:
                errs.append(f'{p}:{i} cites {mod}.{th} not found in kernel source')
            elif mod in thms and th in thms[mod]:
                cited.append((mod, th))
        if cited:
            # A declaration-level citation reaches a sorry module just as surely as a
            # module-level one, so the sorry check must not depend on '.lean' appearing.
            for mod in sorted({m for m, _ in cited if sorries.get(m, 0) and m not in sorry_mods}):
                errs.append(f'{p}:{i} cites {mod}.lean with {sorries[mod]} sorry')
                sorry_mods.append(mod)
            if sorry_mods:
                pass  # ERROR already recorded; never counted as support
            elif any(KINDS[mod].get(th, set()) & set(PROOF_KINDS) for mod, th in cited):
                supported += 1
            else:
                defonly.append(f'{p}:{i} rests only on definition(s): ' + ', '.join(f'{m}.{t}' for m, t in cited[:4]))
print(json.dumps({'lean_modules': len(mods), 'docs_scanned': len(docs), 'checked_P_lines': checked,
                  'supported_P_lines': supported, 'definition_only': len(defonly),
                  'errors': len(errs), 'detail': errs[:30], 'definition_only_detail': defonly[:30]}, indent=1))
STRICT = '--strict' in sys.argv[1:]
sys.exit(1 if errs or (STRICT and defonly) else 0)
