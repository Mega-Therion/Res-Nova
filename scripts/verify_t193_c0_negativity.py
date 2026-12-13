#!/usr/bin/env python3
"""T19.3 — C0 negativity (same module as T19.2)."""
def C0(K2,Q0,k): return -K2*Q0**2/(8*k**2*(k**2+K2*Q0**2))
def main():
    for k in (0.5,1,2,10):
        assert C0(1,1,k)<0
    print("[PASS] C0<0 for k>0 witnesses")
    return 0
if __name__=="__main__": raise SystemExit(main())
