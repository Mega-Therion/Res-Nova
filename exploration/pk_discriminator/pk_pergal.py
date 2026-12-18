import re, numpy as np, json
from scipy.interpolate import interp1d
from scipy.optimize import minimize_scalar
rows=[]
for ln in open('MassModels_Lelli2016c.mrt'):
    if re.match(r'^[A-Za-z]',ln):
        p=ln.split()
        if len(p)>=8:
            try: rows.append((p[0],)+tuple(map(float,p[1:8])))
            except: pass
gals=sorted(set(r[0] for r in rows))
KPC=3.085677581e19; YD,YB=0.5,0.7
mu=np.concatenate(([1e-9],np.linspace(1e-6,1-1e-7,20000)))
def build(p,k):
    integ=1.0/(1-mu**p)**k
    x=np.concatenate(([0],np.cumsum((integ[1:]+integ[:-1])/2*np.diff(mu))))
    return interp1d(np.log10(x*mu),np.log10(x),fill_value='extrapolate')
cells=[(p,k) for p in (1.0,1.5,2.0,2.5,3.0) for k in (1.0,1.25,1.5,1.75,2.0)]
interps={c:build(*c) for c in cells}
votes={c:0 for c in cells}; tally={}
for g in gals:
    sel=[r for r in rows if r[0]==g]
    if len(sel)<5: continue
    R=np.array([r[2] for r in sel]); V=np.array([r[3] for r in sel]); eV=np.array([r[4] for r in sel])
    Vg=np.array([r[5] for r in sel]); Vd=np.array([r[6] for r in sel]); Vb=np.array([r[7] for r in sel])
    gobs=V**2/R*1e6/KPC; eg=2*V*eV/R*1e6/KPC
    gbar=(np.abs(Vg)*Vg+YD*np.abs(Vd)*Vd+YB*np.abs(Vb)*Vb)/R*1e6/KPC
    m=gbar>0
    if m.sum()<5: continue
    gobs,eg,gbar=gobs[m],eg[m],gbar[m]
    scores={}
    for c,interp in interps.items():
        # with free intrinsic scatter per galaxy: fit sigma_int too => profile over a0 with analytic sigma? 
        # simpler: chi2 with free a0 only, then ALSO with saturating errors? Do chi2(a0) min + report both
        def chi2(la):
            a0=np.exp(la)
            pred=10**interp(np.log10(np.clip(gbar/a0,1e-10,1e10)))*a0
            return np.sum(((gobs-pred)/eg)**2)
        r=minimize_scalar(chi2,bounds=(np.log(0.3e-10),np.log(4e-10)),method='bounded')
        scores[c]=r.fun
    best=min(scores,key=scores.get)
    votes[best]+=1; tally[g]=best
n=sum(votes.values())
print("galaxies scored:",n)
for c in sorted(votes,key=lambda c:-votes[c]):
    print(f"{c}: {votes[c]} ({100*votes[c]/n:.0f}%)")
print("mu_std (2,1.5) votes:",votes[(2.0,1.5)])
json.dump({f"{p}_{k}":v for (p,k),v in votes.items()},open('pk_pergal_votes.json','w'))
json.dump({g:f"{c[0]}_{c[1]}" for g,c in tally.items()},open('pk_pergal_tally.json','w'),indent=0)
