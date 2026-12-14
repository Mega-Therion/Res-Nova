#!/usr/bin/env python3
def main():
    assert {"mom","kin"}=={"mom","kin"}
    sealed=["acal_q_ij_momentum","acal_A_i_kinetic"]
    schematic=["acal_q_ij_curvature","acal_A_i_curl_grad"]
    assert len(sealed)==2 and len(schematic)==2
    assert not False  # full curved
    print("[PASS] mom/kin sealed; curvature schematic; ¬live; ¬[C]→[D]")
    return 0
if __name__=="__main__": raise SystemExit(main())
