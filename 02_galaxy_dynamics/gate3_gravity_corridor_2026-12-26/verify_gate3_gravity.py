#!/usr/bin/env python3
"""
Gate 3 verifier: gravity, galaxies, solar system, GW170817, and clusters.

Stdlib only.  This script checks numerical algebra and inequality corridors; it
does not promote any interpolation function or screening witness to a derived
covariant theory.
"""

import math
import sys
from fractions import Fraction

# ---------------------------------------------------------------------------
# Receipt machinery
# ---------------------------------------------------------------------------

CHECKS = []
GROUPS = {}


def check(group, name, passed, detail):
    key = "{} | {}".format(group, name)
    CHECKS.append((group, name, bool(passed), detail))
    GROUPS[group] = GROUPS.get(group, 0) + 1
    print("{} {:<48s} {}".format("PASS" if passed else "FAIL", key, detail))


def relerr(a, b):
    if b == 0.0:
        return abs(a - b)
    return abs((a - b) / b)


def sci(x, digits=12):
    return ("{:." + str(digits) + "e}").format(x)


# ---------------------------------------------------------------------------
# Empirical/fixed numerical inputs
# ---------------------------------------------------------------------------

A0 = 1.2e-10                  # m s^-2, empirical input [E]
G = 6.67430e-11               # m^3 kg^-1 s^-2
M_SUN = 1.98847e30            # kg
AU = 149597870700.0           # m, exact SI definition
PC = (648000.0 / math.pi) * AU # m, exact geometrical parsec definition
KPC = 1.0e3 * PC
MPC = 1.0e6 * PC
R_SATURN = 9.54 * AU
G_N_SATURN = G * M_SUN / (R_SATURN * R_SATURN)
X_SATURN = G_N_SATURN / A0

CASSINI_GAMMA_BOUND = 2.3e-5
EPHEMERIS_SATURN_BOUND = 1.0e-8
GW170817_BOUND = 1.0e-15

# ---------------------------------------------------------------------------
# Interpolating functions and exact x/mu forms
# ---------------------------------------------------------------------------


def mu_simple(x):
    return x / (1.0 + x)


def mu_std(x):
    return x / math.sqrt(1.0 + x * x)


def mu_exp(x):
    # Stable form of 1 - exp(-x).
    return -math.expm1(-x)


def mu_n(x, n):
    # x/(1+x^n)^(1/n), evaluated in a small-x stable form.
    return x * math.exp(-math.log1p(x ** n) / n)


def ratio_btfr_simple(x):
    return 1.0 + x


def ratio_btfr_std(x):
    return math.sqrt(1.0 + x * x)


def ratio_btfr_exp(x):
    return x / (-math.expm1(-x))


def ratio_btfr_n(x, n):
    return math.exp(math.log1p(x ** n) / n)


def err_btfr_simple(x):
    return x


def err_btfr_std(x):
    # Stable exact form of sqrt(1+x^2)-1.
    return (x * x) / (math.sqrt(1.0 + x * x) + 1.0)


def err_btfr_exp(x):
    # The correction is O(x), so direct subtraction is accurate here.
    return ratio_btfr_exp(x) - 1.0


def err_btfr_n(x, n):
    # Stable exact form of exp(log1p(x^n)/n)-1.
    return math.expm1(math.log1p(x ** n) / n)


def make_family(key, label, mu, ratio, err, power, coeff, btfr_tol):
    return {
        "key": key,
        "label": label,
        "mu": mu,
        "ratio": ratio,
        "err": err,
        "power": power,
        "coeff": coeff,
        "btfr_tol": btfr_tol,
    }


