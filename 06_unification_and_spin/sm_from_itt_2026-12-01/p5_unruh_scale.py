"""P5 scale table. Under mu = T_Minkowski / T_deSitter (proved = mu_std(a/a_H) in PostulateReduction.lean),
the interpolation scale is a0 = a_H, the horizon surface gravity. Compare readings of a_H to the corpus a0 values."""
import numpy as np, json
c=2.99792458e8; Mpc=3.0856775814913673e22
a0_corpus={'mu_std SPARC (canonical)':1.1607e-10,'cH0/2pi at Planck H0 (corpus 2nd value)':1.0422e-10}
out={'readings':{}}
for H0 in (67.4,73.04):
    H=H0*1e3/Mpc
    for OL in (None,0.685):
        Heff=H if OL is None else H*np.sqrt(OL)
        lab=f"H0={H0}{'' if OL is None else ', asymptotic dS (sqrt OmegaL)'}"
        out['readings'][lab]={'a_H=cH':c*Heff,'a_H=cH/2pi (thermal-period reading)':c*Heff/(2*np.pi)}
# H0 implied by a0 = cH0/2pi for the canonical a0
out['H0_implied_by_a0=cH0/2pi_(km/s/Mpc)']=2*np.pi*1.1607e-10/c*Mpc/1e3
out['ratio cH0/a0 at H0=67.4']=c*67.4e3/Mpc/1.1607e-10
out['verdict']=("The temperature-ratio form fixes the SHAPE mu_std exactly, but with the standard Gibbons-Hawking/Unruh "
 "normalisation it predicts a0 = cH ~ 6.5e-10 (5.6x too big) or c*H_Lambda ~ 5.4e-10 (4.7x). Only the "
 "'thermal period' reading a_H = c/beta = cH/2pi lands on the measured scale (1.04-1.13e-10). The 2pi is Gap 1, unchanged.")
print(json.dumps(out,indent=1)); json.dump(out,open('P5_UNRUH_SCALE.json','w'),indent=1)
