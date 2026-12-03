#!/usr/bin/env python3
"""Bundle I: the singlet vacuum near L1+...+L5 on the L4/L5 wall-crossing curve, and where mu can come from.

Input: the singlet species, state counts and g-phases printed by bundle1_singlets.py
(zn_validation/bundle1_singlets_output.txt, sha256 prefix 46c2ef3650ed3640). Pure combinatorics on those
U(1) charges; no new geometry is computed here. Conventions follow that script: S_ab carries charge
q_b = +1, q_a = -1 (S54 alone is D-flat where slope(L4) > 0 > slope(L5), as printed there).

Checks:
 L1  every U(1)-neutral singlet monomial contains S45 (node 5 has a single incoming edge, S45) and contains
     S54 or S24*S52.                                                       -> mu = 0 to all perturbative orders when S45 = 0
 L2  on the family {S45, S54 on; all else off}: no neutral monomial is linear in any other field, so
     F_X = 0 identically for X outside {S45, S54}, to all perturbative orders
 L3  neutral monomials in S45, S54 alone have equal numbers of each, so W on the family is a function of
     u_i = S45*S54^i; the degree-2 term is a mass term, absent for massless fields; the first possible
     obstruction is quartic, W4 = S45^2 Q(S54, S54)
 L4  g-invariance makes Q block-diagonal: the S54 states that dress the top (Q4 u4 H_u) and those that pair
     with S45 to make mu are different blocks, sizes 2 and 3, in both lifts g1 and g2
 L5  D-terms on the slope(L1)=slope(L2)=slope(L3)=0 curve allow S45 and S54 together everywhere on it:
     |S54|^2 - |S45|^2 + |S24|^2 = k slope(L4), |S24| = |S52|, S51 = S43 = S53 = 0
"""
import itertools, collections, json, sys
import sympy as sp

SPECIES = {  # (a, b): state count, from bundle1_singlets_output.txt (identical counts in g1 and g2)
    (5, 1): 2, (2, 4): 3, (5, 2): 6, (4, 3): 4, (5, 3): 2, (4, 5): 1, (5, 4): 5}
PHASES = {   # g-phase multiplicities (0 = '+', 2 = '-') of S45 and S54, per lift
    'g1': {(4, 5): {0: 1}, (5, 4): {0: 2, 2: 3}},
    'g2': {(4, 5): {2: 1}, (5, 4): {0: 3, 2: 2}}}
MU_PAIR = {'g1': ((4, 5), 0, (5, 4), 2), 'g2': ((4, 5), 2, (5, 4), 0)}       # g-allowed S45*S54 state choices for mu
TOP_S54 = {'g1': 0, 'g2': 2}                                               # S54 phase that dresses Q4 u4 H_u

def charge(s):
    a, b = s; q = [0] * 5; q[b - 1] += 1; q[a - 1] -= 1; return tuple(q)

names = sorted(SPECIES)
results, ok_all = [], True
def check(tag, ok, detail=''):
    global ok_all
    ok_all &= bool(ok); results.append({'check': tag, 'pass': bool(ok), 'detail': detail})
    print(f"[{'PASS' if ok else 'FAIL'}] {tag} {detail}")

def neutral_monomials(maxdeg):
    out = []
    for deg in range(1, maxdeg + 1):
        for combo in itertools.combinations_with_replacement(names, deg):
            tot = [0] * 5
            for s in combo:
                for i, x in enumerate(charge(s)): tot[i] += x
            if not any(tot): out.append(collections.Counter(combo))
    return out

MAXDEG = 8
mons = neutral_monomials(MAXDEG)
S45, S54, S24, S52 = (4, 5), (5, 4), (2, 4), (5, 2)

# L1
bad = [m for m in mons if m[S45] == 0 or not (m[S54] > 0 or (m[S24] > 0 and m[S52] > 0))]
check('L1 every neutral monomial (deg <= %d) contains S45 and (S54 or S24*S52)' % MAXDEG, not bad,
      f'{len(mons)} neutral monomials (species level)')
incoming5 = [s for s in names if s[1] == 5]
check('L1 structural reason: the only species charged +1 under U(1)_5 is S45',
      incoming5 == [S45], f'species with q_5 = +1: {incoming5}')

# L2
family = {S45, S54}
lin = [m for m in mons if sum(c for s, c in m.items() if s not in family) == 1]
check('L2 no neutral monomial is linear in a field outside {S45, S54}', not lin,
      f'{len(lin)} offending monomials')

# L3
fam = [m for m in mons if set(m) <= family]
check('L3 family monomials are (S45*S54)^n', all(m[S45] == m[S54] for m in fam),
      f'degrees present: {sorted({sum(m.values()) for m in fam})}')

# L4
blocks = {}
for g, ph in PHASES.items():
    p45 = next(iter(ph[S45]))
    allowed = sorted({(x, y) for x in ph[S54] for y in ph[S54] if (2 * p45 + x + y) % 4 == 0})
    sizes = {x: ph[S54][x] for x in ph[S54]}
    mu_ph, top_ph = MU_PAIR[g][3], TOP_S54[g]
    blocks[g] = {'allowed_pairs': allowed, 'mu_block_dim': sizes[mu_ph], 'top_block_dim': sizes[top_ph]}
    check(f'L4 {g}: Q pairs only equal-phase S54 states (block-diagonal)', all(x == y for x, y in allowed),
          f'allowed phase pairs {allowed}; mu block dim {sizes[mu_ph]}, top block dim {sizes[top_ph]}, distinct {mu_ph != top_ph}')

# L5
v = {s: sp.symbols(f'n{s[0]}{s[1]}', nonnegative=True) for s in names}           # n = |S|^2
k, mu4 = sp.symbols('k slope4', real=True)
slopes = [0, 0, 0, mu4, -mu4]
D = [sum(charge(s)[a] * v[s] for s in names) - k * slopes[a] for a in range(5)]
sol = sp.solve([D[0], D[1], D[2], D[3]], [v[(5, 1)], v[S52], v[(5, 3)], v[S54]], dict=True)
d5_dependent = sp.simplify(sum(D)) == 0
s0 = sol[0] if sol else {}
fam_rel = sp.simplify(s0.get(v[S54], sp.nan) - (v[S45] - v[S24] + v[(4, 3)] + k * mu4)) if s0 else None
check('L5 D-terms: D_5 dependent (sum of charges and slopes vanishes)', d5_dependent)
check('L5 D-flat family |S54|^2 = |S45|^2 - |S24|^2 + |S43|^2 + k slope(L4), with S43 = S53 = S51 = 0 forced by D_1, D_3',
      bool(s0) and fam_rel == 0 and sp.simplify(s0[v[(5, 1)]]) == 0 and sp.simplify(s0[v[(5, 3)]] + v[(4, 3)]) == 0,
      f'solution {s0}')

out = {'input_sha256_prefix': '46c2ef3650ed3640', 'max_degree': MAXDEG, 'n_neutral_monomials': len(mons),
       'blocks': blocks, 'checks': results, 'all_pass': ok_all}
json.dump(out, open('BUNDLE1_VACUUM_LADDER.json', 'w'), indent=2, default=str)
print('ALL PASS' if ok_all else 'SOME FAILED'); sys.exit(0 if ok_all else 1)