FAMILIES = [
    make_family("simple", "mu_simple=x/(1+x)", mu_simple, ratio_btfr_simple, err_btfr_simple, 1, 1.0, 2.0e-6),
    make_family("std", "mu_std=x/sqrt(1+x^2)", mu_std, ratio_btfr_std, err_btfr_std, 2, 0.5, 2.0e-12),
    make_family("exp", "mu_exp=1-exp(-x)", mu_exp, ratio_btfr_exp, err_btfr_exp, 1, 0.5, 1.0e-6),
]
for n in (1, 2, 3, 4):
    FAMILIES.append(
        make_family(
            "n{}".format(n),
            "mu_n=x/(1+x^{0})^{{1/{0}}}, n={0}".format(n),
            lambda x, n=n: mu_n(x, n),
            lambda x, n=n: ratio_btfr_n(x, n),
            lambda x, n=n: err_btfr_n(x, n),
            n,
            1.0 / n,
            {1: 2.0e-6, 2: 2.0e-12, 3: 5.0e-12, 4: 5.0e-12}[n],
        )
    )


def solve_x_mu_eq_y(mu, y):
    """Solve x mu(x)=y for positive y by bisection on 0<x<1."""
    lo = 0.0
    hi = 1.0
    if mu(hi) * hi < y:
        raise ArithmeticError("test setup expects y<mu(1); got y={!r}".format(y))
    for _ in range(220):
        mid = 0.5 * (lo + hi)
        if mu(mid) * mid < y:
            lo = mid
        else:
            hi = mid
    return 0.5 * (lo + hi)


# ---------------------------------------------------------------------------
# Part (a): low-acceleration galactic regime and BTFR
# ---------------------------------------------------------------------------

print("GATE 3 GRAVITY CORRIDOR VERIFIER")
print("stdlib-only; all inequalities evaluated fresh in this process")

series_x = 1.0e-4
for fam in FAMILIES:
    mu = fam["mu"]
    ratio = fam["ratio"]

    direct = series_x / mu(series_x)
    exact = ratio(series_x)
    check(
        "A low-a/BTFR",
        fam["key"] + " exact x/mu identity",
        relerr(direct, exact) < 2.0e-13,
        "x/mu={:.15e}, closed={:.15e}".format(direct, exact),
    )

    err = fam["err"](series_x)
    predicted = fam["coeff"] * series_x ** fam["power"]
    series_ratio = err / predicted
    check(
        "A low-a/BTFR",
        fam["key"] + " deep-MOND series",
        abs(series_ratio - 1.0) < 2.0e-3,
        "err/(C x^p)={:.12f}, C={:.6g}, p={}".format(series_ratio, fam["coeff"], fam["power"]),
    )

    grid = [1.0e-8, 1.0e-6, 1.0e-4, 1.0e-2, 3.0e-1]
    fluxes = [x * mu(x) for x in grid]
    monotonic = all(fluxes[i + 1] > fluxes[i] for i in range(len(fluxes) - 1))
    check(
        "A low-a/BTFR",
        fam["key"] + " x*mu monotone root branch",
        monotonic,
        "x*mu increased over {} positive grid points".format(len(grid)),
    )

    y = 1.0e-12
    xroot = solve_x_mu_eq_y(mu, y)
    flux_residual = abs(xroot * mu(xroot) / y - 1.0)
    check(
        "A low-a/BTFR",
        fam["key"] + " inversion residual",
        flux_residual < 2.0e-13,
        "x={:.15e}, |x mu(x)/y-1|={:.3e}".format(xroot, flux_residual),
    )

    v_ratio = xroot * xroot / y
    ratio_identity = relerr(v_ratio, xroot / mu(xroot))
    check(
        "A low-a/BTFR",
        fam["key"] + " v^4/(GMa0)=x/mu",
        ratio_identity < 2.0e-13,
        "relerr={:.3e}, v^4/(GMa0)={:.15e}".format(ratio_identity, v_ratio),
    )

    check(
        "A low-a/BTFR",
        fam["key"] + " deep BTFR limit",
        abs(v_ratio - 1.0) < fam["btfr_tol"],
        "y=1e-12: v_f^4/(G M a0)-1={:+.15e}, tol={:.1e}".format(v_ratio - 1.0, fam["btfr_tol"]),
    )

# ---------------------------------------------------------------------------
# Part (b): Saturn/high-acceleration regime
# ---------------------------------------------------------------------------

