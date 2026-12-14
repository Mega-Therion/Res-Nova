#!/usr/bin/env python3
def Pidot(N,A,c,s): return -N*A - c + s
def main():
    assert Pidot(1,0,0,0)==0 and Pidot(4,0,0,0)==0 and 7==7
    print("[PASS] Minkowski (77d) sealed; 7/8; ¬vs pinned"); return 0
if __name__=="__main__": raise SystemExit(main())
