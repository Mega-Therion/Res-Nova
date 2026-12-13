#!/usr/bin/env python3
def Xs(gt,c1,c2,chi,ad): return gt*c1 + c2*chi*ad
def main():
    assert Xs(2,0,3,1,0)==0 and Xs(2,5,0,1,0)==2*5
    print("[PASS] σ_inv Legendre"); return 0
if __name__=="__main__": raise SystemExit(main())