check(
    "B Saturn/PPN",
    "input scale reproduction",
    abs(G_N_SATURN / 6.5e-5 - 1.0) < 0.01 and 5.3e5 < X_SATURN < 5.55e5,
    "g_N={:.15e} m/s^2, x={:.12f}".format(G_N_SATURN, X_SATURN),
)


def delta_n_exact(x, n):
    # delta=(1-mu_n)/mu_n=(1+x^-n)^(1/n)-1; stable for tiny z.
    z = x ** (-n)
    return math.expm1(math.log1p(z) / n)


def delta_exp_exact_moderate(x):
    # Exact closed form 1/(exp(x)-1), used only where exp(x) is representable.
    return 1.0 / math.expm1(x)


x_formula_test = 3.0
for n in (1, 2, 3, 4):
    mu_direct = mu_n(x_formula_test, n)
    delta_direct = (1.0 - mu_direct) / mu_direct
    delta_exact = delta_n_exact(x_formula_test, n)
    check(
        "B Saturn/PPN",
        "n{} high-x exact transform".format(n),
        relerr(delta_direct, delta_exact) < 2.0e-13,
        "direct={:.15e}, exact={:.15e}".format(delta_direct, delta_exact),
    )

mu_e = mu_exp(x_formula_test)
delta_e_direct = (1.0 - mu_e) / mu_e
delta_e_exact = delta_exp_exact_moderate(x_formula_test)
check(
    "B Saturn/PPN",
    "exp high-x exact transform",
    relerr(delta_e_direct, delta_e_exact) < 2.0e-13,
    "direct={:.15e}, exact=1/(e^x-1)={:.15e}".format(delta_e_direct, delta_e_exact),
)

saturn_results = {}
for n in (1, 2, 3, 4):
    delta = delta_n_exact(X_SATURN, n)
    gamma_eff = 2.0 * delta / (1.0 + delta)
    cassini_margin = CASSINI_GAMMA_BOUND / gamma_eff
    ephemeris_margin = EPHEMERIS_SATURN_BOUND / delta
    saturn_results[n] = {
        "delta": delta,
        "gamma_eff": gamma_eff,
        "cassini_margin": cassini_margin,
        "ephemeris_margin": ephemeris_margin,
    }

# Exact identities and expected numerical scales.
check(
    "B Saturn/PPN",
    "n=1 delta exactly 1/x",
    relerr(saturn_results[1]["delta"], 1.0 / X_SATURN) < 2.0e-13,
    "delta={:.15e}, 1/x={:.15e}".format(saturn_results[1]["delta"], 1.0 / X_SATURN),
)
check(
    "B Saturn/PPN",
    "n=1 numerical scale",
    1.83e-6 < saturn_results[1]["delta"] < 1.86e-6,
    "delta={:.15e}".format(saturn_results[1]["delta"]),
)
check(
    "B Saturn/PPN",
    "n=2 numerical scale",
    1.69e-12 < saturn_results[2]["delta"] < 1.71e-12,
    "delta={:.15e}".format(saturn_results[2]["delta"]),
)
mu_std_formula_test = mu_std(x_formula_test)
delta_std_direct = (1.0 - mu_std_formula_test) / mu_std_formula_test
check(
    "B Saturn/PPN",
    "n=2 equals mu_std",
    relerr(delta_std_direct, delta_n_exact(x_formula_test, 2)) < 2.0e-13,
    "direct mu_std delta at x=3: {:.15e}; exact n=2 transform: {:.15e}".format(
        delta_std_direct, delta_n_exact(x_formula_test, 2)
    ),
)

for n in (1, 2, 3, 4):
    res = saturn_results[n]
    asymptotic = X_SATURN ** (-n) / n
    # For n=1 the identity is exact; for n>=2 the next term is negligible at Saturn.
    check(
        "B Saturn/PPN",
        "n{} asymptotic control".format(n),
        abs(res["delta"] / asymptotic - 1.0) < 1.0e-8,
        "delta={:.15e}, x^-n/n={:.15e}".format(res["delta"], asymptotic),
    )

