import pytest
from o9_coupled_instrument_a import dispersion_params, run_coupled_radial


def test_dispersion_positive():
    d = dispersion_params(K_B=0.5, K_2=37.5, lam_s=1.0, Q0=0.1)
    assert d["M2"] > 0.0
    assert d["c_s2"] > 0.0


def test_energy_conservation_and_bounds():
    res = run_coupled_radial(K_B=0.5, K_2=37.5, lam_s=1.0, r_max=24.0, dr=0.2, t_end=8.0, coupled_v=True)
    assert res["global_energy_drift"] < 0.05
    assert 0.0 <= res["retention_1mpc"] <= 1.05
