#!/usr/bin/env python3
def bcal(gt,pi,ph,q): return 16*gt*(2*pi-ph*q)
def main():
    assert bcal(2,4,2,1)==(2*2)*bcal(1,2,1,1)
    assert bcal(3,0,0,1)==0
    print("[PASS] joint Gt×μ momenta×λ scaling; ¬full curved")
    return 0
if __name__=="__main__": raise SystemExit(main())
