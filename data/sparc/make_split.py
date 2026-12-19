#!/usr/bin/env python3
"""Preregistered SPARC galaxy-level split for the a0(z) Arm-2 control (protocol v5, BLK-3424).
Deterministic: strata = Q x M*-tercile (L[3.6] as M* proxy, fixed M/L); within each stratum
sort by name, shuffle with Random(f"3424:{stratum_index}"), first half -> calibration.
Odd-sized strata give the extra galaxy to calibration. Galaxies without a Table1 row
form an unstratified stratum handled identically. Re-running reproduces subset.csv exactly.
"""
import os, json, hashlib, random, csv

SEED = 3424
T1 = '02_galaxy_dynamics/sparc_catalogue/SPARC_Lelli2016c.mrt'
ROT = '02_galaxy_dynamics/sparc_data'

info = {}
for ln in open(T1).read().splitlines()[102:]:
    t = ln.split()
    if len(t) >= 18:
        try: info[t[0]] = (float(t[7]), int(t[17]))
        except ValueError: pass

gals = sorted(set(info) | {f[:-11] for f in os.listdir(ROT) if f.endswith('_rotmod.dat')})
Ls = sorted(info[g][0] for g in gals if g in info)
t1, t2 = Ls[len(Ls)//3], Ls[2*len(Ls)//3]

def stratum(g):
    if g not in info: return (-1, -1)  # no Table1 row: unstratified
    L, Q = info[g]
    return (Q, 0 if L < t1 else (1 if L < t2 else 2))

strata = {}
for g in gals: strata.setdefault(stratum(g), []).append(g)

cal, hold = [], []
for i, k in enumerate(sorted(strata)):
    s = sorted(strata[k]); random.Random(f"{SEED}:{i}").shuffle(s)
    h = (len(s) + 1) // 2
    cal += s[:h]; hold += s[h:]

cal, hold = set(cal), set(hold)
assert not cal & hold and len(cal | hold) == len(gals)

def mstar_bin(g):
    if g not in info: return -1
    L = info[g][0]
    return 0 if L < t1 else (1 if L < t2 else 2)

with open('data/sparc/subset.csv', 'w', newline='') as f:
    w = csv.writer(f)
    w.writerow(['galaxy', 'stratum_Q', 'stratum_Mstar_bin', 'L36_e9solLum', 'assignment'])
    for g in gals:
        L, Q = info.get(g, ('', ''))
        w.writerow([g, Q if Q != '' else '', mstar_bin(g) if g in info else '', L,
                    'calibration' if g in cal else 'control'])

sha = hashlib.sha256(open('data/sparc/subset.csv','rb').read()).hexdigest()
print(f"{len(gals)} galaxies: {len(cal)} calibration / {len(hold)} control")
print("subset.csv sha256:", sha)
