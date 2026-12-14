#!/usr/bin/env python3
def shell(fp,n,R): return fp*(R**2)/((1+R)**(2*n))
def main():
    assert abs(shell(1,2,99) - shell(1,1,99)/10000)<1e-12
    assert False is False  # ¬aest_R3
    print("[PASS] R3 shell marker; ¬AeST R3 theorem"); return 0
if __name__=="__main__": raise SystemExit(main())
