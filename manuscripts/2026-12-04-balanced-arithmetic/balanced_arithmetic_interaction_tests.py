#!/usr/bin/env python3
"""Balanced arithmetic — interaction-law tests (BLK-1930 item c).

Exhaustive enumeration over the finite structures of
`res-nova/05_lean_formalization/BalancedArithmetic.lean`, plus numeric
entropy accounting for the tau-additivity question. Every row emitted is
a measured computation; the machine-checked [P] receipts live in the
Lean module. Run:

    python3 balanced_arithmetic_interaction_tests.py

Writes balanced_arithmetic_interaction_tests.json next to itself.
"""

import itertools
import json
import math
from pathlib import Path

# ---------------------------------------------------------------- trit layer

NEG, HELD, POS = -1, 0, 1
TRITS = [NEG, HELD, POS]

# balAdd: addition mod 3 in balanced digits (neg=2, held=0, pos=1 in Z/3).
def bal_add(a, b):
    s = (a + b) % 3
    return {0: HELD, 1: POS, 2: NEG}[s]

def bal_neg(a):
    return {POS: NEG, NEG: POS, HELD: HELD}[a]

# Gates: min / max on {-1, 0, +1} (FirstRung.tand / tor).
def tand(a, b):
    return min(a, b)

def tor(a, b):
    return max(a, b)

# Resolution read-offs Trit -> Bit (Bit = {-1, +1}).
def res_up(a):
    return POS if a in (HELD, POS) else NEG

def res_down(a):
    return NEG if a in (HELD, NEG) else POS

BITS = [NEG, POS]

# ------------------------------------------------------------- bookkeeping

# BookLabel = (exponent, charge, phase4, phase3); composition is
# componentwise addition. Phases live in Z/4 x Z/3.
def book_add(x, y):
    out = []
    for i, (xi, yi) in enumerate(zip(x, y)):
        m = (None, None, 4, 3)[i]
        out.append(xi + yi if m is None else (xi + yi) % m)
    return tuple(out)

def charge_label(n):
    return (0, n, 0, 0)

BOOK_ZERO = (0, 0, 0, 0)

# ------------------------------------------------------------------ phases

PHASES = [(t, l) for t in range(4) for l in range(3)]  # (turn mod 4, loop mod 3)

def phase_add(a, b):
    return ((a[0] + b[0]) % 4, (a[1] + b[1]) % 3)

def counter_step(state):
    """Advance the loop-counter one micro-step.

    state = (turn, loop, station). Turn runs 0..3 inside a loop; loop runs
    0..2 inside a reset cycle of 3 loops; station counts completed cycles.
    """
    t, l, n = state
    t2 = (t + 1) % 4
    l2, n2 = l, n
    if t == 3:            # turn completed -> advance loop
        l2 = (l + 1) % 3
        if l == 2:        # loop completed -> station++
            n2 = n + 1
    return (t2, l2, n2)

# --------------------------------------------------------------------- tau

def tau(p):
    """Resolution tension in bits: binary entropy H(p, 1-p) / ln 2."""
    if p <= 0.0 or p >= 1.0:
        return 0.0
    return -(p * math.log2(p) + (1 - p) * math.log2(1 - p))

def H3(probs):
    return -sum(r * math.log2(r) for r in probs if r > 0.0)

# ------------------------------------------------------------------ driver

def law_holds(fn, arity):
    bad = []
    for xs in itertools.product(TRITS, repeat=arity):
        if not fn(*xs):
            bad.append(xs)
    return bad

def count_violations_ternary(law):
    """law(a,b,c) -> bool; count falsifying triples."""
    return sum(0 if law(a, b, c) else 1
               for a, b, c in itertools.product(TRITS, repeat=3))

