#!/usr/bin/env python3
def E(A): return A**4
def AB(A): return A**2
def main():
    assert E(0)<=1*AB(0)
    assert not (E(3)<=1*AB(3))
    print("[PASS] obl4 witness ¬domination A=3 C=1; ¬global obl4; ¬[C]→[D]"); return 0
if __name__=="__main__": raise SystemExit(main())
