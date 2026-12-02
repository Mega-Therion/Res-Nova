"""P3 (pre-registered @ a8026eda): survivors with |Gamma|=2, 3 families, h11(cover)=4."""
import re,json,sys,collections
src=open(sys.argv[1]).read()
cic=src[src.index('cicys='):src.index('linemodels=')]
h11={int(m.group(1)):int(m.group(2)) for m in re.finditer(r'Num -> (\d+), NumPs -> \d+,\s*NumPol -> \d+,\s*Eta -> -?\d+,\s*H11 -> (\d+)',cic)}
sel=json.load(open('AGLP_SELECTION.json'))['survivors_F1_F6']
ints=lambda s:[int(x) for x in re.findall(r'-?\d+',s)]
rows=[(ints(r['num'])[0],ints(r['num'])[1],h11.get(ints(r['num'])[0])) for r in sel]
tab=collections.Counter(rows)
hits=[r for r in rows if r[1]==2 and r[2]==4]
out={'survivors_by_(cicy,order,h11)':{f"{k}":v for k,v in tab.items()},'P3_hits':len(hits),
     'P3_hit_cicys':sorted(set(h[0] for h in hits)),'P3_verdict':('SELECTIVE' if len(set(h[0] for h in hits))==1 else ('NO HITS' if not hits else 'NOT SELECTIVE'))}
print(json.dumps(out,indent=1)); json.dump(out,open('P3_ESSENCE.json','w'),indent=1)
