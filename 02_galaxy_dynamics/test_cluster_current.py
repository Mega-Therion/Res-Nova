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
