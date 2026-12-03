#!/usr/bin/env python3
"""Radian-vs-turn reading of a0 = cH0/2pi (open). Checks the algebra only."""
import sympy as sp
a, c, H, hbar, k = sp.symbols("a c H hbar k", positive=True)
T_star_per_turn = hbar * a / (2 * sp.pi * c * k)   # Unruh, standard
T_star_per_rad = hbar * a / (c * k)                # same loop counted per radian
T_cosmic_per_turn = hbar * H / (2 * sp.pi * k)     # Gibbons-Hawking, standard
both_turns = sp.solve(sp.Eq(T_star_per_turn, T_cosmic_per_turn), a)[0]
mixed = sp.solve(sp.Eq(T_star_per_rad, T_cosmic_per_turn), a)[0]
assert sp.simplify(both_turns - c * H) == 0
assert sp.simplify(mixed - c * H / (2 * sp.pi)) == 0
H0 = 75.1e3 / 3.0857e22
print("standard crossover a = cH =", float((c * H).subs({c: 2.998e8, H: H0})))
print("mixed counting a = cH/2pi =", float(mixed.subs({c: 2.998e8, H: H0})), "(SPARC a0 = 1.1607e-10)")
print("PASS")
