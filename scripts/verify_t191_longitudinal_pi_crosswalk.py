#!/usr/bin/env python3
def main():
    def div(P,G,Q,Pi): return -P/G - Q*Pi
    def divV(P,G,Q,Pi): return -(P/G + Q*Pi)
    assert div(4,16,1,3/16)==divV(4,16,1,3/16)
    print("[PASS] longitudinal div crosswalk")
    return 0
if __name__=="__main__": raise SystemExit(main())
