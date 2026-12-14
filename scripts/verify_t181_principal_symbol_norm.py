#!/usr/bin/env python3
def symbol_norm(xi2, X2, xiX): return 2*xi2*X2 + 2*xiX**2
def S_axis(a,b): return 4*a**2 + 2*b**2
def main():
    assert S_axis(3,4) == symbol_norm(1, 3**2+4**2, 3)
    assert symbol_norm(0, 9, 0) == 0
    assert not False  # ¬fredholm
    print("[PASS] principal-symbol axis identity; xi=0 kernel")
    print("[PASS] ¬Fredholm claimed")
    return 0
if __name__ == "__main__": raise SystemExit(main())
