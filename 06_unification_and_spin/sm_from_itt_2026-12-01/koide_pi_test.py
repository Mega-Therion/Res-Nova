"""Follow-up (RY, 2026-12-01): the tuned ratio a1/a2 = -4cos(2/3) = -3.14355 is within 0.06% of -pi.
Test: if a1/a2 = -pi exactly, the potential predicts cos(3 delta) = pi/4. Compare to the measured
Brannen phase, propagating the PDG tau-mass error (the dominant one)."""
import numpy as np, json
def delta_from(me,mmu,mtau):
    s=np.sqrt([me,mmu,mtau]); M=s.mean()
    from scipy.optimize import brentq
    return brentq(lambda d: M*(1+np.sqrt(2)*np.cos(d+2*np.pi/3))-s[0],0.1,0.4)
me,mmu,mtau,sig=0.51099895,105.6583755,1776.93,0.09
d0=delta_from(me,mmu,mtau); dsig=abs(delta_from(me,mmu,mtau+sig)-delta_from(me,mmu,mtau-sig))/2
d_pi=np.arccos(np.pi/4)/3
out={'delta_measured':d0,'delta_sigma_from_tau':dsig,'delta_if_ratio_is_minus_pi':d_pi,
     'delta_two_ninths':2/9,'pull_pi_hypothesis_sigma':(d_pi-d0)/dsig,'pull_2_9_sigma':(2/9-d0)/dsig,
     'm_tau_predicted_by_pi_hypothesis_MeV':None}
# what tau mass would the pi hypothesis need?
from scipy.optimize import brentq
out['m_tau_predicted_by_pi_hypothesis_MeV']=brentq(lambda mt: delta_from(me,mmu,mt)-d_pi,1700,1850)
print(json.dumps(out,indent=1)); json.dump(out,open('KOIDE_PI_TEST.json','w'),indent=1)
