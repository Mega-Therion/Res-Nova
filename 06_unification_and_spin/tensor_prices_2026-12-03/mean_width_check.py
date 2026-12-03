#!/usr/bin/env python3
"""Checks of the shared-label price H(Delta_S(q)) = W(S) log2 q (arXiv-free source: openai/math,
'Euclidean geometry in the asymptotic spectrum of tensors', 2026-11-24, Thm 1.1/5.3) and what it
gives for a trit. W(S) = sqrt(2*pi) * E max_s <g, s>, g standard Gaussian in span(S)."""
import numpy as np
rng = np.random.default_rng(1)

def W(S, n=2_000_000):
    S = np.asarray(S, float); S = S - S.mean(0)
    g = rng.standard_normal((n, S.shape[1]))
    return np.sqrt(2 * np.pi) * (g @ S.T).max(1).mean()

seg = [[0, 0], [1, 0]]
tri = [[0, 0], [1, 0], [0.5, np.sqrt(3) / 2]]
tri_in = tri + [[0.5, 0.3]]
print(f"segment  W = {W(seg):.4f}  (theorem: 1)")
print(f"triangle W = {W(tri):.4f}  (theorem: half perimeter 1.5; Steiner tree 1.732)")
print(f"+ interior point W = {W(tri_in):.4f}  (theorem: unchanged, 1.5)")
w = 1.5
print(f"shared bit  on the triangle: {w*1:.4f} (log2 2 = 1)")
print(f"shared trit on the triangle: {w*np.log2(3):.4f} = {w:.1f} x (1 + log2 3/2) -> capacity split appears as a price")
print(f"three independent bits on the edges: {3*1.0:.1f} (perimeter)")
assert abs(W(seg) - 1) < 5e-3 and abs(W(tri) - 1.5) < 5e-3 and abs(W(tri_in) - 1.5) < 5e-3
print("PASS")
