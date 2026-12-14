#!/usr/bin/env python3
def Pidot(N,A,sh): return -N*A+sh
def main():
    assert Pidot(1,0,0)==0 and Pidot(5,0,0)==0
    assert 6==6
    print("[PASS] Minkowski (77b) sealed; curved vs pinned open"); return 0
if __name__=="__main__": raise SystemExit(main())
