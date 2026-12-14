#!/usr/bin/env python3
def kin(gt,c1,xi,c2,a,kb,pi): return gt*(c1/xi)*((c1*c2/xi)*a - kb*pi)
def main():
    assert kin(2,0,3,4,1,0.5,0)==0
    assert abs(kin(2,6,3,4,0,0.5,5) - (-2*(6/3)*0.5*5))<1e-12
    assert abs(kin(4,6,3,4,1,0.5,5) - 2*kin(2,6,3,4,1,0.5,5))<1e-12
    print("[PASS] Acal_(A_i) kinetic; ¬curl live")
    return 0
if __name__=="__main__": raise SystemExit(main())
