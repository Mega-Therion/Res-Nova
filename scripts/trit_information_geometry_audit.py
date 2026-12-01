#!/usr/bin/env python3
"""Reproducible algebra audit for the Wheeler–Wootters–Trit bridge.

This script verifies finite/algebraic identities only. It does NOT derive a
complex Hilbert space, the Born rule, physical chirality, gravity, or a mass
spectrum from balanced ternary.

Requirements: Python 3.10+, SymPy 1.12+.
"""
from __future__ import annotations

import itertools
import json
import mpmath as mp
import sympy as sp

RESULTS: dict[str, object] = {
    "scope": "algebraic/computational identities; no physical derivation claimed",
    "checks": {},
}


def check(name: str, condition: bool, detail: str = "") -> None:
    RESULTS["checks"][name] = {"pass": bool(condition), "detail": detail}  # type: ignore[index]
    if not condition:
        raise AssertionError(f"{name}: {detail}")


# 1. Balanced-trit arithmetic and the reflection/translation group.
T = (0, 1, 2)  # residues corresponding to labels 0,+1,-1 (label order is conventional)


def r(t: int) -> int:
    return (t + 1) % 3


def s(t: int) -> int:
    return (-t) % 3


def compose(f, g):
    return lambda t: f(g(t))


id_map = lambda t: t
r2 = compose(r, r)
r3 = compose(r, r2)
srs = compose(s, compose(r, s))
r_inv = lambda t: (t - 1) % 3
perms = set()
for k in range(3):
    rk = [id_map, r, r2][k]
    for eps in (False, True):
        f = compose(rk, s) if eps else rk
        perms.add(tuple(f(t) for t in T))
check("trit_rotation_order_3", all(r3(t) == t for t in T), "r(t)=t+1 mod 3")
check("trit_reflection_involution", all(s(s(t)) == t for t in T), "s(t)=-t mod 3")
check("S3_dihedral_relation", all(srs(t) == r_inv(t) for t in T), "s r s = r^{-1}")
check("S3_group_has_six_permutations", len(perms) == 6, f"generated permutation count={len(perms)}")

# 2. The permutation representation R^3 = singlet + doublet.
I3 = sp.eye(3)
J3 = sp.ones(3, 3)
P_singlet = J3 / 3
P_doublet = I3 - P_singlet
check(
    "S3_singlet_projector",
    P_singlet**2 == P_singlet and P_singlet.T == P_singlet,
    "P1 = (1/3) 11^T",
)
check(
    "S3_doublet_projector",
    P_doublet**2 == P_doublet and P_singlet * P_doublet == sp.zeros(3),
    "P2 = I-P1; orthogonal rank-2 complement",
)

# An S3-invariant real symmetric mass-squared toy operator is aI+bJ.
a, b = sp.symbols("a b", real=True)
M = a * I3 + b * J3
checks_commute = []
for perm in itertools.permutations(range(3)):
    P = sp.zeros(3)
    for i, j in enumerate(perm):
        P[j, i] = 1
    checks_commute.append(sp.simplify(P * M * P.T - M) == sp.zeros(3))
check(
    "S3_invariant_operator_commutes",
    all(checks_commute),
    "M=aI+bJ commutes with all six permutation matrices",
)
check(
    "S3_invariant_operator_has_doublet_degeneracy",
    sp.simplify((M * P_doublet) - a * P_doublet) == sp.zeros(3),
    "eigenvalue a on the two-dimensional standard irrep; singlet eigenvalue a+3b",
)

# Conversely solve the commutant of the full permutation representation.
xx = sp.Matrix(3, 3, lambda i, j: sp.symbols(f"c{i}{j}"))
comm_eqs = []
for perm in itertools.permutations(range(3)):
    P = sp.zeros(3)
    for i, j in enumerate(perm):
        P[j, i] = 1
    diff = P * xx * P.T - xx
    comm_eqs.extend(list(diff))
