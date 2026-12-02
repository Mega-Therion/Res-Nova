"""Merge the PREREG_ZN.md stage-1 outputs (z4r_screen.py --exhaustive --nonR at N = 3 and N = 4) into ZN_SCREEN.json
and print the verdict table.
Usage: python3 zn_report.py OUT.json IN1.json [IN2.json ...]"""
import sys, json, collections

def main(out, ins):
    pairs, models = [], {}
    for path in ins:
        d = json.load(open(path))
        for r in d['results']:
            N = r['mod']
            pairs.append({k: r[k] for k in ('pair', 'mod', 'n_valid', 'n_R', 'n_nonR_nonidentity', 'n_checked',
                                            'n_distinct_families', 'n_R_certified', 'certified_R', 'certified_nonR',
                                            'certified_orders', 'cert_fail_reasons', 'generic_diagonal')})
            for mn, e in r['models'].items():
                key = (r['pair'][0], r['pair'][1], int(mn))
                m = models.setdefault(key, {'cicy': key[0], 'sym': key[1], 'model': key[2], 'clean': e['clean'],
                                            'higgs_pair': e['higgs_pair'], 'by_N': {}})
                m['by_N'][str(N)] = {'tally': e['tally'], 'anomaly_consistency': e['anomaly_consistency'],
                                     'pass': e['pass'], 'pass_orders': e['pass_orders']}
    for m in models.values():
        m['PASS'] = any(v['pass'] for v in m['by_N'].values())
    passing = [m for m in models.values() if m['PASS']]
    anom = collections.Counter()
    for m in models.values():
        for v in m['by_N'].values():
            a, b = map(int, v['anomaly_consistency'].split('/')); anom['ok'] += a; anom['all'] += b
    tally = collections.Counter()
    for m in models.values():
        for N, v in m['by_N'].items():
            for kind, t in v['tally'].items():
                for k, c in t.items():
                    # with mu allowed the H^2 state cancels in the character, so its phase (and the top-Yukawa
                    # label) is not determined: report those pairs as 'mu allowed' only (RESULTS_Z4R.md note)
                    if k.startswith('mu_forbidden=False'): k = 'mu allowed'
                    tally[(N, kind, k)] += c
    summary = {'models_in_class': len(models), 'models_pass': len(passing),
               'passing': [(m['cicy'], m['sym'], m['model'], {N: v['pass_orders'] for N, v in m['by_N'].items() if v['pass']})
                           for m in passing],
               'anomaly_universality_on_certified_jumpfree': f"{anom['ok']}/{anom['all']}",
               'certified_mu3_nonidentity': sum(len(p['certified_R']) + len(p['certified_nonR']) for p in pairs if p['mod'] == 3),
               'certified_mu4_order4': sum(1 for p in pairs if p['mod'] == 4 for o in p['certified_orders']['R'] + p['certified_orders']['nonR'] if o[0] == 4)}
    json.dump({'prereg': 'PREREG_ZN.md', 'class': 'diagonal, factor-preserving, commuting with Gamma; phases in mu_3 and mu_4; R and non-R',
               'pairs': pairs, 'models': sorted(models.values(), key=lambda m: (m['cicy'], m['sym'], m['model'])),
               'outcome_tally': {f'{N}|{kind}|{k}': c for (N, kind, k), c in sorted(tally.items())},
               'summary': summary}, open(out, 'w'), indent=1)
    print(json.dumps(summary, indent=1))
    for p in pairs:
        print(f"  mu_{p['mod']} {p['pair']}: valid {p['n_valid']}, R {p['n_R']}, nonR {p['n_nonR_nonidentity']}, "
              f"certified R {len(p['certified_R'])}, nonR {len(p['certified_nonR'])}, orders {p['certified_orders']}")
    for (N, kind, k), c in sorted(tally.items()): print(f'    mu_{N} {kind:5s} {k}: {c}')

if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:])