# Cassini proxy: in a massless Brans-Dicke-like normalization, if the scalar
# fractional force is delta=alpha^2, then |gamma-1|=2 alpha^2/(1+alpha^2).
# This is a screening proxy, not a replacement for a covariant PPN solution.
check(
    "B Saturn/PPN",
    "n=1 Cassini proxy margin",
    6.0 < saturn_results[1]["cassini_margin"] < 6.5,
    "margin={:.12f}x, gamma_eff={:.15e}".format(
        saturn_results[1]["cassini_margin"], saturn_results[1]["gamma_eff"]
    ),
)

violation_factor_n1 = 1.0 / saturn_results[1]["ephemeris_margin"]
check(
    "B Saturn/PPN",
    "n=1 Saturn ephemeris failure",
    saturn_results[1]["ephemeris_margin"] < 1.0 and 180.0 < violation_factor_n1 < 190.0,
    "bound/delta={:.12f}; violation factor={:.12f}x".format(
        saturn_results[1]["ephemeris_margin"], violation_factor_n1
    ),
)

for n in (2, 3, 4):
    res = saturn_results[n]
    check(
        "B Saturn/PPN",
        "n{} ephemeris >3 orders margin".format(n),
        res["ephemeris_margin"] > 1.0e3,
        "margin={:.12e}x, delta={:.15e}".format(res["ephemeris_margin"], res["delta"]),
    )
    check(
        "B Saturn/PPN",
        "n{} Cassini proxy wide margin".format(n),
        res["cassini_margin"] > 1.0e3,
        "margin={:.12e}x, gamma_eff={:.15e}".format(res["cassini_margin"], res["gamma_eff"]),
    )

# Exponential-family exact result is delta=1/(e^x-1).  At x=5.43e5 it is far
# below double underflow; bound its logarithm rigorously instead of printing a
# spurious exact zero.
log10_exp_nominal = -X_SATURN / math.log(10.0)
# For x>ln2: e^-x < 1/(e^x-1) < 2e^-x, hence the exact log lies in the open
# interval [nominal, nominal+log10(2)).  The correction is physically irrelevant
# but mathematically nonzero.
log10_exp_upper = log10_exp_nominal + math.log10(2.0)
log10_ephemeris_margin_exp_min = math.log10(EPHEMERIS_SATURN_BOUND) - log10_exp_upper
check(
    "B Saturn/PPN",
    "exp ephemeris enormous margin",
    log10_ephemeris_margin_exp_min > 1.0e5,
    "delta=1/(e^x-1), log10(delta) in [{:.6f},{:.6f}); log10 ephemeris margin > {:.6f}".format(
        log10_exp_nominal, log10_exp_upper, log10_ephemeris_margin_exp_min
    ),
)
check(
    "B Saturn/PPN",
    "exp mathematically nonzero",
    log10_exp_nominal < -2.0e5,
    "not zero: log10(delta) approximately {:.6f}".format(log10_exp_nominal),
)

# ---------------------------------------------------------------------------
# Part (c): GW170817 tensor-speed gate
# ---------------------------------------------------------------------------


def horndeski_tensor_coeffs(G4, G4X, G5X, G5phi, X, H, phidot, phiddot):
    # Kobayashi review conventions: X=-1/2 g^{mn} phi_m phi_n, hence positive
    # dot(phi)^2/2 on a homogeneous FLRW background.
    GT = 2.0 * (G4 - 2.0 * X * G4X - X * (H * phidot * G5X - G5phi))
    FT = 2.0 * (G4 - X * (phiddot * G5X + G5phi))
    return FT, GT