comm_solution = sp.linsolve(comm_eqs, list(xx))
sol_tuple = next(iter(comm_solution))
commutant_form = sp.simplify(sp.Matrix(3, 3, lambda i, j: sol_tuple[3 * i + j]))
all_diag_equal = (
    sp.simplify(commutant_form[0, 0] - commutant_form[1, 1]) == 0
    and sp.simplify(commutant_form[1, 1] - commutant_form[2, 2]) == 0
)
all_offdiag_equal = all(
    sp.simplify(commutant_form[i, j] - commutant_form[k, l]) == 0
    for (i, j), (k, l) in [
        ((0, 1), (0, 2)),
        ((0, 1), (1, 0)),
        ((0, 1), (1, 2)),
        ((0, 1), (2, 0)),
        ((0, 1), (2, 1)),
    ]
)
check(
    "full_S3_commutant_is_aI_plus_bJ",
    all_diag_equal and all_offdiag_equal,
    "solving PXP^T=X for all six permutations forces one diagonal value and one off-diagonal value",
)

# 3. SO(3) rotation spectrum: complex eigenvalues arise after choosing a continuous angle.
th, lam = sp.symbols("theta lambda", real=True)
Rz = sp.Matrix(
    [
        [sp.cos(th), -sp.sin(th), 0],
        [sp.sin(th), sp.cos(th), 0],
        [0, 0, 1],
    ]
)
char = sp.factor((lam * I3 - Rz).det())
expected_char = (lam - 1) * (lam**2 - 2 * sp.cos(th) * lam + 1)
check(
    "SO3_rotation_characteristic_polynomial",
    sp.trigsimp(char - expected_char) == 0,
    "det(lambda I-Rz)=(lambda-1)(lambda^2-2 cos(theta)lambda+1)",
)
# The quadratic roots are exp(+/- i theta); this is an operator spectrum,
# not a derivation of a physical complex state space.

# 3b. Two-channel OR: the probability identity and its independence condition.
theta, rho = sp.symbols("theta rho", real=True)
intersection = theta**2 + rho * theta * (1 - theta)
or_probability = sp.simplify(2 * theta - intersection)
expected_or = theta * (2 - theta) - rho * theta * (1 - theta)
check(
    "two_channel_OR_correlation_formula",
    sp.simplify(or_probability - expected_or) == 0,
    "P(L or R)=theta(2-theta)-rho theta(1-theta); rho=0 independent, rho=1 perfectly correlated",
)
check(
    "two_channel_OR_independent",
    sp.simplify(or_probability.subs(rho, 0) - theta * (2 - theta)) == 0,
    "independence is needed for the theta(2-theta) ceiling",
)
check(
    "two_channel_OR_correlated",
    sp.simplify(or_probability.subs(rho, 1) - theta) == 0,
    "perfectly shared hold events reduce to one channel",
)

# 4. Classical Fisher-Rao geometry of a categorical trit distribution.
p1, p2 = sp.symbols("p1 p2", positive=True)
p3 = 1 - p1 - p2
probabilities = [p1, p2, p3]
coords = [p1, p2]
G = sp.Matrix(
    2,
    2,
    lambda i, j: sp.simplify(
        sum(
            sp.diff(pk, coords[i]) * sp.diff(pk, coords[j]) / pk
            for pk in probabilities
        )
    ),
)
# q_i=2 sqrt(p_i); the Euclidean metric in q is the Fisher-Rao metric in p.
Qemb = [2 * sp.sqrt(pk) for pk in probabilities]
Gemb = sp.Matrix(
    2,
    2,
    lambda i, j: sp.simplify(
        sum(sp.diff(qk, coords[i]) * sp.diff(qk, coords[j]) for qk in Qemb)
    ),
)
check(
    "categorical_trit_Fisher_Rao_square_root_embedding",
    all(sp.simplify(G[i, j] - Gemb[i, j]) == 0 for i in range(2) for j in range(2)),
    "sum_i dp_i^2/p_i = sum_i d(2 sqrt(p_i))^2; positive simplex maps to positive octant of S^2 radius 2",
)

