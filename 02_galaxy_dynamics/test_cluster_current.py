import importlib.util

import numpy as np


def test_unforced_and_pumped():
    assert importlib.util.find_spec("cluster_current")
    from cluster_current import gain, evolve

    assert abs(gain(1.0, 0.0) - 1) < 1e-8
    assert abs(gain(0.9, 1.0) - 1) < 1e-8
    assert gain(1.1, 1.0) > 1.01
    run = evolve(0.05, 2, 1e-4, 4)
    assert run["inside_final"] < 0.8
    assert run["max_energy_error"] < 0.005
    assert np.isfinite(run["max_Z"])
    # Regression check: max_Z must include the t=0 packet peak at r = dx/2
    from cluster_current import Q0, Z0

    bg = 2e-7 * Q0 / Z0
    nc0 = 1 - 1e-4 * (0.5 + 0.5 / np.hypot(1, 0.05))
    z0 = ((Q0 + Z0 * np.arcsinh(bg)) / nc0 - Q0) / Z0
    init_peak = float(np.arcsinh(np.sinh(z0) + 200 * bg * np.exp(-0.5 * (2 * 0.025) ** 2)))
    assert run["max_Z"] >= init_peak - 1e-12
