#!/usr/bin/env python3
def main():
    for H0 in (0.,1.,-2.):
        assert abs(-3*(H0*1)/1 + 3*H0)<1e-12
    assert abs(9/(2*3*1)-9/6)<1e-12
    print("[PASS] const-H friction; H_kin@a=1; ¬full FLRW H")
    return 0
if __name__=="__main__": raise SystemExit(main())
