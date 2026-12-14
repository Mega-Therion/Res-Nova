#!/usr/bin/env python3
import math
def mu_fam(C,x): return x/math.sqrt(C*C+x*x)
def mu_std(x): return x/math.sqrt(1+x*x)
def main():
    assert all(abs(mu_fam(1,x)-mu_std(x))<1e-12 for x in [0.1,1,3,10])
    # μ'(0)=1/C: numerical check C=2 => slope 0.5
    C=2; eps=1e-8
    slope=(mu_fam(C,eps)-mu_fam(C,0))/eps
    assert abs(slope-1/C)<1e-6
    print("[PASS] H1 constitutive selection C=1=>mu_std; slope=1/C"); return 0
if __name__=="__main__": raise SystemExit(main())