# 4b. A single trit measurement cannot reveal qutrit relative phases.
# This is an example inside standard complex qutrit quantum mechanics; it
# demonstrates the information deficit of one context, not a derivation of QM.
omega = (-1 + sp.sqrt(3) * sp.I) / 2
F3 = sp.Matrix(
    [[1, 1, 1], [1, omega, omega**2], [1, omega**2, omega]]
) / sp.sqrt(3)
psi_a = sp.Matrix([1, 1, 1]) / sp.sqrt(3)
psi_b = sp.Matrix([1, 1, -1]) / sp.sqrt(3)
p_comp_a = [sp.simplify(sp.expand_complex(z * sp.conjugate(z))) for z in psi_a]
p_comp_b = [sp.simplify(sp.expand_complex(z * sp.conjugate(z))) for z in psi_b]
p_fourier_a = [
    sp.simplify(sp.expand_complex(z * sp.conjugate(z)))
    for z in F3.conjugate().T * psi_a
]
p_fourier_b = [
    sp.simplify(sp.expand_complex(z * sp.conjugate(z)))
    for z in F3.conjugate().T * psi_b
]
check(
    "qutrit_single_trit_context_cannot_resolve_phase",
    p_comp_a == p_comp_b == [sp.Rational(1, 3)] * 3,
    "distinct pure states (1,1,1)/sqrt(3) and (1,1,-1)/sqrt(3) have the same one-context trit probabilities",
)
check(
    "qutrit_phase_sensitive_fourier_context_distinguishes",
    p_fourier_a == [sp.Integer(1), sp.Integer(0), sp.Integer(0)]
    and p_fourier_b == [sp.Rational(1, 9), sp.Rational(4, 9), sp.Rational(4, 9)],
    "a second, phase-sensitive Fourier context distinguishes the states; that context must itself be physically specified or derived",
)
check(
    "qutrit_state_space_parameter_count",
    (3**2 - 1) == 8 and (2 * 3 - 2) == 4,
    "a qutrit density matrix has 8 real parameters; pure rays CP^2 have 4; one three-outcome PVM gives only 2 independent probabilities",
)

# 5. Two different binary observation models built from live mu_std(x).
x = sp.symbols("x", real=True)
mu_std = x / sp.sqrt(1 + x**2)
dmu = sp.diff(mu_std, x)

# Model A: symmetric +/-1 readout, with P(+/-|x)=(1 +/- mu_std(x))/2.
g_std = sp.simplify(dmu**2 / (1 - mu_std**2))
alpha = sp.atan(x)
check(
    "mu_std_binary_model_classical_Fisher_metric",
    sp.simplify(g_std - 1 / (1 + x**2) ** 2) == 0,
    f"g_xx={sp.simplify(g_std)} for assumed binary outcomes P(+/-|x)=(1 +/- mu_std(x))/2",
)
check(
    "mu_std_Fisher_arc_coordinate",
    sp.simplify(sp.diff(alpha, x) ** 2 - g_std) == 0,
    "alpha=atan(x), so g_xx dx^2=dalpha^2; at x=1, alpha=pi/4 and mu_std=1/sqrt(2)",
)

# Model B: hold/drift readout, with P(hold|x)=mu_std(x).
g_hold = sp.simplify(dmu**2 / (mu_std * (1 - mu_std)))
phi_hold = 2 * sp.asin(sp.sqrt(mu_std))
check(
    "mu_std_hold_drift_Fisher_metric",
    sp.simplify(
        g_hold - (sp.sqrt(1 + x**2) + x) / (x * (1 + x**2) ** 2)
    )
    == 0,
    "if P(hold|x)=mu_std(x), then g_xx=mu_prime^2/[mu(1-mu)]; this differs from the symmetric +/- readout metric",
)
check(
    "mu_std_hold_drift_Fisher_coordinate",
    sp.simplify(sp.diff(phi_hold, x) ** 2 - g_hold) == 0,
    "Bernoulli Fisher line element is dphi^2 with phi=2 asin(sqrt(mu_std))",
)

# 6. Live-branch Hamilgrangian-style decomposition.
F_std = (x * sp.sqrt(1 + x**2) - sp.asinh(x)) / 2
H_std = x**2 / 2
L_corr_std = sp.simplify(H_std - F_std)
F_std_prime = sp.simplify(sp.diff(F_std, x))
check(
    "live_mu_std_AQUAL_primitive",
    sp.simplify(F_std_prime - x * mu_std) == 0,
    "F_std=1/2[x sqrt(1+x^2)-asinh(x)] gives F_std_prime=x mu_std",
)
check(
    "live_Hamilgrangian_decomposition_identity",
    sp.simplify(H_std - L_corr_std - F_std) == 0,
    "F_std = H_std - L_corr_std, H_std=x^2/2; this preserves the two-channel algebra on the live branch",
)
check(
    "live_correction_channel_positive",
    sp.simplify(
        sp.diff(L_corr_std, x) - x * (1 - x / sp.sqrt(1 + x**2))
    )
    == 0,
    "L_corr_std(0)=0 and L_corr_std_prime=x(1-x/sqrt(1+x^2))>0 for x>0",
)

