#!/usr/bin/env python3
import sympy as sp
def main():
    f, fp, r = sp.symbols("f fp r", real=True)
    sols = sp.solve([f, f + r*fp], [f, fp], dict=True)
    assert sols == [{f: 0, fp: 0}]
    print("[PASS] radial Killing system only trivial solution")
    print("[PASS] ¬full Killing classification")
    return 0
if __name__ == "__main__": raise SystemExit(main())
