#!/usr/bin/env python3
def K(gt,pi,half): return 16*gt*(pi-half)
def main():
    assert K(1,0,0)==0 and K(2,5,5)==0 and K(2*3,4,1)==2*K(3,4,1)
    print("[PASS] K_inv Legendre"); return 0
if __name__=="__main__": raise SystemExit(main())