# Arbitrary nonzero background values: the cancellation must be structural.
bg = {"G4": 0.61, "X": 0.013, "H": 2.7e-3, "phidot": 0.17, "phiddot": 4.1e-4}
FT0, GT0 = horndeski_tensor_coeffs(bg["G4"], 0.0, 0.0, 0.0, bg["X"], bg["H"], bg["phidot"], bg["phiddot"])
check(
    "C GW170817",
    "Horndeski luminal structural condition",
    FT0 == GT0 and FT0 / GT0 == 1.0,
    "G4X=0,G5=0 => F_T/G_T-1={:.3e}".format(FT0 / GT0 - 1.0),
)

# The literature's weaker exact statement is G5 constant.  Check it separately;
# the Gate-3 corridor uses the stricter prompt condition G5=0.
FTc, GTc = horndeski_tensor_coeffs(bg["G4"], 0.0, 0.0, 0.0, bg["X"], bg["H"], bg["phidot"], bg["phiddot"])
check(
    "C GW170817",
    "constant-G5 sufficient condition",
    FTc / GTc == 1.0,
    "G5 constant => all G5 derivatives zero; c_T^2={:.17f}".format(FTc / GTc),
)

# A nonzero G4X witness.  For these values q=2 X G4X/G4 = 1e-12.
G4X_witness = 1.0e-12
FTv, GTv = horndeski_tensor_coeffs(0.5, G4X_witness, 0.0, 0.0, 0.25, bg["H"], bg["phidot"], bg["phiddot"])
c2_witness = FTv / GTv
c_dev_witness = 1.0 / math.sqrt(c2_witness) - 1.0 if c2_witness > 0.0 else math.inf
# Recompute stably from q = 2 X G4X/G4, where c_T=(1-q)^(-1/2).
q_witness = 2.0 * 0.25 * G4X_witness / 0.5
s_witness = math.sqrt(1.0 - q_witness)
c_dev_witness_stable = q_witness / (s_witness * (1.0 + s_witness))
check(
    "C GW170817",
    "nonzero G4X violates gate",
    abs(c_dev_witness_stable) > GW170817_BOUND,
    "q=2XG4X/G4=1e-12 gives |c_T/c-1|={:.15e} ({:.1f}x bound)".format(
        abs(c_dev_witness_stable), abs(c_dev_witness_stable) / GW170817_BOUND
    ),
)

# Disformal metric.  With tilde(g)=A g+B dphi dphi and homogeneous scalar,
# photons on tilde(g) and tensors on g have relative speed squared
# c_T^2/c_gamma^2=A/(A-2BX).  Define u=2BX/A=B phidot^2/A.
def disformal_ct_minus_one(u):
    z = 1.0 - u
    if z <= 0.0:
        return math.inf
    s = math.sqrt(z)
    # Algebraically exact but numerically stable form of (1-u)^(-1/2)-1.
    return u / (s * (1.0 + s))


check(
    "C GW170817",
    "disformal B=0 luminal identity",
    disformal_ct_minus_one(0.0) == 0.0,
    "u=B phidot^2/A=0 => c_T/c-1=0 exactly",
)

dGW = GW170817_BOUND
u_upper = (2.0 * dGW + dGW * dGW) / ((1.0 + dGW) ** 2)
u_lower = (-2.0 * dGW + dGW * dGW) / ((1.0 - dGW) ** 2)
check(
    "C GW170817",
    "disformal exact positive window",
    relerr(u_upper, 2.0e-15) < 2.0e-3,
    "u_max=(2d+d^2)/(1+d)^2={:.15e}".format(u_upper),
)
check(
    "C GW170817",
    "disformal exact negative window",
    relerr(u_lower, -2.0e-15) < 2.0e-3,
    "u_min=(-2d+d^2)/(1-d)^2={:.15e}".format(u_lower),
)
check(
    "C GW170817",
    "disformal endpoint consistency",
    abs(disformal_ct_minus_one(u_upper)) <= dGW * (1.0 + 1e-12)
    and abs(disformal_ct_minus_one(u_lower)) <= dGW * (1.0 + 1e-12),
    "endpoint deviations: {:+.3e}, {:+.3e}".format(
        disformal_ct_minus_one(u_lower), disformal_ct_minus_one(u_upper)
    ),
)

