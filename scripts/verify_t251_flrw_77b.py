#!/usr/bin/env python3
def AGR(p,Rij,R,q,L): return p*(Rij-0.5*R*q+L*q)
def Pidot(N,A): return -N*A
def main():
    assert Pidot(2,AGR(1,0,0,1,0))==0
    R,q=6,1
    assert abs(Pidot(1,AGR(2,(R/3)*q,R,q,0)) + 2*((R/3-R/2)*q))<1e-12
    print("[PASS] FLRW (77b) specialization; ¬vs pinned"); return 0
if __name__=="__main__": raise SystemExit(main())
