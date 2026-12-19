#!/usr/bin/env python3
"""Fine-grained state dump near first breakdown for select k."""
import importlib.util, json, math, sys
from pathlib import Path
import numpy as np
from scipy.integrate import solve_ivp

HERE = Path("/home/mega/Chyren/res-nova/04_cosmology")
sys.path.insert(0, str(HERE))
import kq_flrw_dispersion as base
CMB = Path("/home/mega/Chyren/chyren/research/Research_and_Data/"
           "05_Scripts_and_Tools/02_cosmology_cmb_and_chi_field/cmb_aest")
spec = importlib.util.spec_from_file_location(
    "ts", str(CMB / "two_species_corrected_2026-10-21.py"))
ts = importlib.util.module_from_spec(spec); spec.loader.exec_module(ts)
H0 = base.H0
ts.W0, ts.KB, ts.Q0, ts.H0 = 1e-7, base.KB, base.Q0, H0
ts.OM_M, ts.OM_L, ts.OM_R = base.OMM, base.OL, base.ORAD
ts.RHO_R0 = 3*H0*H0*base.ORAD; ts.RHO_M0 = 3*H0*H0*base.OMM
ts.LAM_S = 1.0
BG = ts.BG(3e-3); KB, Q0 = ts.KB, ts.Q0
mu = math.sqrt(3*H0*H0*base.OMM/(2*1e-7*(2-KB)))
K2 = mu*mu*(2-KB)/(2*Q0*Q0); Z0 = 3e-3*Q0; A_COSH = 2e-7/3e-3
A0 = 1.2e-10/(299792458.0**2)*3.085677581e22

def kd(a):
    Z = math.asinh(A_COSH/a**3); ch, sh = math.cosh(Z), math.sinh(Z)
    return 2*K2*Z0*sh, 2*K2*ch, 2*K2/Z0*sh

def diag(y,a,k):
    d,th,Ev,al,dr,thr,Phi = y
    Hh=ts.H(a); rm=ts.RHO_M0/a**3; c2,w=BG.c2(a),BG.w(a); pd=BG.pd(a)
    chi=pd*(th+al); G=-k*k*(KB*Ev+(2-KB)*chi)/(a*a*rm); Pi=c2*(d-G)
    gam=pd*Pi/(1+w); sqY=k*abs(chi)/a
    KQ,KQQ,KQQQ=kd(a)
    RKQ=abs(KQQ*gam)/abs(KQ); RK3=abs(KQQQ*gam**3/6)/abs(KQQ*gam**2/2) if gam else 0
    cM=2*1.0/(3*2*A0); RY3=cM*sqY/((2-KB)*2)
    return dict(a=a,delta=d,theta=th,E=Ev,alpha=al,Phi=Phi,chi=chi,gam=gam,G=G,
                sqY=sqY,tpa=th+al,vc=k*th/a,RKQ=RKQ,RK3=RK3,RY3=RY3,
                k_al_a=k*abs(al)/a,k_th_a=k*abs(th)/a,sqY_u=sqY/(2*A0))

out={}
for k in [float(x) for x in sys.argv[1:]] or [10.0]:
    y0=np.array(ts.ics(3e-4,BG,Phi0=-1e-5),float)
    ag=np.exp(np.linspace(math.log(3e-4),math.log(3e-4*4),4000))
    sol=solve_ivp(ts.rhs,[math.log(3e-4),math.log(3e-4*4)],y0,args=(k,BG),
                  jac=ts.jac,method="LSODA",rtol=1e-9,atol=1e-12,t_eval=np.log(ag))
    rows=[diag(sol.y[:,i],a,k) for i,a in enumerate(ag)]
    # first |delta|=1 crossing row
    idx=next((i for i,r in enumerate(rows) if abs(r['delta'])>=1),None)
    out[f'{k:g}']={'nfev':int(sol.nfev),'success':bool(sol.success),
                   'at_d1':rows[idx] if idx is not None else None,
                   'neighbors':[rows[max(0,idx-2)],rows[idx],rows[min(len(rows)-1,idx+2)]] if idx else []}
    if idx is not None:
        print('k=%g d1 at a=%.4e' % (k, rows[idx]['a']))
    else:
        print('k=%g no d1' % k)
(HERE / 'KQ_FLRW_EARLY_NONLINEAR_FINE.json').write_text(json.dumps(out,indent=1,default=float))
for k,rec in out.items():
    r=rec['at_d1']
    if r:
        keys=['a','delta','theta','alpha','E','Phi','chi','gam','G','sqY','tpa','vc','RKQ','RK3','RY3','k_al_a','k_th_a','sqY_u']
        print(k, {kk:'%.3e'%r[kk] for kk in keys})
