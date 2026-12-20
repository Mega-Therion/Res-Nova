"""Static aligned-aether junction; 8 pi G_tilde M times surface stresses."""

import sympy as s


def stresses(e, kb=None, response=0):
    # response = J_Y evaluated on the positive side, not lambda_s itself.
    beta = kb + (2 - kb) / (1 + response) if kb is not None else 0
    scale = 2 * e**0.5 * (1 + e) ** 1.5
    return -(4 * e + beta) / scale, (1 + 2 * e) / scale


if __name__ == "__main__":
    N, D, u, C, kb, j, e, M = s.symbols("N D u C kb j e M", positive=True)
    J = s.Function("J")
    L = kb * D**2 / N + 2 * C * D * u - C * N * (u * u + J(u * u))
    current = s.diff(L, u).subs(s.diff(J(u * u), u), 2 * u * j)
    root = s.solve(current, u)[0]
    assert s.simplify(root - D / (N * (1 + j))) == 0
    beta = kb + C / (1 + j)
    assert s.simplify(s.diff(L, D).subs(u, root) - 2 * D / N * beta) == 0
    r = 2 * M * (1 + e)
    f = s.sqrt(1 - 2 * M / r)
    acc = M / (r * r * f)
    d = M * (-4 * f / r - 2 * acc * beta)
    p = M * 2 * (1 - M / r) / (r * f)
    assert s.simplify(-p / d - (1 + 2 * e) / (4 * e + beta)) == 0
    assert s.simplify((p + d) / (2 * M * acc) - (1 - 2 * e - beta)) == 0
    print("scaled sigma, p:", s.factor(d), s.factor(p))
    print("near-horizon ratio:", s.factor(s.limit(-p / d, e, 0, dir="+")))
    # Maxwell plate energy -A, parallel pressure A, normal pressure -3A.
    # Trace-free contributions cannot match a shell with zero normal stress.
    assert s.simplify((-d + 2 * p) / (2 * M * acc) - (2 + 8 * e + beta)) == 0
    print("required trace / (2 M a):", s.factor((-d + 2 * p) / (2 * M * acc)))
    # Intrinsic conformal scalar on R x S^2, no finite local counterterms.
    assert s.zeta(-2, s.Rational(1, 2)).expand(func=True).simplify() == 0
    vacuum, radiation = s.symbols("vacuum radiation")
    mix = s.solve(
        [vacuum + radiation - d, -vacuum + radiation / 2 - p], (vacuum, radiation)
    )
    assert s.simplify(mix[radiation] - 2 * (p + d) / 3) == 0
    assert s.simplify(mix[vacuum] - (d - 2 * p) / 3) == 0
