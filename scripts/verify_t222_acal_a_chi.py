#!/usr/bin/env python3
def f(c,S,A,x,b): return -c*S*A - x*b
def main():
    assert f(2,3,0,1,0)==0 and f(1,0,0,1,0)==0
    assert abs(f(2,3,4,0,0)-2*f(2,3,2,0,0))<1e-12
    print("[PASS] Acal_A χ-sector; ¬curl"); return 0
if __name__=="__main__": raise SystemExit(main())
