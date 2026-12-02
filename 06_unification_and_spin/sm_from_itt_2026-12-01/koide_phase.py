"""Item 5: can an S3-invariant flavon potential select the Koide/Brannen phase delta = 2/9 (rad)?
S3 acts on the doublet phi = r e^{i delta}: Z3 rotation delta -> delta + 2pi/3, reflection delta -> -delta.
Every invariant function of delta is even and 2pi/3-periodic, so V(delta) = sum_k a_k cos(3 k delta)."""
import sympy as sp, json
d=sp.symbols('delta',real=True); a1,a2=sp.symbols('a1 a2',real=True)
# 1. Symmetry-protected stationary points (any a_k): sin(3k delta)=0 for all k  <=> 3 delta in pi*Z
sym_pts=[sp.pi*n/3 for n in range(6)]
target=sp.Rational(2,9)
prot=any(sp.simplify(target-p)==0 for p in sym_pts)
# 2. One harmonic: V=a1 cos 3d, stationary iff sin(3d)=0 -> 2/9 impossible (sin(2/3)!=0)
one=sp.sin(3*target)
# 3. Two harmonics: dV/dd = -3 sin3d (a1 + 4 a2 cos3d) = 0 -> cos(3d) = -a1/(4 a2)
ratio=sp.solve(sp.Eq(sp.cos(3*target),-a1/(4*a2)),a1)[0]/a2
# 4. Empirical delta from PDG 2024 pole masses (MeV)
me,mmu,mtau=sp.Float('0.51099895'),sp.Float('105.6583755'),sp.Float('1776.93')
s=[sp.sqrt(x) for x in (me,mmu,mtau)]; M=sum(s)/3
Q=(me+mmu+mtau)/sum(s)**2
# Brannen: sqrt(m_n) = M(1+sqrt2 cos(delta+2pi n/3)); solve for delta from electron
dl=sp.nsolve(M*(1+sp.sqrt(2)*sp.cos(d+2*sp.pi*sp.Rational(1,3)*1))-s[0],d,0.22)
out={'Q_koide':float(Q),'Q_minus_2/3':float(Q-sp.Rational(2,3)),'delta_empirical':float(dl),
     'delta_target':float(target),'symmetry_protected':prot,'single_harmonic_sin3delta':float(one),
     'two_harmonic_required_a1_over_a2':float(ratio),'minus_pi':float(-sp.pi),
     'ratio_vs_minus_pi_rel':float((ratio+sp.pi)/sp.pi),
     'verdict':'2/9 is NOT symmetry-protected. One harmonic cannot reach it. Two harmonics reach it only with a1/a2 tuned to -4cos(2/3).'}
print(json.dumps(out,indent=1)); json.dump(out,open('KOIDE_PHASE.json','w'),indent=1)
