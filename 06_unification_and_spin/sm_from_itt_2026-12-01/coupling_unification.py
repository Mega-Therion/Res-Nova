"""Item 9: gauge couplings from SU(5)-normalized unification (heterotic SU(5) GUT with Wilson-line breaking).
Inputs at m_Z (PDG 2024): alpha_em^-1(MSbar)=127.951, sin^2 theta_W=0.23121, alpha_s=0.1180.
Test: does unification + spectrum PREDICT alpha_s (or sin^2) from the other two? One-loop analytic + two-loop numeric.
Spectra: SM; MSSM (AGLP-type models are N=1 SUSY with MSSM spectrum + n_H Higgs pairs), SUSY scale M_S."""
import numpy as np, json
from scipy.integrate import solve_ivp
from scipy.optimize import brentq
mZ=91.1876; ainv_em=127.951; s2=0.23121; as_=0.1180
a1=(3/5)*(1/ainv_em)/(1-s2)*(1)  # GUT-normalized alpha_1 = (5/3) alpha_Y ; alpha_Y = alpha_em/cos^2
a1=(5/3)*(1/ainv_em)/(1-s2); a2=(1/ainv_em)/s2; a3=as_
B={'SM':(np.array([41/10,-19/6,-7]),np.array([[199/50,27/10,44/5],[9/10,35/6,12],[11/10,9/2,-26]])),
   'MSSM':(np.array([33/5,1,-3]),np.array([[199/25,27/5,88/5],[9/5,25,24],[11/5,9,14]]))}
def run(ainv0,b,Bm,t0,t1,two=True):
    def f(t,y):
        al=1/y; return -(b/(2*np.pi)) - (two*(Bm@al)/(8*np.pi**2))
    return solve_ivp(f,(t0,t1),ainv0,rtol=1e-10,atol=1e-12).y[:,-1]
def predict_as(MS=1000.0,nH=1,two=True):
    # scan alpha_3(mZ) so that all three meet: run SM to MS, MSSM above; extra Higgs pairs add db=(3/5,1,0) each beyond the first
    def mismatch(a3g):
        y=np.array([1/a1,1/a2,1/a3g]); t0=0.0; tS=np.log(MS/mZ)
        y=run(y,*B['SM'],t0,tS,two)
        bM,BM=B['MSSM']; bM=bM+(nH-1)*np.array([3/5,1,0])
        # find scale where 1/a1=1/a2
        def g(t): yy=run(y,bM,BM,tS,t,two); return yy[0]-yy[1]
        tG=brentq(g,tS+1,np.log(1e19/mZ)); yy=run(y,bM,BM,tS,tG,two)
        return yy[2]-yy[0], mZ*np.exp(tG), 1/yy[0]
    a3p=brentq(lambda x:mismatch(x)[0],0.05,0.3); _,MG,aG=mismatch(a3p)
    return a3p,MG,aG
res={}
# one-loop analytic MSSM, M_S=mZ: sin^2 = 0.2 + 7 alpha/(15 alpha_s)
res['oneloop_MSSM_sin2_pred_from_alpha_s']=0.2+7*(1/ainv_em)/(15*as_)
for MS in (mZ,1000.0,3000.0,10000.0):
    for two in (False,True):
        a3p,MG,aG=predict_as(MS,1,two); res[f"MSSM MS={MS:.0f} {'2loop' if two else '1loop'}"]={'alpha_s_pred':round(a3p,4),'M_GUT':f"{MG:.2e}",'alpha_GUT':round(aG,4)}
try:
    a3p,MG,aG=predict_as(1000.0,2,True); res['MSSM+1 extra Higgs pair MS=1TeV 2loop']={'alpha_s_pred':round(a3p,4),'M_GUT':f"{MG:.2e}"}
except ValueError:
    res['MSSM+1 extra Higgs pair MS=1TeV 2loop']='no alpha_s in [0.05,0.3] unifies: an extra light Higgs pair spoils unification'
# SM alone: do the three meet? report spread at the a1=a2 crossing
y=np.array([1/a1,1/a2,1/a3]); 
tc=brentq(lambda t: run(y,*B['SM'],0,t)[0]-run(y,*B['SM'],0,t)[1],1,40); yy=run(y,*B['SM'],0,tc)
res['SM: 1/a3 - 1/a1 at a1=a2 crossing']=round(yy[2]-yy[0],2)
res['measured alpha_s']=as_; res['measured sin2']=s2
print(json.dumps(res,indent=1)); json.dump(res,open('COUPLINGS.json','w'),indent=1)
