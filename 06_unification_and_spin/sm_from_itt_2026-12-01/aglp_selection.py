"""Selection scan over the Anderson-Gray-Lukas-Palti heterotic line-bundle standard-model database
(sms202.m, www-thphys.physics.ox.ac.uk/projects/CalabiYau/linebundlemodels; arXiv:1106.4804, 1202.1757).
Filters are fixed BEFORE looking at survivors (pre-registered in RESULTS.md). Input: aglp_models.json from parse_aglp.py."""
import json,re,sys,collections
rows=json.load(open(sys.argv[1]))
ints=lambda s:[int(x) for x in re.findall(r'-?\d+',s or '')]
F=[('F1 IsSM',lambda r:r['IsSM']=='True'),
   ('F2 no massless extra U(1)',lambda r:r['MasslessU1']=='0'),
   ('F3 exactly one Higgs pair',lambda r:r['HPairs']=='1'),
   ('F4 perturbative top Yukawa (rank Yu>=1)',lambda r:max(ints(r['YuRank']) or [0])>=1),
   ('F5 dim-4 proton operators absent',lambda r:'False' not in (r['Dim4ProtonQ'] or 'False')),
   ('F6 dim-5 proton operators absent',lambda r:'False' not in (r['Dim5ProtonQ'] or 'False')),
   ('F7 perturbative mu-term forbidden',lambda r:ints(r['MuTerm'])==[0])]
alive=[r for r in rows]; log=[('start',len(alive))]; f1to6=None
for name,f in F:
    alive=[r for r in alive if f(r)]; log.append((name,len(alive)))
    if name.startswith('F6'): f1to6=list(alive)
for n,c in log: print(f"{c:5d}  {n}")
print('survivors:',[ (r['num'],r['model'],r['YuRank'],r['YdRank']) for r in alive][:20])
json.dump({'funnel':log,'survivors_F1_F6':f1to6,'survivors':alive},open('AGLP_SELECTION.json','w'),indent=1)
