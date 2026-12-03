#!/usr/bin/env python3
"""POST-HOC addendum (not pre-registered): run C rescales ALL 175 distances by 73/67.4.
SPARC's 78 non-Hubble-flow distances (TRGB 45, Cepheids 3, UMa cluster 28, SNe 2) sit on the
distance-ladder zero point, which is the H0~73 scale. Run A is therefore fully on the ladder scale
(consistent anchor: cH0/2pi at H0=73), run B is mixed, and run C is fully on the Planck scale
(assumes the ladder is off by the whole tension). Same harness as run_a0_h0_scale.py."""
import os, sys, glob, json
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); GD = os.path.dirname(HERE)
sys.path.insert(0, GD); sys.path.insert(0, HERE)
import sparc_a0_reextract_std as H

def run_all(k):
    files = sorted(glob.glob(os.path.join(GD, 'sparc_data/*_rotmod.dat'))); assert len(files) == 175
    gal = []
    for f in files:
        p = H.prep(f)
        if p is None: continue
        vobs, verr, r_m, gbar, pri = p
        gal.append((vobs, verr, r_m * k, gbar, pri))
    prof = np.zeros((len(gal), len(H.A0_GRID)))
    for gi, (vobs, verr, r_m, gbar, pri) in enumerate(gal):
        for ai, a0 in enumerate(H.A0_GRID):
            g = H.mu_close(gbar, a0, 'std')
            vp = np.sqrt(np.maximum(g*(H.FD[None,None,:,None]*r_m[None,None,None,:]), 0))/H.KMS
            c2 = np.minimum(((vobs[None,None,None,:]-vp)/verr[None,None,None,:])**2, 1e6).sum(-1)
            prof[gi, ai] = (c2 + pri).min()
    a0 = H.fit(prof); rng = np.random.default_rng(42)
    b = np.array([H.fit(prof[rng.integers(0, len(prof), len(prof))]) for _ in range(500)])
    return dict(a0=float(a0), boot68=[float(x) for x in np.percentile(b, [16, 84])], n=len(gal))

if __name__ == '__main__':
    c, Mpc = 2.99792458e8, 3.0856775814913673e22
    anchor = lambda H0: c*H0*1e3/Mpc/(2*np.pi)
    res = json.load(open(os.path.join(HERE, 'RESULT.json')))
    A = res['run_A_published']; C = run_all(73/67.4)
    out = {
      'note': 'POST-HOC addendum, not pre-registered. Scale-consistent pairs only.',
      'ladder_scale_H0_73': dict(a0=A['a0'], boot68=A['boot68'], anchor=anchor(73), ratio=A['a0']/anchor(73)),
      'mixed_scale_run_B': dict(a0=res['run_B_H0_67p4']['a0'], anchor=anchor(67.4), ratio=res['run_B_H0_67p4']['a0']/anchor(67.4)),
      'planck_scale_run_C_all_rescaled': dict(a0=C['a0'], boot68=C['boot68'], anchor=anchor(67.4), ratio=C['a0']/anchor(67.4)),
    }
    json.dump(out, open(os.path.join(HERE, 'ADDENDUM_SCALE_CONSISTENT.json'), 'w'), indent=2)
    print(json.dumps(out, indent=2))
