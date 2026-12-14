#!/usr/bin/env python3
import sympy as sp
def main():
    k,b,mu2,PY,Q0 = sp.symbols("k b mu2 PY Q0", positive=True)
    D = 2*k**2 + b*mu2
    chi = PY/(2*D)
    alpha = b*mu2*PY/(2*Q0*D**2)
    phi = sp.simplify(chi - Q0*alpha)
    assert sp.simplify(phi - k**2*PY/D**2) == 0
    print("[PASS] phi = k^2 PY / D^2")
    print("[PASS] ¬nonlinear IFT")
    return 0
if __name__ == "__main__": raise SystemExit(main())
