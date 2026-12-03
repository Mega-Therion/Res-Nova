#!/usr/bin/env python3
"""Pre-registered in PREREG.md (this folder). Reuses sparc_a0_reextract_std harness unchanged."""
import sys, os, glob, json
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); GD = os.path.dirname(HERE)
sys.path.insert(0, GD)
import sparc_a0_reextract_std as H

def methods():
    m = {}
    for ln in open(os.path.join(GD, 'sparc_catalogue/SPARC_Lelli2016c.mrt')):
        p = ln.split()
        if len(p) > 17:
            try: m[p[0]] = int(p[4])
            except ValueError: pass
    return m

def run(k_hf):
    meth = methods(); files = sorted(glob.glob(os.path.join(GD, 'sparc_data/*_rotmod.dat')))
    assert len(files) == 175
    gal, nhf = [], 0
    for f in files:
        name = os.path.basename(f).replace('_rotmod.dat', '')
        p = H.prep(f)
        if p is None: continue
        vobs, verr, r_m, gbar, pri = p
        if meth.get(name) == 1:
            r_m = r_m * k_hf; nhf += 1          # gbar invariant (V_bar^2 and R both scale by k)
        gal.append((vobs, verr, r_m, gbar, pri))
    prof = np.zeros((len(gal), len(H.A0_GRID)))
    for gi, (vobs, verr, r_m, gbar, pri) in enumerate(gal):
        for ai, a0 in enumerate(H.A0_GRID):
            g = H.mu_close(gbar, a0, 'std')
            vp = np.sqrt(np.maximum(g*(H.FD[None,None,:,None]*r_m[None,None,None,:]), 0))/H.KMS
            c2 = np.minimum(((vobs[None,None,None,:]-vp)/verr[None,None,None,:])**2, 1e6).sum(-1)
            prof[gi, ai] = (c2 + pri).min()
    a0 = H.fit(prof); rng = np.random.default_rng(42)
    b = np.array([H.fit(prof[rng.integers(0, len(prof), len(prof))]) for _ in range(500)])
    return dict(a0=float(a0), boot68=[float(x) for x in np.percentile(b, [16, 84])], n_hubble_flow=nhf, n=len(gal))

if __name__ == '__main__':
    anchor = 1.0422e-10
    A = run(1.0); B = run(73/67.4)
    for r in (A, B): r['ratio_to_anchor'] = r['a0']/anchor
    gA, gB = abs(A['ratio_to_anchor']-1), abs(B['ratio_to_anchor']-1)
    verdict = 'SUPPORTS' if (gB <= 0.05 and gB < gA/2) else ('NO' if gB > 0.75*gA else 'PARTIAL')
    out = dict(run_A_published=A, run_B_H0_67p4=B, anchor=anchor, verdict=verdict)
    json.dump(out, open(os.path.join(HERE, 'RESULT.json'), 'w'), indent=2); print(json.dumps(out, indent=2))
