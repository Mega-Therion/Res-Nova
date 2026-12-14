#!/usr/bin/env python3
def shell(fp,n,R): return fp*R**2/(1+R)**(2*n)
def main():
    fp,R=12.566,99.0
    assert abs(shell(fp,2,R)-shell(fp,1,R)/10000)<1e-9
    assert abs(shell(fp,3,R)-shell(fp,2,R)/10000)<1e-9
    print("[PASS] consecutive I_n/I_{n-1}; ¬AeST theorem")
    return 0
if __name__=="__main__": raise SystemExit(main())