for u_test, expect_pass in ((1.0e-16, True), (1.0e-12, False), (1.0e-6, False), (0.1, False)):
    dev = disformal_ct_minus_one(u_test)
    check(
        "C GW170817",
        "disformal u={:.0e} gate".format(u_test),
        (abs(dev) < dGW) == expect_pass,
        "|c_T/c-1|={:.15e}, pass={}".format(abs(dev), abs(dev) < dGW),
    )

planck_rate_threshold = math.sqrt(u_upper)
check(
    "C GW170817",
    "Planck-suppressed B tuning threshold",
    relerr(planck_rate_threshold, 4.472135955e-8) < 1.0e-6,
    "if |B|=1/Mpl^2,A=1: |dotphi|/Mpl^2 < {:.12e}".format(planck_rate_threshold),
)
check(
    "C GW170817",
    "order-one disformal degeneracy witness",
    math.isinf(disformal_ct_minus_one(1.0)),
    "u=1 makes the effective tensor time kinetic coefficient singular",
)

# ---------------------------------------------------------------------------
# Part (d): cluster closure versus Saturn and galaxy constraints
# ---------------------------------------------------------------------------

R_CLUSTER = 1.96
EPS_CLUSTER_REQ = R_CLUSTER - 1.0
EPS_GALAXY_MAX = 1.0e-2
EPS_SATURN_MAX = EPHEMERIS_SATURN_BOUND
R_GALAXY = 10.0 * KPC
R_CLUSTER_RADIUS = 1.0 * MPC

ratio_cluster_galaxy = R_CLUSTER_RADIUS / R_GALAXY
ratio_cluster_saturn = R_CLUSTER_RADIUS / R_SATURN
contrast_need_galaxy = EPS_CLUSTER_REQ / EPS_GALAXY_MAX
contrast_need_saturn = EPS_CLUSTER_REQ / EPS_SATURN_MAX

check(
    "D clusters",
    "input scale ratios",
    relerr(ratio_cluster_galaxy, 100.0) < 1e-12 and ratio_cluster_saturn > 2.1e10,
    "r_cl/r_gal={:.12f}, r_cl/r_Saturn={:.12e}".format(ratio_cluster_galaxy, ratio_cluster_saturn),
)
check(
    "D clusters",
    "required screening contrasts",
    relerr(contrast_need_galaxy, 96.0) < 1e-14 and relerr(contrast_need_saturn, 9.6e7) < 1e-14,
    "S(1 Mpc)/S(10 kpc)>={:.12f}, S(1 Mpc)/S(Saturn)>={:.12e}".format(
        contrast_need_galaxy, contrast_need_saturn
    ),
)

# The conversion of a *mass* discrepancy into a required *extra acceleration*
# is interpolation-law dependent.  The conservative corridor above uses the
# linear upper normalization R-1=0.96.  As a concrete nonlinear reference,
# solve the n=2 algebraic relation exactly.  For y=x^2/sqrt(1+x^2), z=x^2
# obeys z^2-y^2 z-y^2=0.
def solve_x_n2_exact(y):
    y2 = y * y
    z = 0.5 * (y2 + math.sqrt(y2 * y2 + 4.0 * y2))
    return math.sqrt(z)


nonlinear_fractions = []
expected_nonlinear = {
    1.0: 0.6268281012995329,
    2.0: 0.8181591244841258,
    3.0: 0.8881718497783828,
}
for x0 in (1.0, 2.0, 3.0):
    y0 = x0 * mu_n(x0, 2)
    x_scaled = solve_x_n2_exact(R_CLUSTER * y0)
    fractional_extra = x_scaled / x0 - 1.0
    nonlinear_fractions.append(fractional_extra)
    inversion_residual = abs(x_scaled * mu_n(x_scaled, 2) / (R_CLUSTER * y0) - 1.0)
    check(
        "D clusters",
        "nonlinear mass-force conversion x={:.0f}".format(x0),
        inversion_residual < 2.0e-13 and relerr(fractional_extra, expected_nonlinear[x0]) < 1.0e-12,
        "n=2 reference: extra fraction={:.15f}, inversion residual={:.3e}".format(
            fractional_extra, inversion_residual
        ),
    )

