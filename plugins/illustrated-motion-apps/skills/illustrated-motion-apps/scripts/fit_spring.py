"""Finds the spring behind a measured movement.

  fit_spring.py <values.txt> [fps=60]

values.txt holds "frame value" per line (position, scale, opacity...), from
rest to rest, or from the moment a finger lets go. Gaps between frames are fine.
Prints response and damping for Spring.to(), the start time and start speed.
"""
import sys

import numpy as np

if len(sys.argv) < 2:
    raise SystemExit(__doc__)
data = np.loadtxt(sys.argv[1], ndmin=2)
fps = float(sys.argv[2]) if len(sys.argv) > 2 else 60
t, y = data[:, 0] / fps, data[:, 1]
if len(t) < 6:
    raise SystemExit('Needs at least 6 measured frames.')


def basis(resp, damp, start):
    """Unit responses: the solution is target + A*p + B*q, so A, B and target are linear."""
    u, w = np.maximum(t - start, 0), 2 * np.pi / resp
    if damp < .999:
        d = w * np.sqrt(1 - damp ** 2)
        e = np.exp(-damp * w * u)
        return e * (np.cos(d * u) + damp * w / d * np.sin(d * u)), e * np.sin(d * u) / d
    e = np.exp(-w * u)
    return e * (1 + w * u), e * u


def fit(resp, damp, start, moving):
    p, q = basis(resp, damp, start)
    cols = [np.ones_like(t), p] + ([q] if moving else [])
    a = np.stack(cols, 1)
    k = np.linalg.lstsq(a, y, rcond=None)[0]
    return np.sqrt(np.mean((a @ k - y) ** 2)), k


def search(moving):
    best = (1e9,)
    span = t[-1] - t[0]
    rs, ds = np.geomspace(.08, 1.4, 34), np.linspace(.2, 1, 25)
    # From rest the start may fall between frames; from a throw it is the first frame.
    ss = [t[0]] if moving else np.linspace(t[0] - 1 / fps, t[0] + span * .4, 30)
    dr, dd, ds_ = 1.09, .034, span * .4 / 30
    for _ in range(5):
        for r in rs:
            for z in ds:
                for s in ss:
                    e, k = fit(r, z, s, moving)
                    if e < best[0]:
                        best = (e, r, z, s, k)
        _, r, z, s, _ = best
        rs, ds = r * np.linspace(1 / dr, dr, 9), np.clip(z + np.linspace(-dd, dd, 9), .05, 1)
        ss = [t[0]] if moving else s + np.linspace(-ds_, ds_, 9)
        dr, dd, ds_ = 1 + (dr - 1) / 3, dd / 3, ds_ / 3
    return best


for moving, name in ((False, 'from rest'), (True, 'thrown (starts at the first frame with speed)')):
    e, r, z, s, k = search(moving)
    size = abs(k[1]) or 1
    v = f', velocity {k[2]:+.1f} per s' if moving else ''
    print(f'{name}: response {r:.3f}, damping {z:.2f}, start frame {s * fps:.1f}, '
          f'{k[0] + k[1]:.2f} -> {k[0]:.2f}{v}; error {e:.3f} ({100 * e / size:.1f}% of the move)')
print('Choose by what happened, not by the error alone: a throw can also pass for a start from rest,')
print('with a start before the first frame. Trust a fit under about 2%. If neither is that good it is')
print('not one spring: look for a delay, a second stage, or a finger still on it.')
