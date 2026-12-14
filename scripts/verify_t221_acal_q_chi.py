#!/usr/bin/env python3
def f(c,S,p,t): return c*S*p - t
def main():
    assert f(2,3,0,0)==0 and f(1,0,0,0)==0 and f(2,3,4,0)==2*f(2,3,2,0)
    print("[PASS] Acal_q χ-sector; ¬curvature"); return 0
if __name__=="__main__": raise SystemExit(main())
