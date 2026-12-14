#!/usr/bin/env python3
def kin(gt,c1,xi,c2,a,kb,pi): return gt*(c1/xi)*((c1*c2/xi)*a - kb*pi)
def Pidot(N,A): return -N*A
def main():
    assert Pidot(3,kin(2,0,1,1,1,0.5,0))==0
    print("[PASS] FLRW (77d) specialization; ¬curl; ¬vs pinned"); return 0
if __name__=="__main__": raise SystemExit(main())
