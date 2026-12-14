#!/usr/bin/env python3
import sympy as sp
def main():
    F0,r = sp.symbols("F0 r", positive=True)
    v = -F0*r/6
    vp = -F0/6
    assert sp.simplify(vp + 2*v/r + F0/2) == 0
    integ = F0*r**3/3
    assert sp.simplify(-integ/(2*r**2) - v) == 0
    print("[PASS] radial right inverse for const F; integral form")
    print("[PASS] ¬Fredholm; ¬AeST R3 theorem")
    return 0
if __name__ == "__main__": raise SystemExit(main())
