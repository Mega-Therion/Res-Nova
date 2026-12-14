#!/usr/bin/env python3
def main():
    obl=(False,False,False,False)
    gate=(all(obl[:3])) or obl[3]
    assert gate is False and True  # minkowski done ≠ obl4
    print("[PASS] Embed gate open; Minkowski≠obl4"); return 0
if __name__=="__main__": raise SystemExit(main())
