import re, numpy as np, json
from scipy.interpolate import interp1d
from scipy.optimize import minimize
rows=[]
for ln in open('MassModels_Lelli2016c.mrt'):
    if re.match(r'^[A-Za-z]',ln):
        p=ln.split()
        if len(p)>=8:
            try: rows.append((p[0],)+tuple(map(float,p[1:8])))
            except: pass
gals=sorted(set(r[0] for r in rows))
cal=set(gals[::2]); hold=set(gals[1::2])
def subset(s):
    sel=[r for r in rows if r[0] in s]
    R=np.array([r[2] for r in sel]); V=np.array([r[3] for r in sel]); eV=np.array([r[4] for r in sel])
    Vg=np.array([r[5] for r in sel]); Vd=np.array([r[6] for r in sel]); Vb=np.array([r[7] for r in sel])
    gid=np.array([gals.index(r[0]) for r in sel])
    return R,V,eV,Vg,Vd,Vb,gid
KPC=3.085677581e19
mu=np.concatenate(([1e-9],np.linspace(1e-6,1-1e-7,20000)))
def x_of_mu(p,k):
    integ=1.0/(1-mu**p)**k
    return np.concatenate(([0],np.cumsum((integ[1:]+integ[:-1])/2*np.diff(mu))))
def build(p,k):
    x=x_of_mu(p,k); y=x*mu
    return interp1d(np.log10(y),np.log10(x),fill_value='extrapolate')
def negll(theta,interp,data):
    la,yd,yb,ls=theta; a0=np.exp(la); sint=np.exp(ls)
    R,V,eV,Vg,Vd,Vb,gid=data
    gobs=V**2/R*1e6/KPC; eg=2*V*eV/R*1e6/KPC
    gbar=(np.abs(Vg)*Vg+yd*np.abs(Vd)*Vd+yb*np.abs(Vb)*Vb)/R*1e6/KPC
    m=gbar>0
    gobs,eg,gbar,gid=gobs[m],eg[m],gbar[m],gid[m]
    pred=10**interp(np.log10(np.clip(gbar/a0,1e-10,1e10)))*a0
    var=eg**2+(sint*gobs)**2
    # galaxy-level weighting: each galaxy contributes equal total weight
    w=1.0/np.bincount(gid)[gid]
    ll=np.sum(w*((gobs-pred)**2/var+np.log(var)))
    # log-normal-ish priors on ML
    ll+=((yd-0.5)/0.125)**2+((yb-0.7)/0.175)**2
    return ll
cal_d=subset(cal); hold_d=subset(hold)
grid=[(p,k) for p in (1.0,1.5,2.0,2.5,3.0) for k in (1.0,1.25,1.5,1.75,2.0)]
res={}
for p,k in grid:
    interp=build(p,k)
    best=None
    for la0 in np.log([0.9e-10,1.2e-10,1.6e-10]):
        r=minimize(negll,[la0,0.5,0.7,np.log(0.15)],args=(interp,cal_d),method='Nelder-Mead',
                   options={'maxiter':600,'xatol':1e-3,'fatol':1e-1})
        if best is None or r.fun<best.fun: best=r
    nll_hold=negll(best.x,interp,hold_d)
    res[(p,k)]={'cal_nll':best.fun,'hold_nll':nll_hold,'a0':float(np.exp(best.x[0])),
                'Yd':float(best.x[1]),'Yb':float(best.x[2]),'sint':float(np.exp(best.x[3]))}
    print(f"p={p} k={k}: cal={best.fun:.1f} HOLD={nll_hold:.1f} a0={np.exp(best.x[0]):.2e} Yd={best.x[1]:.2f} Yb={best.x[2]:.2f} sint={np.exp(best.x[3]):.3f}",flush=True)
best=min(res,key=lambda t:res[t]['hold_nll'])
print("\nBEST(holdout):",best,res[best])
print("mu_std (2,1.5) hold:",res[(2.0,1.5)]['hold_nll'],"dNLL=",res[(2.0,1.5)]['hold_nll']-res[best]['hold_nll'])
for t in sorted(res,key=lambda t:res[t]['hold_nll'])[:5]: print(" top:",t,res[t]['hold_nll'])
json.dump({f"{p}_{k}":v for (p,k),v in res.items()},open('pk_prereg.json','w'),indent=0)