def main():
    out = {"trit_table": {}, "laws": {}, "cross": {}, "resolution": {},
           "bookkeeping": {}, "phases": {}, "counter": {}, "tau": {}}

    # ---- trit composition table -------------------------------------
    for a in TRITS:
        for b in TRITS:
            out["trit_table"][f"{a} (+) {b}"] = bal_add(a, b)

    out["laws"]["balAdd_commutative"] = all(
        bal_add(a, b) == bal_add(b, a)
        for a, b in itertools.product(TRITS, repeat=2))
    out["laws"]["balAdd_associative"] = all(
        bal_add(bal_add(a, b), c) == bal_add(a, bal_add(b, c))
        for a, b, c in itertools.product(TRITS, repeat=3))
    out["laws"]["held_is_identity"] = all(
        bal_add(HELD, a) == a and bal_add(a, HELD) == a for a in TRITS)
    out["laws"]["every_element_has_inverse"] = all(
        bal_add(a, bal_neg(a)) == HELD for a in TRITS)
    out["laws"]["doubling_is_negation"] = all(
        bal_add(a, a) == bal_neg(a) for a in TRITS)
    out["laws"]["unique_identity"] = [
        e for e in TRITS if all(bal_add(e, a) == a for a in TRITS)]
    out["laws"]["pos_not_idempotent"] = bal_add(POS, POS) != POS
    out["laws"]["pos_not_identity"] = not all(
        bal_add(POS, a) == a for a in TRITS)
    out["laws"]["poles_pair_to_held"] = (
        bal_add(POS, NEG) == HELD and bal_add(NEG, POS) == HELD)

    # ---- gates --------------------------------------------------------
    for name, g in (("tand=min", tand), ("tor=max", tor)):
        out["laws"][f"{name}_commutative"] = all(
            g(a, b) == g(b, a)
            for a, b in itertools.product(TRITS, repeat=2))
        out["laws"][f"{name}_associative"] = all(
            g(g(a, b), c) == g(a, g(b, c))
            for a, b, c in itertools.product(TRITS, repeat=3))
        out["laws"][f"{name}_idempotent"] = all(g(a, a) == a for a in TRITS)
        out["laws"][f"{name}_absorptive"] = all(
            tand(a, tor(a, b)) == a and tor(a, tand(a, b)) == a
            for a, b in itertools.product(TRITS, repeat=2))
        # lattice distributivity: each gate distributes over the other.
        # (Was: the min-over-max identity hard-coded in both iterations,
        # so tor's key re-tested tand's direction and max-over-min was
        # never checked. Now the checked direction follows the loop gate.)
        if g is tand:
            out["laws"][f"{name}_distributes_over_other"] = all(
                (tand(a, tor(b, c)) == tor(tand(a, b), tand(a, c)))
                for a, b, c in itertools.product(TRITS, repeat=3))
        else:
            out["laws"][f"{name}_distributes_over_other"] = all(
                (tor(a, tand(b, c)) == tand(tor(a, b), tor(a, c)))
                for a, b, c in itertools.product(TRITS, repeat=3))
    out["laws"]["gate_identities"] = {
        "tand_identity": POS,   # min(x, +1) = x
        "tor_identity": NEG,    # max(x, -1) = x
        "tand_annihilator": NEG,
        "tor_annihilator": POS,
    }

    # ---- cross laws: composition vs gates ------------------------------
    for gname, g in (("tand", tand), ("tor", tor)):
        for side in ("left", "right"):
            def law(a, b, c, g=g, side=side):
                if side == "left":
                    return bal_add(a, g(b, c)) == g(bal_add(a, b),
                                                  bal_add(a, c))
                return bal_add(g(a, b), c) == g(bal_add(a, c),
                                              bal_add(b, c))
            n_bad = count_violations_ternary(law)
            wit = next((a, b, c) for a, b, c in
                       itertools.product(TRITS, repeat=3) if not law(a, b, c))
            out["cross"][f"balAdd_distrib_{gname}_{side}"] = {
                "violations_of_27": n_bad, "witness": wit}

    # absorption-style: does balAdd(x, gate(x,y)) collapse?
    out["cross"]["balAdd_tand_absorption_violations"] = sum(
        0 if bal_add(a, tand(a, b)) == a else 1
        for a, b in itertools.product(TRITS, repeat=2))

    # ---- resolution ----------------------------------------------------
    for name, r in (("resUp", res_up), ("resDown", res_down)):
        out["resolution"][f"{name}_many_to_one"] = len(
            {r(a) for a in TRITS}) < len(TRITS)
        out["resolution"][f"{name}_table"] = {str(a): r(a) for a in TRITS}

    # resolution is not a homomorphism for composition:
    # same composite, different resolved pair.
    hom_bad = []
    for a, b, c, d in itertools.product(TRITS, repeat=4):
        if bal_add(a, b) == bal_add(c, d) and \
                (res_up(a), res_up(b)) != (res_up(c), res_up(d)):
            hom_bad.append(((a, b), (c, d), bal_add(a, b)))
    out["resolution"]["composition_respects_resolution_count"] = len(hom_bad)
    out["resolution"]["composition_respects_resolution_witness"] = hom_bad[0]

    # resolution vs gates: lift bits back to trits and compare.
    def lift(bit):
        return bit  # Bit values coincide with pole trits {-1,+1}

    for gname, g in (("tand", tand), ("tor", tor)):
        for rname, r in (("resUp", res_up), ("resDown", res_down)):
            agree = sum(
                1 for a, b in itertools.product(TRITS, repeat=2)
                if lift(r(g(a, b))) == g(lift(r(a)), lift(r(b))))
            out["resolution"][f"{rname}_commutes_{gname}"] = f"{agree}/9"

    # ---- bookkeeping layer: composition IS addition --------------------
    books = [
        (e, c, p4, p3)
        for e in (-1, 0, 1) for c in (-1, 0, 1)
        for p4 in range(4) for p3 in range(3)
    ]
    out["bookkeeping"] = {
        "zero_is_two_sided_identity": all(
            book_add(BOOK_ZERO, x) == x and book_add(x, BOOK_ZERO) == x
            for x in books),
        "unique_identity": [
            e for e in books
            if all(book_add(e, x) == x for x in books)],
        "charges_pair_to_zero":
            book_add(charge_label(1), charge_label(-1)) == BOOK_ZERO,
        "sample": book_add((1, 1, 3, 2), (-1, -1, 1, 1)),
    }

    # ---- phases ---------------------------------------------------------
    out["phases"]["phase_space_size"] = len(PHASES)
    out["phases"]["phase_add_commutative"] = all(
        phase_add(a, b) == phase_add(b, a)
        for a, b in itertools.product(PHASES, repeat=2))
    out["phases"]["phase_add_associative"] = all(
        phase_add(phase_add(a, b), c) == phase_add(a, phase_add(b, c))
        for a, b, c in itertools.product(PHASES, repeat=3))
    # CRT: (turn mod 4, loop mod 3) <-> residue mod 12 is a bijection.
    crt = {}
    bijective = True
    for t, l in PHASES:
        # solve x ≡ t (mod 4), x ≡ l (mod 3)
        x = next(x for x in range(12)
                 if x % 4 == t and x % 3 == l)
        if x in crt:
            bijective = False
        crt[x] = (t, l)
    out["phases"]["crt_bijective_Z12"] = bijective and len(crt) == 12

    # ---- counter dynamics ----------------------------------------------
    traj = []
    s = (0, 0, 0)
    for i in range(1, 37):
        s = counter_step(s)
        traj.append(s)
    out["counter"]["steps_to_first_cycle_close"] = next(
        i for i, st in enumerate(traj, 1) if st == (0, 0, 1))
    out["counter"]["station_after_12_steps"] = traj[11][2]
    out["counter"]["station_after_24_steps"] = traj[23][2]
    out["counter"]["station_after_36_steps"] = traj[35][2]
    out["counter"]["phase_period_microsteps"] = 12
    out["counter"]["config_space"] = "(Z/4 x Z/3) x N, countably infinite"

    # ---- tau: additivity under composition of independent holds ---------
    grid = [i / 20 for i in range(1, 20)]
    max_indep_err = 0.0
    for p in grid:
        for q in grid:
            joint = tau(p) + tau(q)          # Shannon: independent entropies add
            # numeric joint entropy of the product distribution
            probs = [p * q, p * (1 - q), (1 - p) * q, (1 - p) * (1 - q)]
            joint_num = -sum(r * math.log2(r) for r in probs if r > 0)
            max_indep_err = max(max_indep_err, abs(joint - joint_num))
    out["tau"]["independent_pair_entropy_equals_sum_max_err"] = max_indep_err

    # Composed trit: two independent held trits resolve to poles, then
    # compose via balAdd. Composite distribution over {neg, held, pos}.
    max_gap = 0.0
    min_gap = float("inf")
    subadd_holds = True
    for p in grid:
        for q in grid:
            p_neg, p_pos = p * q, (1 - p) * (1 - q)      # ++ -> neg, -- -> pos
            p_held = p * (1 - q) + (1 - p) * q          # mixed -> held
            h3 = H3([p_neg, p_held, p_pos])
            s = tau(p) + tau(q)
            gap = s - h3
            max_gap = max(max_gap, gap)
            min_gap = min(min_gap, gap)
            if h3 > s + 1e-12:
                subadd_holds = False
    out["tau"]["composite_entropy_subadditive"] = subadd_holds
    out["tau"]["composite_vs_sum_gap_min"] = min_gap
    out["tau"]["composite_vs_sum_gap_max"] = max_gap
    out["tau"]["composite_entropy_max_bits"] = math.log2(3)
    out["tau"]["tau_max_bits"] = 1.0

    # Quantized-lean count (Cantor fault line, item d — stays [O]):
    # on a dyadic grid of mesh 2^-m, tau takes at most that many values.
    for m in (2, 4, 8):
        n = 2 ** m - 1
        vals = {round(tau(k / 2 ** m), 12) for k in range(1, 2 ** m)}
        out["tau"].setdefault("quantized_grid", {})[f"2^-{m}"] = {
            "grid_points": n, "distinct_tau_values": len(vals)}

    path = Path(__file__).with_suffix(".json")
    path.write_text(json.dumps(out, indent=2, sort_keys=True) + "\n")
    print(json.dumps(out, indent=2, sort_keys=True))


if __name__ == "__main__":
    main()
