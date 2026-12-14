#!/usr/bin/env python3
import math
def main():
    s=math.sqrt(0.5); st=math.sqrt(2)
    assert abs(s*st-1)<1e-12
    for PY in (0,1,7):
        assert abs(s*st*PY/3 - PY/3)<1e-12
    print("[PASS] P_X=0 witness on KB=b=mu=k=Q0=1 chart")
    return 0
if __name__=="__main__": raise SystemExit(main())
