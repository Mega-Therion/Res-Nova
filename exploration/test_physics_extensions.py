import importlib.util

import numpy as np


def test_junction():
    assert importlib.util.find_spec("seam_balance")
    from seam_balance import stresses

    # In units 8 pi G M, R=3M saturates tangential NEC in GR.
    d, p = stresses(0.5)
    np.testing.assert_allclose([d, p], [-4 / np.sqrt(27), 4 / np.sqrt(27)])
    d, p = stresses(1e-12, 0.5, 1)
    np.testing.assert_allclose(p / -d, 0.8, rtol=1e-10)


def test_portal():
    assert importlib.util.find_spec("dome_portal")
    from dome_portal import portal

    for w in [100, 500, 1000]:
        result = portal(w)
        np.testing.assert_allclose(result["masses"], [92.74, 125.0])
        np.testing.assert_allclose(result["doublet_fraction_light"], 0.09)
        assert result["det_quartic"] > 0
