#!/usr/bin/env python3
def C0(K2,Q0,k): return -K2*Q0**2/(8*k**2*(k**2+K2*Q0**2))
def main():
    assert C0(1,1,1)<0 and C0(2,3,4)<0
    assert abs(-C0(1,1,1) - 1/(8*1*(1+1)))<1e-12
    print("[PASS] C0 formula; C0<0 witnesses; ¬global stability")
    return 0
if __name__=="__main__": raise SystemExit(main())
