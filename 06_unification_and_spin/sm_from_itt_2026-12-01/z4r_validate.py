"""Usage: python3 z4r_validate.py sms202.m CICY SYM NSAMPLE [--random] [--N n] [--nonR]
Part 1 (controls): known-answer controls for the certificate on CICY 6770.
Part 2 (witnesses): numerical witnesses for certificate rejections (CICY 6777, Gamma sym 1): for sampled rejected candidates,
find an explicit point of X fixed by Gamma, or an explicit singular point of X, with random complex coefficients."""
import sys, random
from z4r_screen import *
import z4r_screen as zs
if '--N' in sys.argv: set_mod(int(sys.argv[sys.argv.index('--N') + 1]))
NONR = '--nonR' in sys.argv   # witnesses for all non-identity rejections, not only R-candidates
from scipy.optimize import least_squares
cicys, models = load(sys.argv[1])
# ---- Part 1: known-answer controls (the u vectors below are mu_4 phases, so run them at N = 4) ----
_N = zs.MOD; set_mod(4)
G0 = Geom(cicys[6770], cicys[6770]['syms'][0]); orb0 = sorted(all_orbits(G0), key=len)
p1, p2 = G0.monos
cases = {
  'generic family (smooth, free: database)': [p1, p2],
  'g4 special family (hand Bertini: smooth, free)': families(G0, np.array([0,0,0,2,0,0,0])),
  'g5 special family (hand Bertini: smooth, free)': families(G0, np.array([0,0,0,0,2,0,0])),
  'p1 = x7^2*A (non-reduced: SINGULAR)': [[m for m in p1 if m[7] == 0], p2],
  'p2 = x10*(..) (reducible: SINGULAR)': [p1, [m for m in p2 if m[8] < 2]],
  'p1, p2 without x2,x4,x6 (cones over a fixed point: NOT FREE or SINGULAR)': [[m for m in p1 if m[1]+m[3]+m[5] == 0] or p1[:1], [m for m in p2 if m[1]+m[3]+m[5] == 0] or p2[:1]],
}
for k, fam in cases.items():
    print(f'{k:75s} sizes {[len(f) for f in fam]} -> {certificate(G0, fam, orb0)}')

set_mod(_N)
# ---- Part 2: witnesses ----
cy, sy = int(sys.argv[2]), int(sys.argv[3]); nsample = int(sys.argv[4])
G = Geom(cicys[cy], cicys[cy]['syms'][sy-1]); orb = sorted(all_orbits(G), key=len)
if '--random' in sys.argv:
    # draw random candidates instead of enumerating (large quotients): keep valid R-candidates only
    pts = coordinate_points(G); rs = np.random.default_rng(7); rows = []
    while len(rows) < 4000:
        u = rs.integers(0, zs.MOD, size=G.nU)
        fam = families(G, u)
        if any(not f for f in fam) or (not NONR and (np.dot(u, G.omega_form()) % zs.MOD) == 0) or not np.any(u): continue
        e = u[:G.nE]; kap = u[G.nE:]
        if all(any(f is not None and (np.dot(f, e) - kap[j]) % zs.MOD == 0 for j, f in enumerate(row)) for row in pts):
            rows.append(u)
    R = np.array(rows)
else:
    U = enumerate_candidates(G); om = (U @ np.array(G.omega_form())) % zs.MOD
    R = U[np.any(U != 0, axis=1)] if NONR else U[om != 0]
rng = np.random.default_rng(1)
def evalpoly(coef, monos, x):
    return sum(c * np.prod([x[v] ** a for v, a in enumerate(m) if a]) for c, m in zip(coef, monos))
def grad(coef, monos, x, v):
    s = 0
    for c, m in zip(coef, monos):
        if m[v] == 0: continue
        t = c * m[v] * x[v] ** (m[v] - 1)
        for w, a in enumerate(m):
            if w != v and a: t *= x[w] ** a
        s += t
    return s
def solve(eqs, nun, tries=40):
    best = None
    for _ in range(tries):
        z0 = rng.normal(size=2 * nun)
        f = lambda z: np.concatenate([[e(z[:nun] + 1j * z[nun:]).real, e(z[:nun] + 1j * z[nun:]).imag] for e in eqs]) if eqs else np.zeros(1)
        r = least_squares(f, z0, xtol=1e-15, ftol=1e-15, gtol=1e-15, max_nfev=4000)
        z = r.x[:nun] + 1j * r.x[nun:]
        if np.max(np.abs(f(r.x))) < 1e-10 and np.all(np.abs(z) > 1e-3) and np.all(np.abs(z) < 1e3):
            return z
    return None
stats = {}
idx = rng.permutation(len(R))
done = 0
for i in idx:
    u = R[i]; fam = families(G, u); ok, why = certificate(G, fam, orb)
    if ok: continue
    kind = why[0]
    if stats.get(kind, [0, 0])[0] >= nsample: continue
    Ts = why[1]; T = set(Ts)
    coef = [rng.normal(size=len(f)) + 1j * rng.normal(size=len(f)) for f in fam]
    # torus parametrisation of O_T: first T-coordinate of each factor = 1, others free
    free = []; fixed1 = []
    for sl in G.slices:
        tv = [v for v in sl if v in T]; fixed1.append(tv[0]); free += tv[1:]
    def point(z):
        x = np.zeros(G.nvar, dtype=complex)
        for v in fixed1: x[v] = 1
        for v, val in zip(free, z): x[v] = val
        return x
    if kind == 'fixed point':
        eqs = [(lambda z, j=j: evalpoly(coef[j], fam[j], point(z))) for j in range(G.K)]
        z = solve(eqs, len(free))
        found = z is not None
        if found:   # verify: all p_j vanish
            x = point(z); found = max(abs(evalpoly(coef[j], fam[j], x)) for j in range(G.K)) < 1e-8
    else:
        V, Cset = why[2], why[3]; out = [v for v in range(G.nvar) if v not in T]
        nc = len(Cset)
        eqs = [(lambda z, j=j: evalpoly(coef[j], fam[j], point(z[:len(free)]))) for j in range(G.K) if j not in V]
        def cvec(z): return np.concatenate([[1.0], z[len(free):len(free) + nc - 1]])
        for v in out:
            eqs.append(lambda z, v=v: sum(cvec(z)[ci] * grad(coef[j], fam[j], point(z[:len(free)]), v) for ci, j in enumerate(Cset)))
        z = solve(eqs, len(free) + nc - 1)
        found = False
        if z is not None:
            x = point(z[:len(free)])
            # full Jacobian in the affine chart where each factor's first T-coordinate is 1
            cols = [v for v in range(G.nvar) if v not in fixed1]
            J = np.array([[grad(coef[j], fam[j], x, v) for v in cols] for j in range(G.K)])
            on_X = max(abs(evalpoly(coef[j], fam[j], x)) for j in range(G.K)) < 1e-8
            sv = np.linalg.svd(J, compute_uv=False)
            found = on_X and sv[-1] / sv[0] < 1e-7
    s = stats.setdefault(kind, [0, 0]); s[0] += 1; s[1] += int(found)
    if all(stats.get(k, [0, 0])[0] >= nsample for k in ('fixed point', 'singular')): break
print(cy, sy, 'witnessed / sampled rejections:', stats)
