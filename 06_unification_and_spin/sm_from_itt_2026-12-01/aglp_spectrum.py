"""AGLP (arXiv:1106.4804 Sec.5) h11=5 CICY in (P1)^4 x P3 with free Z2: index, chiral spectrum,
perturbative Yukawa selection rules. Exact integer arithmetic. Inputs: Eq.(5.12) d_ijk, Eq.(5.14) bundles,
c2(TX).J_i = (24,24,24,24,56) (Safa audit BLK-1733, reproduced from the paper)."""
import itertools, json
from fractions import Fraction as F
D={}
for t,v in [((1,2,3),2),((1,2,4),2),((1,3,4),2),((2,3,4),2),((2,3,5),2),
            ((1,2,5),4),((1,3,5),4),((1,4,5),4),((2,4,5),4),((2,5,5),4),((3,4,5),4),((3,5,5),4),
            ((1,5,5),8),((4,5,5),8),((5,5,5),8)]:
    for p in set(itertools.permutations(t)): D[tuple(i-1 for i in p)]=v
def d(i,j,k): return D.get((i,j,k),0)
c2TX=[24,24,24,24,56]
L=[[1,0,0,-1,0],[1,-1,-2,0,1],[0,1,1,1,-1],[0,-1,1,0,0],[-2,1,0,0,0]]
def cube(k): return sum(d(i,j,l)*k[i]*k[j]*k[l] for i in range(5) for j in range(5) for l in range(5))
def chi(k):  # HRR on a CY3: chi = D^3/6 + c2.D/12
    return F(cube(k),6)+F(sum(c2TX[i]*k[i] for i in range(5)),12)
out={}
assert all(sum(L[a][j] for a in range(5))==0 for j in range(5)), "c1(V)!=0"
c3=F(1,3)*sum(cube(l) for l in L)   # ch3(V) = (1/6) sum c1(L)^3 ; ind = ch3 ; c3 = 2 ch3 when c1=0
ind=F(1,6)*sum(cube(l) for l in L)
out['index_cover']=str(ind); out['c3']=str(c3); out['index_downstairs']=str(ind/2)
tens={a:chi(L[a]) for a in range(5)}                       # 10 multiplets: -chi(L_a) net
fives={(a,b):chi([L[a][j]+L[b][j] for j in range(5)]) for a,b in itertools.combinations(range(5),2)}  # 5bar from L_a x L_b
out['net_10_by_a']={a+1:str(-v) for a,v in tens.items()}
out['net_5bar_by_ab']={f"{a+1}{b+1}":str(-v) for (a,b),v in fives.items()}
out['net_10_total']=str(-sum(tens.values())); out['net_5bar_total']=str(-sum(fives.values()))
# Perturbative selection rules (S(U(1)^5) charges): up 10_a 10_b 5_H(ab)  [H_u ~ L_a^* x L_b^*]; down 10_a 5bar_bc 5bar_de with {a..e}={1..5}
ten_idx=[a for a in tens if tens[a]!=0]; five_idx=[ab for ab in fives if fives[ab]!=0]
down=[(a+1,f"{b+1}{c+1}",f"{dd+1}{e+1}") for a in ten_idx for (b,c) in five_idx for (dd,e) in five_idx
      if (b,c)<=(dd,e) and sorted([a,b,c,dd,e])==[0,1,2,3,4]]
out['down_type_allowed_couplings']=down
out['up_type_rule']="10_a 10_b H_u allowed only for a!=b with H_u in the (a,b) channel; 10_a 10_a H_u forbidden"
print(json.dumps(out,indent=1))
json.dump(out,open('AGLP_SPECTRUM.json','w'),indent=1)

# --- Yukawa textures with vector-like Higgs channels (chi=0 pairs can host H_u / H_d) ---
import numpy as np
fam10=[]; fam5=[]
for a,v in tens.items(): fam10 += [a]*int(-v//2)           # downstairs multiplicities
for ab,v in fives.items(): fam5 += [ab]*int(-v//2)
vl=[ab for ab,v in fives.items() if v==0]                    # candidate Higgs channels
res={}
for hd in vl:
    Yd=np.array([[1 if sorted([a,*b,*hd])==[0,1,2,3,4] else 0 for b in fam5] for a in fam10])
    if Yd.any(): res.setdefault('down',{})[f"Hd_{hd[0]+1}{hd[1]+1}"]=(Yd.tolist(),int(np.linalg.matrix_rank(Yd)))
for hu in vl:
    Yu=np.array([[1 if (a!=b and sorted([a,b])==list(hu)) else 0 for b in fam10] for a in fam10])
    if Yu.any(): res.setdefault('up',{})[f"Hu_{hu[0]+1}{hu[1]+1}"]=(Yu.tolist(),int(np.linalg.matrix_rank(Yu)))
res['family_10_bundles']=[a+1 for a in fam10]; res['family_5bar_bundles']=[f"{a+1}{b+1}" for a,b in fam5]
print(json.dumps(res,indent=1)); out['textures']=res; json.dump(out,open('AGLP_SPECTRUM.json','w'),indent=1)
