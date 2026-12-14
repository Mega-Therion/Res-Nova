#!/usr/bin/env python3
def Xi(chi,nu,k,Asq): return chi*chi*nu - k*Asq
def C1(Pi,kb,AdP): return Pi - kb*AdP
def C2(kb,mu,nu): return 2*kb + mu - nu
def main():
    assert Xi(1,5,2,0)==5
    assert C1(7,0.5,0)==7
    assert abs((C2(0.5,3*2,1)-C2(0.5,0,1)) - 3*2)<1e-12
    print("[PASS] Ξ/C₁/C₂ Minkowski+linear")
    return 0
if __name__=="__main__": raise SystemExit(main())
