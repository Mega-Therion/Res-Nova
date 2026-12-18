import re, numpy as np
from scipy.interpolate import interp1d
rows=[]
for ln in open('MassModels_Lelli2016c.mrt'):
    if re.match(r'^[A-Za-z]',ln):
        p=ln.split()
        if len(p)>=8:
            try: rows.append((p[0],)+tuple(map(float,p[1:8])))
            except: pass
R=np.array([r[2] for r in rows]); V=np.array([r[3] for r in rows]); eV=np.array([r[4] for r in rows])
Vg=np.array([r[5] for r in rows]); Vd=np.array([r[6] for r in rows]); Vb=np.array([r[7] for r in rows])
KPC=3.085677581e19; YD,YB=0.5,0.7
g_obs=V**2/R*1e6/KPC; e_g=2*V*eV/R*1e6/KPC
g_bar=(np.abs(Vg)*Vg + YD*np.abs(Vd)*Vd + YB*np.abs(Vb)*Vb)/R*1e6/KPC
m=(g_bar>0)&(g_obs>0)&(e_g>0)
g_obs,g_bar,e_g=g_obs[m],g_bar[m],e_g[m]
print("points:",len(g_obs))

mu=np.concatenate(([1e-9],np.linspace(1e-6,1-1e-7,20000)))
def x_of_mu(p,k):
    integrand=1.0/(1-mu**p)**k
    x=np.concatenate(([0],np.cumsum((integrand[1:]+integrand[:-1])/2*np.diff(mu))))
    return x
a0grid=np.logspace(np.log10(0.6e-10),np.log10(3e-10),80)
def chi2(p,k):
    x=x_of_mu(p,k); y=x*mu
    interp=interp1d(np.log10(y),np.log10(x),fill_value='extrapolate')
    best=(1e30,None)
    for a0 in a0grid:
        lg=np.log10(np.clip(g_bar/a0,1e-10,1e10))
        gobs=10**interp(lg)*a0
        chi=np.sum(((gobs-g_obs)/e_g)**2)
        if chi<best[0]: best=(chi,a0)
    return best
grid_p=[0.8,1.0,1.5,2.0,2.5,3.0]; grid_k=[0.8,1.0,1.25,1.5,1.75,2.0]
res={}
for p in grid_p:
    for k in grid_k:
        c,a=chi2(p,k); res[(p,k)]=(c,a)
for t,(c,a) in sorted(res.items(),key=lambda kv:kv[1][0]):
    print(f"p={t[0]} k={t[1]}: chi2={c:.0f} (dChi2={c-min(v[0] for v in res.values()):+.0f}) a0={a:.3e}")
import json; json.dump({f"{p}_{k}":[c,a] for (p,k),(c,a) in res.items()},open('pk_grid.json','w'),indent=0)
