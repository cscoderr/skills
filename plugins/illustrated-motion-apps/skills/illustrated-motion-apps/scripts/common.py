"""Shared by sheet.py and align.py: where the screen sits in the video.

A study folder holds ref/NNNN.jpg (video frames), app/NNNN.png (captured
frames, 2 px per point) and geo.json: {"x": X, "y": Y, "k": K}, meaning design
point (px, py) is at pixel (X + px*K, Y + py*K) of a video frame.
"""
import json
import os

import cv2
import numpy as np


def read(p):
    return cv2.imread(p) if os.path.exists(p) else None


def geometry(d):
    p = os.path.join(d, 'geo.json')
    if not os.path.exists(p):
        raise SystemExit(f'Missing {p}. See "Find the screen" in references/study-and-verify.md.')
    g = json.load(open(p))
    return g['x'], g['y'], g['k']


def reference(d, frame, geo, box, scale, spread=0):
    """The video's picture of box (x, y, w, h in points) at scale px/pt."""
    ims = [read(f'{d}/ref/{i:04d}.jpg') for i in range(frame - spread, frame + spread + 1)]
    ims = [i.astype(np.float32) for i in ims if i is not None]
    if not ims:
        return None
    X, Y, K = geo
    x, y, w, h = box
    s = scale / K
    m = np.array([[s, 0, -scale * x - X * s], [0, s, -scale * y - Y * s]])
    return cv2.warpAffine(np.mean(ims, 0), m, (int(w * scale), int(h * scale)),
                          flags=cv2.INTER_CUBIC if s > 1 else cv2.INTER_AREA)


def capture(d, frame, box, scale, folder='app'):
    im = read(f'{d}/{folder}/{frame:04d}.png')
    if im is None:
        return None
    x, y, w, h = box
    s = scale / (im.shape[1] / 402)
    if s < 1:
        im = cv2.GaussianBlur(im, (0, 0), .5 / s)
    m = np.array([[s, 0, -scale * x], [0, s, -scale * y]])
    return cv2.warpAffine(im.astype(np.float32), m, (int(w * scale), int(h * scale)), flags=cv2.INTER_LINEAR)


def frames(args):
    """'10 20 30:60:5' -> [10, 20, 30, 35, ...]"""
    out = []
    for a in args:
        out += range(*map(int, a.split(':'))) if ':' in a else [int(a)]
    return out
