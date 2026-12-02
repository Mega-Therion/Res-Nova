# Gates and cross-checks for RESULTS_ZN.md. They read the run outputs from $ZN_SCRATCH.
"""Gate G1 (PREREG_ZN.md): the generalized engine at N=4 reproduces the committed Z4R_SCREEN.json.
* 6770, 6777, 6890: n_valid, n_R and the certified-R lists (exhaustive run N4_small.json, R part).
* 6732: default-mode rerun (REG4_6732_s.json): n_valid, n_R, n_need, n_need_certified = 0, sample stats and
  fail reasons, all identical to the committed physics-first run."""
import os
import json, sys
D = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/'
Z = os.environ['ZN_SCRATCH'] + '/zn/'
com = {tuple(p['pair']): p for p in json.load(open(D + 'Z4R_SCREEN.json'))['pairs']}
new = {}
for f in ['N4_small.json', 'REG4_6732_1.json', 'REG4_6732_2.json']:
    try:
        for r in json.load(open(Z + f))['results']: new[(tuple(r['pair']), f)] = r
    except FileNotFoundError:
        print('missing', f)
ok = True
for (pair, f), r in sorted(new.items()):
    c = com[pair]
    keys = ['n_valid', 'n_R', 'certified_R'] if f == 'N4_small.json' else \
           ['n_valid', 'n_R', 'n_R_certified', 'certified_R', 'cert_fail_reasons']
    bad = [k for k in keys if r[k] != c[k]]
    if f != 'N4_small.json':
        # committed physics-first fields (stored in the per-run JSON, not in the merged pairs list)
        old = json.load(open(Z.replace('/zn/', '/z4r/') + f'PF_6732_{pair[1]}.json'))['results'][0]
        bad += [k for k in ('n_need', 'n_need_certified', 'n_sample', 'n_sample_certified') if r[k] != old[k]]
    ok &= not bad
    print(pair, f, 'MATCH' if not bad else f'MISMATCH {bad}')
print('G1', 'PASS' if ok and len(new) == 10 else f'INCOMPLETE/FAIL ({len(new)} of 10 pairs)')