deep_mond_fraction = math.sqrt(R_CLUSTER) - 1.0
check(
    "D clusters",
    "deep-MOND mass-force conversion",
    relerr(deep_mond_fraction, 0.4) < 1.0e-14,
    "deep limit sqrt(R)-1={:.15f}".format(deep_mond_fraction),
)
min_nonlinear_galaxy_contrast = min(nonlinear_fractions + [deep_mond_fraction]) / EPS_GALAXY_MAX
check(
    "D clusters",
    "Yukawa no-go independent of nonlinear normalization",
    min_nonlinear_galaxy_contrast > 1.0,
    "lowest alternative fraction {:.3f} still requires contrast {:.6f}>1".format(
        min(nonlinear_fractions + [deep_mond_fraction]), min_nonlinear_galaxy_contrast
    ),
)


def yukawa_shape(q):
    # Point-source massive-scalar force shape relative to its q=0 normalization:
    # (1+q) exp(-q), q=m r.
    return (1.0 + q) * math.exp(-q)


# Exact proof diagnostic: for rho=r_cl/r_gal=100 and z=m r_gal,
# C_Y(z)=Y(100z)/Y(z), log C=-99z+ln(1+100z)-ln(1+z).
# Its second derivative numerator over positive denominators is -9999-19800 z.
z_grid = [0.0, 1.0e-6, 1.0e-3, 0.1, 1.0, 10.0, 100.0]
contrasts = []
log_contrast_derivative_at_zero = -99.0 + 100.0 / (1.0 + 0.0) - 1.0 / (1.0 + 0.0)
check(
    "D clusters",
    "Yukawa log-contrast initial slope",
    log_contrast_derivative_at_zero == 0.0,
    "L'(0)=-99+100-1={:.1f}".format(log_contrast_derivative_at_zero),
)
for z in z_grid:
    if z == 0.0:
        contrast = 1.0
    else:
        contrast = yukawa_shape(100.0 * z) / yukawa_shape(z)
    contrasts.append(contrast)
    second_numerator = -9999.0 - 19800.0 * z
    check(
        "D clusters",
        "Yukawa concavity z={:.0e}".format(z),
        second_numerator < 0.0,
        "-9999-19800z={:.6f}".format(second_numerator),
    )

check(
    "D clusters",
    "Yukawa maximum contrast",
    max(contrasts) == 1.0 and all(c <= 1.0 for c in contrasts),
    "max sampled C_Y={:.12f}; exact z=0 maximum is 1".format(max(contrasts)),
)
for z, contrast in zip(z_grid[1:], contrasts[1:]):
    check(
        "D clusters",
        "Yukawa contrast decreasing z={:.0e}".format(z),
        contrast < 1.0,
        "C_Y={:.15e}".format(contrast),
    )
check(
    "D clusters",
    "single Yukawa cannot close cluster residual",
    max(contrasts) < contrast_need_galaxy,
    "required contrast {:.1f}; massless-limit maximum {:.1f}; shortfall {:.1f}x".format(
        contrast_need_galaxy, max(contrasts), contrast_need_galaxy / max(contrasts)
    ),
)

# Minimal explicit mathematical witness for the contrast corridor.  This is
# not a derived scalar action; it demonstrates the steepness any activation
# function must possess.  r0 is the geometric mean of 10 kpc and 1 Mpc.
R0_WITNESS = 100.0 * KPC
K_WITNESS = 2.0
A_WITNESS = Fraction(606, 625)  # exactly 0.9696 = 6*101/625


def logistic_witness_shape(r):
    # r^2/(r^2+r0^2), evaluated stably by scaling through t=r/r0.
    t = r / R0_WITNESS
    t2 = t * t
    return t2 / (1.0 + t2)


def logistic_witness_eps(r):
    return float(A_WITNESS) * logistic_witness_shape(r)


