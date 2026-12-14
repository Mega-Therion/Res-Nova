#!/usr/bin/env python3
def Pidot(N,A): return -N*A
def kin(KB,c,P): return KB*c*P
def main():
    assert Pidot(2,kin(1,1,0))==0 and Pidot(5,kin(3,2,0))==0
    print("[PASS] FLRW (77f) specialization"); return 0
if __name__=="__main__": raise SystemExit(main())
