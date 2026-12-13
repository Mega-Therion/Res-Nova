#!/usr/bin/env python3
import math
def mu_std(x): return x/math.sqrt(1+x*x)
def odds(p): return p/(1-p)
def main():
    p=0.7
    x=odds(p)
    mu=mu_std(x)
    assert abs(mu - p/math.sqrt(p*p+(1-p)**2))<1e-12
    assert abs(mu_std(odds(1-p))**2 + mu**2 - 1)<1e-12
    assert abs(odds(1-p) - 1/odds(p))<1e-12
    assert abs(mu_std(1)-1/math.sqrt(2))<1e-12
    print("[PASS] H0 SIP algebra under constitutive faces"); return 0
if __name__=="__main__": raise SystemExit(main())
