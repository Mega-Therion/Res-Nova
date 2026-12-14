#!/usr/bin/env python3
def ratio(A): return (A**4)/(A**2)
def main():
    assert ratio(3)==9 and ratio(6)==36==4*ratio(3)
    print("[PASS] obl4 ratio μ² law; ¬global obl4"); return 0
if __name__=="__main__": raise SystemExit(main())
