"""Same frames side by side: the video above, the app below.

  sheet.py <study> <out.png> <columns> <px per pt> <x,y,w,h> <frames...>
  sheet.py study all.png 8 0.5 0,0,402,874 0:600:15        whole screen
  sheet.py study pop.png 6 3 100,300,200,150 120:138:3     one element, close

Works before the app exists (shows the video alone).
"""
import sys

import cv2
import numpy as np

from common import capture, frames, geometry, reference

if len(sys.argv) < 7:
    raise SystemExit(__doc__)
d, out, cols, scale, box = sys.argv[1], sys.argv[2], int(sys.argv[3]), float(sys.argv[4]), list(map(float, sys.argv[5].split(',')))
geo, rows, up, down, missing = geometry(d), [], [], [], []
fs = frames(sys.argv[6:])
size = (int(box[3] * scale), int(box[2] * scale), 3)
blank = np.zeros(size, np.float32)
for f in fs:
    a, b = reference(d, f, geo, box, scale), capture(d, f, box, scale)
    if b is None:
        missing.append(f)
    for im, row, tag in ((a, up, f'{f}'), (b, down, f'{f} app')):
        im = blank.copy() if im is None else im.copy()
        cv2.putText(im, tag, (3, 13), 0, .42, (255, 0, 255), 1, cv2.LINE_AA)
        im[:, -1] = im[-1] = (255, 0, 255)
        row.append(im)
while len(up) % cols:
    up.append(blank)
    down.append(blank)
for i in range(0, len(up), cols):
    rows.append(np.hstack(up[i:i + cols]))
    if len(missing) < len(fs):
        rows.append(np.hstack(down[i:i + cols]))
sheet = np.vstack(rows).clip(0, 255).astype(np.uint8)
if not cv2.imwrite(out, sheet):
    raise SystemExit(f'Could not write {out}')
print(f'{out}: {sheet.shape[1]} x {sheet.shape[0]}' + (f'; app frames missing: {missing}' if missing else ''))
