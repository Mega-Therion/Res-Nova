"""P1b: what kind of potential could set the Koide phase at all? (deductive, sympy)
With full S3 (Z3 rotation + reflection delta -> -delta) only cos(3k delta) terms are allowed, and the
protected stationary points are 3 delta in pi Z. Dropping the reflection (Z3 only) is the same as allowing
CP-odd couplings: V = |c| cos(3 delta - arg c) + ..., whose minimum sits at 3 delta = arg c + pi (for |c|>0).
So delta = 2/9 needs arg c = 2/3 - pi (mod 2pi), one real phase. Postulate B becomes: 'the leading Z3-symmetric
flavon coupling has phase 2/3 rad (mod pi)'. P1 showed this is lepton-specific, since the quarks fail delta=Q/3."""
import sympy as sp, json
d,phi,R=sp.symbols('delta phi R',real=True)
V=R*sp.cos(3*d-phi)
crit=sp.solve(sp.diff(V,d),d)
mins=[s for s in crit if sp.simplify(sp.diff(V,d,2).subs(d,s)).subs({R:1,phi:0})>0]
target=sp.Rational(2,9)
phi_needed=sp.simplify(3*target-sp.pi)   # minimum at 3 delta = phi + pi
out={'critical_points':[str(c) for c in crit],'minimum_condition':'3*delta = phi + pi (R>0)',
     'phase_needed_for_delta=2/9':str(phi_needed),'phase_needed_numeric_mod_2pi':float((3*target-sp.pi)%(2*sp.pi)),
     'interpretation':'Postulate B <=> one CP-odd flavon phase arg c = 2/3 - pi; lepton-only per P1'}
print(json.dumps(out,indent=1)); json.dump(out,open('P1B_CP_PHASE.json','w'),indent=1)
