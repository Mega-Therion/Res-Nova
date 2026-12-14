#!/usr/bin/env python3
def tf(pi,h): return pi-h
def main():
    assert tf(7,2)+2==7 and tf(5,5)==0
    gt,pi,h=2.0,7.0,1.0
    K=16*gt*tf(pi,h)
    assert abs(K/(16*gt)+h - pi)<1e-12
    print("[PASS] Legendre roundtrip projector"); return 0
if __name__=="__main__": raise SystemExit(main())