# The old Fisher weighting survives in changed form, but is not the pulled-back metric.
I_B = 1 / (mu_std * (1 - mu_std))
weighted_identity = sp.simplify(F_std_prime**2 * I_B)
check(
    "live_mu_std_weighted_Fisher_identity",
    sp.simplify(
        weighted_identity - x**3 * (sp.sqrt(1 + x**2) + x)
    )
    == 0,
    "F_std_prime^2/[mu(1-mu)] = x^3(sqrt(1+x^2)+x), asymptotically x^3 in deep regime; not exact x^3 at all x",
)

# 7. Exact quantum Fisher information for the repository's driven/damped qubit family.
# Bloch vector from the exact steady state H=u sigma_x, jump sigma_-, x=u/gamma.
rvec = sp.Matrix([0, -4 * x / (1 + 8 * x**2), 1 / (1 + 8 * x**2)])
drvec = rvec.diff(x)
rnorm2 = sp.simplify(rvec.dot(rvec))
Fq = sp.factor(
    sp.simplify(
        drvec.dot(drvec) + (rvec.dot(drvec)) ** 2 / (1 - rnorm2)
    )
)
varphi = sp.sqrt(2) * sp.atan(2 * sp.sqrt(2) * x)
check(
    "driven_damped_qubit_QFI",
    sp.simplify(Fq - 16 / (1 + 8 * x**2) ** 2) == 0,
    f"F_Q(x)={Fq}; computed from the standard qubit Bloch-vector QFI expression",
)
check(
    "driven_damped_qubit_QFI_arc_coordinate",
    sp.simplify(sp.diff(varphi, x) ** 2 - Fq) == 0,
    "varphi=sqrt(2) atan(2 sqrt(2)x), so F_Q dx^2=dvarphi^2",
)

# 8. Explicit orientation convention for the S3 doublet plane.
# Family order for this extracted coordinate is (tau, muon, electron).
ec = sp.Matrix([sp.sqrt(sp.Rational(2, 3)), -1 / sp.sqrt(6), -1 / sp.sqrt(6)])
es = sp.Matrix([0, 1 / sp.sqrt(2), -1 / sp.sqrt(2)])
delta_sym = sp.symbols("delta", real=True)
w_from_basis = ec * sp.cos(delta_sym) + es * sp.sin(delta_sym)
w_from_cosines = sp.Matrix([
    sp.sqrt(sp.Rational(2, 3)) * sp.cos(delta_sym),
    sp.sqrt(sp.Rational(2, 3)) * sp.cos(delta_sym - 2 * sp.pi / 3),
    sp.sqrt(sp.Rational(2, 3)) * sp.cos(delta_sym - 4 * sp.pi / 3),
])
check(
    "S3_doublet_phase_basis_orthonormal",
    sp.simplify(ec.dot(ec) - 1) == 0
    and sp.simplify(es.dot(es) - 1) == 0
    and sp.simplify(ec.dot(es)) == 0,
    "e_c and e_s are an orthonormal basis for the sum-zero S3 doublet plane",
)
check(
    "S3_doublet_phase_cosine_parameterization",
    all(sp.trigsimp(sp.expand_trig(w_from_basis[i] - w_from_cosines[i])) == 0 for i in range(3)),
    "w_i=sqrt(2/3) cos(delta-2 pi i/3) in the declared (tau,mu,electron) basis",
)
check(
    "S3_doublet_phase_unit_norm",
    sp.trigsimp(sp.expand_trig(w_from_basis.dot(w_from_basis) - 1)) == 0,
    "a unit angle parameterizes a unit vector in the S3 doublet plane",
)

# 9. Three-family Koide geometry and S3 singlet/doublet equipartition.
me = sp.Float("0.51099895069", 50)  # PDG 2026 central value, MeV
mmu = sp.Float("105.6583755", 50)
mtau = sp.Float("1776.93", 50)
masses = [me, mmu, mtau]
root_m = [sp.sqrt(v) for v in masses]
Q_koide = sp.N(sum(masses) / sum(root_m) ** 2, 40)
prob_collision = sum((v / sum(root_m)) ** 2 for v in root_m)
democratic = sp.Matrix([1, 1, 1]) / sp.sqrt(3)
vv = sp.Matrix(root_m)
cos2 = sp.N((democratic.dot(vv)) ** 2 / vv.dot(vv), 40)
H2 = sp.N(-sp.log(prob_collision, 2), 40)
max_deficit = sp.N(sp.log(3 * prob_collision, 2), 40)

