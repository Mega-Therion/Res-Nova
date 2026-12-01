"""Check the Wilson-line projection conventions against the database's per-degree equivariant cohomology (GCoh2),
which per-character Euler characteristics cannot test (they are uniform for a free action). For every 5bar sector
(a,b) of every in-class survivor: physical character = raw database character + equivariant twist. Then
h^1 on chi2 must equal the doublet count (L's + H_d) and h^1 on chi3 the d^c count from DownSpec; the Higgs h^2
must sit on chi2."""
import os
import sys, json, re, collections
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import z4r_screen as zs
cicys, models = zs.load(os.environ['ZN_SCRATCH'] + '/aglp_db/sms202.m')
sel = json.load(open('AGLP_SELECTION.json'))['survivors_F1_F6']
keys = {(tuple(int(x) for x in re.findall(r'\d+', r['num'])), int(r['model'])) for r in sel}
surv = [m for m in models if ((m['cicy'], m['order'], m['sym']), m['model']) in keys and m['cicy'] != 7487]
bad = collections.Counter(); n = collections.Counter()
for rec in surv:
    chi3, chi2 = rec['WLine'][0][0] % 2, rec['WLine'][1][0] % 2
    ds = zs.parse_downspec(rec.get('DownSpec_raw'))
    H = tuple(int(x) - 1 for x in re.findall(r'Subscript\["H", (\d), (\d)\]', rec['PhysHiggs'])[0])
    for p, (a, b) in enumerate(zs.PAIRS):
        g = rec['GCoh2'][p]
        if not any(any(row) for row in g): continue
        tw = (zs.eq_twist(rec, a)[0] + zs.eq_twist(rec, b)[0]) % 2
        h1 = {(c + tw) % 2: g[1][c] for c in range(2)}; h2 = {(c + tw) % 2: g[2][c] for c in range(2)}
        nd = ds.get(('5b', (a, b)), 0) + (1 if (a, b) == H else 0)
        # DownSpec lists 5bar multiplets; d^c count in the sector = number of 5bar_{ab} (each 5bar = d^c + L)
        ndc = ds.get(('5b', (a, b)), 0)
        n['sectors'] += 1
        if h1.get(chi2, 0) != nd: bad['doublet h1'] += 1
        if h1.get(chi3, 0) != ndc: bad['triplet h1'] += 1
        if (a, b) == H:
            n['higgs'] += 1
            if h2.get(chi2, 0) != 1 or h2.get(chi3, 0) != 0: bad['higgs h2'] += 1
print('sectors', dict(n), 'mismatches', dict(bad))
