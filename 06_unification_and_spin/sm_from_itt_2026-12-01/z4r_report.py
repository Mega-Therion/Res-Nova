"""Collect the Z4^R screen outputs (z4r_screen.py) into Z4R_SCREEN.json and print the per-model verdict table.
For each certified candidate g, every model on that quotient gets four separate labels:
* family_jump: some quark/lepton component gains extra states at the special locus, so it is not the exact MSSM;
* mu_forbidden (P-b): no H_u bilinear is allowed, i.e. no H^1/H^2 coincidence in the Higgs doublet block;
* anomaly_universal (P-c);
* top_yukawa (P-d).
Usage: python3 z4r_report.py sms202.m OUT.json IN1.json [IN2.json ...]"""
import sys, json, re
import numpy as np
from z4r_screen import load, Geom, model_components, physics_forms, net_masses, eval_counter

def labels(G, C, H, info, Rc):
    n = len(Rc); fam_jump = np.zeros(n, dtype=bool)
    for k in ('Q', 'U', 'Dc'):
        for cf in C[k].values():
            net = net_masses(eval_counter(cf, Rc), n); exp = -sum(cf.values())
            fam_jump |= (np.clip(net, 0, None).sum(1) > 0) | ((-np.clip(net, None, 0)).sum(1) != exp)
    for ab, cf in C['D'].items():
        if ab == H: continue
        net = net_masses(eval_counter(cf, Rc), n); exp = -sum(cf.values())
        fam_jump |= (np.clip(net, 0, None).sum(1) > 0) | ((-np.clip(net, None, 0)).sum(1) != exp)
    net = net_masses(eval_counter(C['D'][H], Rc), n)
    pb = ((-np.clip(net, None, 0)).sum(1) == info['h1_HD']) & (np.clip(net, 0, None).sum(1) == info['h2_HD'])
    h2ph = np.argmax(np.clip(net, 0, None), axis=1)
    omf, Fc = physics_forms(G, C, H); pc = (Rc @ Fc) % 4 == 0
    a, b = H; pd = np.zeros(n, dtype=bool)
    for x, y in ((a, b), (b, a)):
        if x in C['Q'] and y in C['U']:
            Qs = -np.clip(net_masses(eval_counter(C['Q'][x], Rc), n), None, 0)
            Us = -np.clip(net_masses(eval_counter(C['U'][y], Rc), n), None, 0)
            for q in range(4):
                for t in range(4):
                    pd |= (Qs[:, q] > 0) & (Us[:, t] > 0) & (((q + t - h2ph) % 4) == 0)
    return fam_jump, pb, pc, pd

def main(db, out, ins):
    cicys, models = load(db)
    merged = {'prereg': 'PREREG_Z4R.md', 'class': 'diagonal mu_4 automorphisms, factor-preserving, commuting with Gamma',
              'pairs': [], 'models': []}
    for path in ins:
        for r in json.load(open(path))['results']:
            cy, sy = r['pair']; G = Geom(cicys[cy], cicys[cy]['syms'][sy - 1])
            Rc = np.array(r['certified_R'], dtype=np.int64).reshape(-1, G.nU)
            merged['pairs'].append({k: r[k] for k in ('pair', 'n_valid', 'n_R', 'n_R_certified', 'certified_R',
                                                      'cert_fail_reasons', 'generic_diagonal', 'generic_diagonal_R')})
            for mnum in r['models']:
                rec = [m for m in models if (m['cicy'], m['sym'], m['model']) == (cy, sy, int(mnum))][0]
                C, H, info = model_components(G, rec)
                row = {'cicy': cy, 'sym': sy, 'model': int(mnum), 'higgs_pair': [H[0] + 1, H[1] + 1],
                       'rank_symbolic': bool(rec.get('rank_symbolic')), 'candidates': []}
                if len(Rc):
                    fj, pb, pc, pd = labels(G, C, H, info, Rc)
                    for i in range(len(Rc)):
                        row['candidates'].append({'u': [int(x) for x in Rc[i]], 'family_jump': bool(fj[i]),
                            'mu_forbidden': bool(pb[i]), 'anomaly_universal': bool(pc[i]), 'top_yukawa': bool(pd[i]),
                            'PASS': bool(~fj[i] & pb[i] & pc[i] & pd[i])})
                row['PASS'] = any(c['PASS'] for c in row['candidates'])
                merged['models'].append(row)
    json.dump(merged, open(out, 'w'), indent=1)
    npass = sum(m['PASS'] for m in merged['models'])
    print(f"models screened: {len(merged['models'])}; PASS: {npass}")
    for p in merged['pairs']:
        print(f"  {p['pair']}: valid {p['n_valid']}, R {p['n_R']}, certified R {p['n_R_certified']}, "
              f"generic diagonal (incl. identity and Gamma) {len(p['generic_diagonal'])}, generic R {len(p['generic_diagonal_R'])}")
    # dichotomy statistics over jump-free certified candidates
    tally = {}
    for m in merged['models']:
        for c in m['candidates']:
            if c['family_jump']: key = 'family jump'
            else: key = f"mu_forbidden={c['mu_forbidden']} top_yukawa={c['top_yukawa']} anomaly={c['anomaly_universal']}"
            tally[key] = tally.get(key, 0) + 1
    for k, v in sorted(tally.items()): print('   ', k, v)
    return merged

if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2], sys.argv[3:])
