import importlib.util

import numpy as np


def test_ring_against_direct_mass_sum():
    from disk_shape import rings

    theta = np.arange(4096) * (2 * np.pi / 4096)
    R, z = np.array([[0.2], [1.1], [3.0]]), 0.17
    inv = (R * R + 1 - 2 * R * np.cos(theta) + z * z + 0.1**2) ** -1.5
    expected = np.array([((R - np.cos(theta)) * inv).mean(1), (z * inv).mean(1)])
    np.testing.assert_allclose(
        rings(R[:, 0], z, [1.0], [0.1], [1.0]), expected, atol=1e-12
    )


def test_disk_projection():
    assert importlib.util.find_spec("disk_shape")
    from disk_shape import correction, rings

    r = np.array([0.5, 1.0, 2.0, 4.0])

    def simple(y):
        return y / 2 + np.sqrt(y + y * y / 4)

    # Upper half of a Kuzmin disk is a displaced point source.
    def kuzmin(R, z):
        scale = (R**2 + (1 + z) ** 2) ** -1.5
        return R * scale, (1 + z) * scale

    # At a razor-thin sheet nu sees the *one-sided* vertical field.
    g = np.hypot(*kuzmin(r, 0))
    expected = simple(1 / (1 + r * r)) * r / np.sqrt(1 + r * r)
    np.testing.assert_allclose(
        simple(g) * r / np.hypot(r, 1) + correction(r, kuzmin, simple, 64),
        expected,
        rtol=0.005,
    )

    # Pure radial flux P2/r, B=0: bounded w=-1 away from radial boundaries.
    def quadrupole(R, z):
        q = (1 + (3 * z * z / (R * R + z * z) - 1) / 2) / (R * R + z * z)
        return R * q, z * q

    np.testing.assert_allclose(
        correction(r, quadrupole, lambda y: 2 * y, 32), 0.5 / r, rtol=0.001
    )

    def field(R, z):
        return rings(R, z, [1.0], [0.2], [1.0])

    np.testing.assert_allclose(correction(r, field, lambda y: y, 64), 0, atol=1e-12)

    def sphere(R, z):
        return rings(R, z, [0.0], [1.0], [1.0])

    np.testing.assert_allclose(correction(r, sphere, simple, 32), 0, atol=1e-10)