# Extract the S3 doublet angle from measured charged-lepton masses.
# This is a coordinate extracted from data, never a prediction.
mp.mp.dps = 60


def s3_doublet_phase(mass_triplet):
    """Phase for the fixed family ordering (tau, muon, electron)."""
    roots = [mp.sqrt(z) for z in mass_triplet]
    total_norm = mp.sqrt(sum(z * z for z in roots))
    vhat = [z / total_norm for z in roots]
    u = [1 / mp.sqrt(3)] * 3
    overlap = sum(vhat[i] * u[i] for i in range(3))
    d = [vhat[i] - overlap * u[i] for i in range(3)]
    dnorm = mp.sqrt(sum(z * z for z in d))
    w = [z / dnorm for z in d]
    e_c = [mp.sqrt(mp.mpf(2) / 3), -1 / mp.sqrt(6), -1 / mp.sqrt(6)]
    e_s = [0, 1 / mp.sqrt(2), -1 / mp.sqrt(2)]
    cos_delta = sum(w[i] * e_c[i] for i in range(3))
    sin_delta = sum(w[i] * e_s[i] for i in range(3))
    return mp.atan2(sin_delta, cos_delta)


phase_masses = [mp.mpf(str(mtau)), mp.mpf(str(mmu)), mp.mpf(str(me))]
phase_sigmas = [mp.mpf("0.09"), mp.mpf("0.0000023"), mp.mpf("0.00000000016")]
delta_pdg = s3_doublet_phase(phase_masses)
delta_target = mp.mpf(2) / 9
delta_derivatives = []
for i, mass_value in enumerate(phase_masses):
    def varied_mass(z, index=i):
        varied = list(phase_masses)
        varied[index] = z
        return s3_doublet_phase(varied)
    delta_derivatives.append(mp.diff(varied_mass, mass_value))
delta_sigma = mp.sqrt(sum(
    (delta_derivatives[i] * phase_sigmas[i]) ** 2 for i in range(3)
))
delta_difference = delta_pdg - delta_target
delta_pull = delta_difference / delta_sigma
# Verify the structural identities symbolically for arbitrary positive masses;
# the PDG numbers below are a separate numerical evaluation of these identities.
m1, m2, m3 = sp.symbols("m1 m2 m3", positive=True)
root_m_sym = [sp.sqrt(m1), sp.sqrt(m2), sp.sqrt(m3)]
root_sum_sym = sum(root_m_sym)
mass_sum_sym = m1 + m2 + m3
Q_sym = sp.simplify(mass_sum_sym / root_sum_sym**2)
p_sym = [z / root_sum_sym for z in root_m_sym]
collision_sym = sp.simplify(sum(z**2 for z in p_sym))
u_sym = sp.Matrix([1, 1, 1]) / sp.sqrt(3)
v_sym = sp.Matrix(root_m_sym)
overlap_sym = sp.simplify((u_sym.dot(v_sym))**2 / v_sym.dot(v_sym))
H2_sym = -sp.log(Q_sym, 2)
deficit_sym = sp.log(3, 2) - H2_sym
check(
    "Koide_overlap_identity",
    sp.simplify(overlap_sym - 1 / (3 * Q_sym)) == 0,
    "|<u|v_hat>|^2=1/(3Q); Q=2/3 iff the square-root mass vector is at 45 degrees to (1,1,1)",
)
check(
    "Koide_collision_probability_identity",
    sp.simplify(collision_sym - Q_sym) == 0,
    "p_i=sqrt(m_i)/sum_j sqrt(m_j), Q=sum_i p_i^2 (collision probability)",
)
check(
    "Koide_Renyi2_deficit_identity",
    sp.simplify(deficit_sym - sp.log(3 * Q_sym, 2)) == 0,
    "H2,max-H2=log2(3Q); it equals exactly 1 bit if Q=2/3",
)