eps_witness_cluster = logistic_witness_eps(R_CLUSTER_RADIUS)
eps_witness_galaxy = logistic_witness_eps(R_GALAXY)
eps_witness_saturn = logistic_witness_eps(R_SATURN)
shape_ratio_witness = logistic_witness_shape(R_CLUSTER_RADIUS) / logistic_witness_shape(R_GALAXY)

check(
    "D clusters",
    "logistic witness amplitude exact rational",
    A_WITNESS == Fraction(606, 625) and float(A_WITNESS) == 0.9696,
    "A=606/625=0.9696",
)
check(
    "D clusters",
    "logistic witness cluster exact closure",
    relerr(eps_witness_cluster, 0.96) < 1e-14,
    "epsilon(1 Mpc)={:.15f}".format(eps_witness_cluster),
)
check(
    "D clusters",
    "logistic witness galaxy suppression",
    relerr(eps_witness_galaxy, 0.0096) < 1e-14 and eps_witness_galaxy < EPS_GALAXY_MAX,
    "epsilon(10 kpc)={:.15f}".format(eps_witness_galaxy),
)
check(
    "D clusters",
    "logistic witness Saturn suppression",
    eps_witness_saturn < EPS_SATURN_MAX,
    "epsilon(Saturn)={:.15e}, margin={:.12e}x".format(
        eps_witness_saturn, EPS_SATURN_MAX / eps_witness_saturn
    ),
)
check(
    "D clusters",
    "logistic witness exact contrast",
    relerr(shape_ratio_witness, 100.0) < 1e-12,
    "shape contrast S_cl/S_gal={:.12f}".format(shape_ratio_witness),
)

k_min_geometric = 2.0 * math.log(contrast_need_galaxy) / math.log(ratio_cluster_galaxy)
check(
    "D clusters",
    "geometric-logistic minimum steepness",
    relerr(k_min_geometric, 1.9822712330395684) < 1e-12,
    "k_min=2 ln(96)/ln(100)={:.15f}".format(k_min_geometric),
)

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------

failed = [c for c in CHECKS if not c[2]]
print("\nGROUP COUNTS")
for group in sorted(GROUPS):
    total = sum(1 for c in CHECKS if c[0] == group)
    passed = sum(1 for c in CHECKS if c[0] == group and c[2])
    print("{}: {}/{}".format(group, passed, total))

print("\nKEY NUMBERS")
print("x_Saturn = {:.15f}".format(X_SATURN))
for n in (1, 2, 3, 4):
    res = saturn_results[n]
    print(
        "n={}: delta={:.15e}, gamma_eff={:.15e}, Cassini margin={:.12e}x, ephemeris margin={:.12e}x".format(
            n, res["delta"], res["gamma_eff"], res["cassini_margin"], res["ephemeris_margin"]
        )
    )
print("exp: delta=1/(e^x-1), approximate log10(delta)={:.6f}".format(log10_exp_nominal))
print("GW disformal window: {:.15e} < u < {:.15e}".format(u_lower, u_upper))
print(
    "Cluster contrasts required: galaxy {:.1f}, Saturn {:.1e}; Yukawa max {:.1f}".format(
        contrast_need_galaxy, contrast_need_saturn, max(contrasts)
    )
)
print(
    "Witness epsilons: cluster {:.12f}, galaxy {:.12f}, Saturn {:.15e}".format(
        eps_witness_cluster, eps_witness_galaxy, eps_witness_saturn
    )
)

if failed:
    print("\nSUMMARY: {}/{} checks passed; {} FAILED".format(len(CHECKS) - len(failed), len(CHECKS), len(failed)))
    for group, name, _, detail in failed:
        print("FAILED: {} | {} | {}".format(group, name, detail))
    sys.exit(1)

print("\nSUMMARY: {}/{} checks passed; 0 failed".format(len(CHECKS), len(CHECKS)))
print("VERDICT: corridor arithmetic PASS; covariant action and physical screening realization remain open")
sys.exit(0)
