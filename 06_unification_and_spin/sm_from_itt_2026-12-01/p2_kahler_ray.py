"""P2 (pre-registered @ a8026eda): zero-slope Kähler locus for the 88 survivors; invariant c = sum t / (sqrt(h11) |t|);
target 1/sqrt2 +/- 1%; selective iff exactly one model (or one CICY) has its WHOLE locus inside the band."""
import json,re,sympy as sp,math,collections
sel=json.load(open('AGLP_SELECTION.json'))['survivors_F1_F6']
T=sp.symbols('t1:6',positive=True)
def polys(s):
    s=re.sub(r'Subscript\["t", (\d)\]',r't\1',s.strip()[1:-1]).replace('^','**')
    parts=[]; depth=0; cur=''
    for ch in s:
        if ch=='{' : depth+=1
        if ch=='}' : depth-=1
        if ch==',' and depth==0: parts.append(cur); cur=''
        else: cur+=ch
    parts.append(cur)
    return [sp.expand(sp.sympify(p,locals={f't{i}':T[i-1] for i in range(1,6)})) for p in parts]
res=[]; cache={}
for r in sel:
    key=r['FITerms']
    if key not in cache:
        P=polys(key); x=sp.symbols('x1:5')
        sub={T[i]:x[i] for i in range(4)}; sub[T[4]]=1
        Q=[sp.expand(p.subs(sub)) for p in P]
        G=sp.groebner(Q,*x,order='lex')
        zero_dim=G.is_zero_dimensional
        sols=[]
        if zero_dim:
            for s in sp.solve_poly_system(list(G),*x) or []:
                v=[complex(sp.N(si,30)) for si in s]
                if all(abs(c.imag)<1e-12 and c.real>1e-12 for c in v):
                    t=[c.real for c in v]+[1.0]
                    cval=sum(t)/(math.sqrt(5)*math.sqrt(sum(a*a for a in t)))
                    sols.append({'t':t,'c':cval})
        cache[key]={'zero_dim':zero_dim,'n_groebner':len(G),'positive_solutions':sols}
    res.append({'num':r['num'],'model':r['model'],**cache[key]})
band=(1/math.sqrt(2)*0.99,1/math.sqrt(2)*1.01)
def inside(e): return e['zero_dim'] and e['positive_solutions'] and all(band[0]<=s['c']<=band[1] for s in e['positive_solutions'])
hits=[e for e in res if inside(e)]
summary={'models':len(res),'distinct_slope_systems':len(cache),
         'zero_dim':sum(e['zero_dim'] for e in res),'positive_dim':sum(not e['zero_dim'] for e in res),
         'with_positive_zero_slope_point':sum(bool(e['positive_solutions']) for e in res),
         'c_values':sorted({round(s['c'],6) for e in res for s in e['positive_solutions']}),
         'band':band,'hits':[(e['num'],e['model']) for e in hits],
         'hit_cicys':sorted({re.findall(r'\d+',e['num'])[0] for e in hits})}
summary['P2_verdict']='SELECTIVE' if (len(hits)==1 or len(summary['hit_cicys'])==1) and hits else ('NO HITS' if not hits else 'NOT SELECTIVE')
print(json.dumps(summary,indent=1)); json.dump({'summary':summary,'models':res},open('P2_KAHLER_RAY.json','w'),indent=1)