# 9. Audit the old theta dimension-ratio claim against the later corrected substrate size.
n_old, N_old, N_current = 40600, 58000, 57600
th_old = sp.Rational(n_old, N_old)
th_current_fixed_n = sp.Rational(n_old, N_current)
k2_old = sp.simplify(th_old * (2 - th_old))
k2_current_fixed_n = sp.simplify(
    th_current_fixed_n * (2 - th_current_fixed_n)
)
check(
    "D13_old_dimension_ratio_reproduced",
    th_old == sp.Rational(7, 10),
    "40600/58000=0.70 exactly",
)
check(
    "D13_ratio_changes_on_current_N_if_n_fixed",
    th_current_fixed_n == sp.Rational(203, 288)
    and th_current_fixed_n != sp.Rational(7, 10),
    "keeping n=40600 while replacing retired N=58000 with N=57600 gives theta=203/288=0.704861...; the old theta proof cannot be reused unchanged",
)

RESULTS["numeric_summary"] = {
    "uniform_trit_Shannon_entropy_bits": str(sp.N(sp.log(3, 2), 18)),
    "pdg_2026_central_masses_MeV": {
        "electron": str(me),
        "muon": str(mmu),
        "tau": str(mtau),
    },
    "Koide_Q": str(Q_koide),
    "mass_share_probabilities_p_i": [
        str(sp.N(v, 18)) for v in [p / sum(root_m) for p in root_m]
    ],
    "Renyi2_entropy_bits": str(H2),
    "Renyi2_deficit_from_uniform_three_outcomes_bits": str(max_deficit),
    "normalized_root_mass_overlap_squared": str(cos2),
    "S3_doublet_phase_convention": "family order (tau, muon, electron); w_i=sqrt(2/3) cos(delta-2*pi*i/3)",
    "PDG_2026_extracted_S3_doublet_phase_rad": mp.nstr(delta_pdg, 24),
    "S3_doublet_phase_target_2_over_9_rad": mp.nstr(delta_target, 24),
    "S3_doublet_phase_difference_from_2_over_9_rad": mp.nstr(delta_difference, 18),
    "S3_doublet_phase_sigma_independent_mass_errors_rad": mp.nstr(delta_sigma, 18),
    "S3_doublet_phase_pull_from_2_over_9_sigma": mp.nstr(delta_pull, 12),
    "S3_doublet_phase_is_extracted_not_predicted": True,
    "mu_std_Fisher_metric_symmetric_pm_readout": str(sp.simplify(g_std)),
    "mu_std_Fisher_metric_hold_drift_readout": str(sp.simplify(g_hold)),
    "live_F_std": str(F_std),
    "live_L_correction": str(L_corr_std),
    "live_Fstd_prime_squared_times_Bernoulli_Fisher": str(weighted_identity),
    "old_D13_theta_n_40600_N_58000": str(th_old),
    "theta_if_n_40600_and_current_N_57600": str(th_current_fixed_n),
    "kappa_if_theta_40600_over_57600": str(
        sp.N(sp.sqrt(k2_current_fixed_n), 18)
    ),
    "kappa_if_theta_0p7": str(sp.N(sp.sqrt(sp.Rational(91, 100)), 18)),
}
RESULTS["interpretive_guardrails"] = [
    "The S3 permutation action on three balanced-trit labels is not identified with the live E8-derived SU(3) family factor.",
    "D13 normalized mutual information requires random variables and a joint distribution; a fixed basis has zero entropy and zero mutual information.",
    "The 40600/58000 ratio is a legacy result on a retired 58000 substrate; 57600 is only an E8 ordered-pair count, not a current physical Hilbert-space dimension.",
    "The PDG charged-lepton masses are inputs to the Koide evaluation, not outputs of this audit.",
]
RESULTS["unproved_physical_bridges"] = [
    "balanced-trit labels -> operational qutrit state space",
    "real SO(3) rotation spectrum -> physical complex amplitudes / phase reference",
    "Gleason noncontextual frame function -> Born probabilities (requires an already-given Hilbert space of dimension >=3)",
    "two Weyl components -> statistically independent coherence holonomies",
    "D13 normalized mutual-information/dimension ratio -> a Bernoulli hold probability theta",
    "same information functional -> live galaxy gravity law and a covariant gravitational action",
    "S3 singlet/doublet geometry -> actual Yukawa matrix, masses, and measured phases",
]
RESULTS["pdg_citation"] = (
    "Particle Data Group, 2026 Summary Tables: electron/muon/tau central values (mass inputs only)."
)
RESULTS["pass_count"] = sum(
    1 for v in RESULTS["checks"].values() if v["pass"]  # type: ignore[union-attr]
)
RESULTS["total_checks"] = len(RESULTS["checks"])  # type: ignore[arg-type]
print(json.dumps(RESULTS, indent=2))
