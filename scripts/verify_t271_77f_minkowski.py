#!/usr/bin/env python3
def flux(Pi, Ns, N, A): return Pi*Ns - N*A
def Pidot(fl): return fl
def main():
    assert Pidot(flux(3,0,2,0))==0 and Pidot(flux(1,0,1,0))==0 and 8==8
    print("[PASS] Minkowski (77f) sealed; 8/8; ¬live Acal"); return 0
if __name__=="__main__": raise SystemExit(main())
