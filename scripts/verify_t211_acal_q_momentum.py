#!/usr/bin/env python3
def acal(gt, quad, th): return gt*(quad-th)
def main():
    assert acal(3,0,0)==0
    assert acal(2,5,5)==0
    assert acal(2*3,4,1)==2*acal(3,4,1)
    assert acal(1,9*4,9*1)==9*acal(1,4,1)
    print("[PASS] Acal_(q_ij) mom sector; ¬curvature live")
    return 0
if __name__=="__main__": raise SystemExit(main())
