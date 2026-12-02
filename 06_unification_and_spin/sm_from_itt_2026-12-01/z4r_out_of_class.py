"""Which out-of-class symmetries (PREREG_Z4R.md) are even possible for the 88 survivors?
Usage: python3 z4r_out_of_class.py sms202.m
1. Factor permutations: a permutation pi of projective factors with induced polynomial permutation rho must
   preserve the configuration matrix, and V must be invariant (LineSum columns permuted into themselves).
2. Swap-type P1 elements (antidiagonal on a set F of P1 factors where Gamma = diag(-1,1); they commute with Gamma
   projectively but anticommute linearly). They flip p_j's Gamma character by sum_{i in F} q_ij and L_a's
   equivariant twist by sum_{i in F} k_{a,i} (mod 2). Both must vanish, or g cannot act on the Gamma-invariant
   family and on V's equivariant structure."""
import sys, itertools, json, re, collections
from z4r_screen import load
cicys, models = load(sys.argv[1])
sel = json.load(open('AGLP_SELECTION.json'))['survivors_F1_F6']
keys = {(tuple(int(x) for x in re.findall(r'\d+', r['num'])), int(r['model'])) for r in sel}
surv = [m for m in models if ((m['cicy'], m['order'], m['sym']), m['model']) in keys]
res = {'factor_permutations': {}, 'swap_type': {}}
for cyn in sorted({r['cicy'] for r in surv}):
    cy = cicys[cyn]; conf = cy['conf']; dims = cy['dims']; m = len(conf); K = len(conf[0])
    pis = sorted({pi for pi in itertools.permutations(range(m)) if pi != tuple(range(m)) and all(dims[pi[i]] == dims[i] for i in range(m))
                  for rho in itertools.permutations(range(K)) if all(conf[pi[i]][rho[j]] == conf[i][j] for i in range(m) for j in range(K))})
    here = [r for r in surv if r['cicy'] == cyn]
    vinv = [(r['sym'], r['model']) for r in here
            if any(sorted(tuple(r['LineSum'][pi[i]][a] for i in range(m)) for a in range(5)) ==
                   sorted(tuple(r['LineSum'][i][a] for i in range(m)) for a in range(5)) for pi in pis)]
    res['factor_permutations'][cyn] = {'configuration_permutations': len(pis), 'models': len(here), 'V_invariant_models': vinv}
    if cyn == 7487: continue   # Gamma is the Pauli pair; swap-type analysis does not apply
    sw = []
    for r in here:
        g = cy['syms'][r['sym'] - 1]['gens'][0]
        sl = []; s = 0
        for d in dims: sl.append(list(range(s, s + d + 1))); s += d + 1
        p1 = [i for i in range(m) if dims[i] == 1 and g[sl[i][0]][sl[i][0]] != g[sl[i][1]][sl[i][1]]]
        L = [tuple(r['LineSum'][i][a] for i in range(m)) for a in range(5)]
        ok = [F for k in range(1, len(p1) + 1) for F in itertools.combinations(p1, k)
              if all(sum(conf[i][j] for i in F) % 2 == 0 for j in range(K)) and all(sum(L[a][i] for i in F) % 2 == 0 for a in range(5))]
        if ok: sw.append({'sym': r['sym'], 'model': r['model'], 'admissible_F_(0-based_factors)': ok})
    res['swap_type'][cyn] = {'models': len(here), 'models_with_admissible_swaps': len(sw), 'detail': sw}
for k, v in res['factor_permutations'].items():
    print(f"{k}: configuration permutations {v['configuration_permutations']}, V-invariant models {len(v['V_invariant_models'])}/{v['models']}")
for k, v in res['swap_type'].items():
    print(f"{k}: swap-type admissible in {v['models_with_admissible_swaps']}/{v['models']} models")
json.dump(res, open('Z4R_OUT_OF_CLASS.json', 'w'), indent=1, default=list)
