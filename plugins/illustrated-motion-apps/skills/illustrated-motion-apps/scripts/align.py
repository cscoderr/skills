"""How far each element is from the video, in points, below a pixel.

  align.py <study> <elements.txt> [text tolerance=0.5] [layout tolerance=1]

One element per line:  name|frame|x,y,w,h[|spread]
A name starting with "t:" is text (held to the tighter tolerance). Choose
frames where the element is at rest; spread averages that many frames either
side, which removes compression noise. Boxes need some contrast inside.

dx, dy are app minus video; dw, dh are size errors; cc is how alike they look.
Lines marked <<< miss the tolerance or matched too poorly to trust.
"""
import sys
from concurrent.futures import ThreadPoolExecutor

import cv2
import numpy as np

from common import capture, geometry, reference

if len(sys.argv) < 3:
    raise SystemExit(__doc__)
d = sys.argv[1]
text_tol = float(sys.argv[3]) if len(sys.argv) > 3 else .5
layout_tol = float(sys.argv[4]) if len(sys.argv) > 4 else 1
geo, S, PAD = geometry(d), 3.0, 6
cv2.setNumThreads(1)


def one(line):
    part = line.split('|')
    name, f = part[0], int(part[1])
    x, y, w, h = map(float, part[2].split(','))
    box = (x - PAD, y - PAD, w + 2 * PAD, h + 2 * PAD)
    a, b = reference(d, f, geo, box, S, int(part[3]) if len(part) > 3 else 0), capture(d, f, box, S)
    if a is None or b is None:
        return False, f'{name:20s} f{f:4d} missing {"video" if a is None else "app"} frame  <<<'
    a, b = (cv2.GaussianBlur(i, (0, 0), 1.2).mean(2).astype(np.float32) for i in (a, b))
    q = int((PAD - 1) * S)
    r = cv2.matchTemplate(b, a[q:-q, q:-q], cv2.TM_CCOEFF_NORMED)
    loc = cv2.minMaxLoc(r)[3]
    m = np.array([[1, 0, loc[0] - q], [0, 1, loc[1] - q]], np.float32)
    try:
        cc, m = cv2.findTransformECC(a, b, m, cv2.MOTION_AFFINE, (3, 120, 1e-6), None, 3)
    except cv2.error:
        return False, f'{name:20s} f{f:4d} no match (best {r.max():.2f})  <<<'
    c = np.array([b.shape[1] / 2, b.shape[0] / 2, 1])
    dx, dy = (m @ c - c[:2]) / S
    dw, dh = (m[0, 0] - 1) * w, (m[1, 1] - 1) * h
    tol = text_tol if name.startswith('t:') else layout_tol
    ok = max(abs(dx), abs(dy)) <= tol and max(abs(dw), abs(dh)) <= 2 * tol and cc > .9
    return ok, f'{name:20s} f{f:4d}  dx {dx:+.2f} dy {dy:+.2f}  dw {dw:+.2f} dh {dh:+.2f}  cc {cc:.3f}' + ('' if ok else '  <<<')


lines = [l.strip() for l in open(sys.argv[2]) if l.strip() and not l.startswith('#')]
with ThreadPoolExecutor(6) as pool:
    done = list(pool.map(one, lines))
for _, s in done:
    print(s)
print(f'{sum(ok for ok, _ in done)}/{len(done)} within tolerance')
