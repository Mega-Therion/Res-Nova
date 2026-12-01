"""P1 (pre-registered in PREREG_POSTULATES.md @ a8026eda): delta_f = Q_f/3 out-of-sample in quark sectors."""
import numpy as np, json
rng=np.random.default_rng(20261201)
w=np.exp(2j*np.pi/3)
def phase_Q(heavy,light,middle):
    s=np.sqrt(np.array([heavy,light,middle]))
    F1=s[...,0]+s[...,1]*w**-1+s[...,2]*w**-2
    Q=(heavy+light+middle)/(s.sum(axis=0) if s.ndim==1 else s.sum(axis=0))**2
    return np.angle(F1),Q
def asym(c,up,dn,n):  # split-normal draw, truncated >0
    z=rng.standard_normal(n); x=np.where(z>0,c+z*up,c+z*dn)
    while (x<=0).any(): 
        bad=x<=0; z2=rng.standard_normal(bad.sum()); x[bad]=np.where(z2>0,c+z2*up,c+z2*dn)
    return x
N=100000
out={}
# in-sample leptons (pole masses, PDG 2024)
d,Q=phase_Q(1776.93,0.51099895,105.6583755); out['leptons_pole']={'delta':d,'Q':Q,'Q/3':Q/3,'diff':d-Q/3}
sectors={'down':((2890,90,90),(2.90,1.24,1.19),(55,16,15)),      # b, d, s  [MeV]
         'up':((171700,3000,3000),(1.27,0.50,0.42),(619,84,84))} # t, u, c
for k,(H,L,M) in sectors.items():
    h=asym(*H,N); l=asym(*L,N); m=asym(*M,N)
    s=np.sqrt(np.vstack([h,l,m])); F1=s[0]+s[1]*w**-1+s[2]*w**-2
    dd=np.angle(F1); QQ=(h+l+m)/s.sum(axis=0)**2; diff=dd-QQ/3
    d0,Q0=phase_Q(H[0],L[0],M[0])
    sig=diff.std(); 
    out[k]={'delta_central':d0,'Q_central':Q0,'Q/3_central':Q0/3,'diff_central':d0-Q0/3,
            'diff_mc_mean':diff.mean(),'diff_mc_sigma':sig,'pull':(d0-Q0/3)/sig,
            'pass_2sigma':abs(d0-Q0/3)<=2*sig,'delta_mc_16_84':list(np.percentile(dd,[16,84])),'Q_mc_16_84':list(np.percentile(QQ,[16,84]))}
out['P1_verdict']='PASS' if out['up']['pass_2sigma'] and out['down']['pass_2sigma'] else 'FAIL'
print(json.dumps(out,indent=1,default=float)); json.dump(out,open('P1_PHASE_WEIGHT.json','w'),indent=1,default=float)
