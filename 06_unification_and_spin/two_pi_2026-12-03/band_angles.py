#!/usr/bin/env python3
"""Band edges as angles (open). Floor 1/sqrt2 = cos 45 deg = a quarter turn halved.
Ceiling sqrt(0.91) = cos(arcsin 0.3) = cos(arcsin(1 - theta)), theta = 0.70: fixed by theta, not a simple angle."""
from mpmath import mp, mpf, acos, asin, sqrt, pi
mp.dps = 20
floor_deg = acos(1 / sqrt(2)) * 180 / pi
ceil = acos(sqrt(mpf("0.91")))
assert abs(floor_deg - 45) < 1e-15
assert abs(mp.sin(ceil) - mpf("0.3")) < 1e-15            # 0.91 = 1 - 0.3^2 = 0.7 * 1.3
for name, v in {"2/9": mpf(2) / 9, "pi/12": pi / 12, "pi/10": pi / 10, "pi/9": pi / 9}.items():
    print(f"ceiling angle / {name} = {float(ceil / v):.4f}")       # none is 1 or a simple ratio
print("floor = 45 deg (quarter turn halved); ceiling angle =", ceil * 180 / pi, "deg, sin = 1 - theta")
print("PASS")
