"""P2 numeric cross-check (pre-registered @ a8026eda). Solve kappa_a(t)=0 on t>0 via t=exp(u), many starts;
local dimension from Jacobian rank of the 5 slope functions restricted to the projective tangent space."""
import json,re,math,warnings,numpy as np,sympy as sp
warnings.filterwarnings('ignore')
from scipy.optimize import least_squares
sel=json.load(open('AGLP_SELECTION.json'))['survivors_F1_F6']
T=sp.symbols('t1:6')
def polys(s):
    s=re.sub(r'Subscript\["t", (\d)\]',r't\1',s.strip()[1:-1]).replace('^','**'); parts=[];depth=0;cur=''
    for ch in s:
        if ch=='{':depth+=1
        if ch=='}':depth-=1
        if ch==',' and depth==0: parts.append(cur);cur=''
        else: cur+=ch
    parts.append(cur); return [sp.sympify(p,locals={f't{i}':T[i-1] for i in range(1,6)}) for p in parts]
rng=np.random.default_rng(7); band=(0.99/math.sqrt(2),1.01/math.sqrt(2)); cache={}; res=[]
for r in sel:
    key=r['FITerms']
    if key not in cache:
        P=polys(key); f=sp.lambdify(T,P,'numpy'); J=sp.lambdify(T,[[sp.diff(p,t) for t in T] for p in P],'numpy')
        def F(u):
            u=np.clip(u-u.max(),-60,0); t=np.exp(u); t=t/np.linalg.norm(t); return np.array(f(*t),float)
        sols=[]
        for _ in range(400):
            u0=rng.normal(0,1.5,5)
            try: s=least_squares(F,u0,xtol=1e-15,ftol=1e-15,gtol=1e-15,max_nfev=4000)
            except Exception: continue
            if np.linalg.norm(s.fun)<1e-11:
                t=np.exp(np.clip(s.x-s.x.max(),-60,0)); t=t/np.linalg.norm(t)
                if t.min()/t.max()<1e-6: continue
                if not any(np.linalg.norm(t-q)<1e-6 for q in sols): sols.append(t)
        out=[]
        for t in sols:
            Jm=np.array(J(*t),float); Pt=np.eye(5)-np.outer(t,t)   # projective tangent
            rank=np.linalg.matrix_rank(Jm@Pt,tol=1e-8)
            out.append({'t':(t/t[-1]).tolist(),'c':float(t.sum()/(math.sqrt(5)*np.linalg.norm(t))),'jac_rank':int(rank),'local_dim':int(4-rank)})
        cache[key]=out
    res.append({'num':r['num'],'model':r['model'],'solutions':cache[key]})
def inside(e):
    s=e['solutions']; return bool(s) and all(x['local_dim']==0 for x in s) and all(band[0]<=x['c']<=band[1] for x in s)
hits=[e for e in res if inside(e)]
cs=[x['c'] for e in res for x in e['solutions']]
summary={'models':len(res),'distinct_slope_systems':len(cache),'models_with_positive_zero_slope_point':sum(bool(e['solutions']) for e in res),
 'local_dims_seen':sorted({x['local_dim'] for e in res for x in e['solutions']}),
 'c_min':min(cs) if cs else None,'c_max':max(cs) if cs else None,'band':band,
 'hits':[(e['num'],e['model']) for e in hits],'hit_cicys':sorted({re.findall(r'\d+',e['num'])[0] for e in hits})}
summary['P2_verdict']='SELECTIVE' if hits and (len(hits)==1 or len(summary['hit_cicys'])==1) else ('NO HITS' if not hits else 'NOT SELECTIVE')
print(json.dumps(summary,indent=1)); json.dump({'summary':summary,'models':res},open('P2_KAHLER_RAY_NUMERIC.json','w'),indent=1)
