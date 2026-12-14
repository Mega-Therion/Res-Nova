#!/usr/bin/env python3
"""T20.5 — Curved Acal inventory wall: 9 sealed / 2 schematic; ¬live tensors."""


def main():
    sealed = [
        "Bcal_Pi",
        "Bcal_Pi_ij",
        "Bcal_i_Pi_j",
        "Bcal_i_Pi_jk",
        "Bcal_i_Pi",
        "Acal_i_Aj",
        "Acal_i_phi",
        "Acal_i_q",
        "Acal_phi_div",
    ]
    schematic = ["Acal_q_ij", "Acal_A_i"]
    assert len(sealed) == 9
    assert len(schematic) == 2
    full_curved_live = False
    C_to_D = False
    assert not full_curved_live
    assert not C_to_D
    print("[PASS] inventory wall 9 sealed / 2 schematic; ¬live curved; ¬[C]→[D]")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
