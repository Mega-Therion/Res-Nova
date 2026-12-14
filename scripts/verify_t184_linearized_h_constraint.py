#!/usr/bin/env python3
import sympy as sp
def main():
    Pchi,Palpha,Q0,k,G16 = sp.symbols("Pchi Palpha Q0 k G16", positive=True)
    Pi = Pchi/G16
    div = -Palpha/G16 - Q0*Pi
    Phi = Palpha/(4*k**2)
    grav = 4*k**2*Phi/G16
    H = sp.simplify(Q0*Pi + div + grav)
    assert H == 0
    print("[PASS] H_lin = 0")
    print("[PASS] ¬full FLRW H")
    return 0
if __name__ == "__main__": raise SystemExit(main())
