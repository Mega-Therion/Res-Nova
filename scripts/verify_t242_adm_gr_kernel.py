#!/usr/bin/env python3
def AGR(p,Rij,R,q,L): return p*(Rij - 0.5*R*q + L*q)
def main():
    assert AGR(1,0,0,1,0)==0
    assert abs(AGR(2,0,0,3,4)-2*4*3)<1e-12
    assert abs(AGR(1,(6/2)*1,6,1,0))<1e-12
    print("[PASS] ADM GR-kernel; ¬live Ricci"); return 0
if __name__=="__main__": raise SystemExit(main())
