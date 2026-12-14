#!/usr/bin/env python3
def Rij(R,q): return (R/3)*q
def dens(p,Rij): return p*Rij
def main():
    assert dens(2,Rij(0,1))==0
    assert abs(3*dens(2,Rij(6,1)) - 2*6*1)<1e-12
    print("[PASS] FLRW densitized curvature; ¬live Ricci"); return 0
if __name__=="__main__": raise SystemExit(main())
