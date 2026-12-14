#!/usr/bin/env python3
def KE(gt,pi,kb2,s,a,chi,d): return gt*pi - kb2*(s*a + chi*d)
def main():
    assert KE(2,4,0,0,0,1,0)==8 and KE(2,0,1,3,0,1,0)==0
    print("[PASS] E_inv Legendre"); return 0
if __name__=="__main__": raise SystemExit(main())
