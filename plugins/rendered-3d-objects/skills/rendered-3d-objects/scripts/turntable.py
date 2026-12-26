#!/usr/bin/env python3
"""Render an object as a turntable: every angle in one picture (an atlas).

  turntable.py look  star.h out.png [--quick]        4 angles, on light and dark
  turntable.py make  star.h out.webp [--frames 36] [--size 320] [--samples 36] [--still 192]

Needs a C compiler, Python 3 with numpy and Pillow. Objects are .h files: see
objects/ for examples and references/pipeline.md for how to write one.
"""
import argparse, math, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))

def build(obj, tmp):
    exe = os.path.join(tmp, "turntable")
    subprocess.run([os.environ.get("CC", "cc"), "-O3", "-ffast-math", "-w", f'-DOBJECT="{os.path.abspath(obj)}"',
                    os.path.join(HERE, "turntable.c"), "-lm", "-o", exe], check=True)
    return exe

def frames(exe, tmp, yaws, size, samples, tilt):
    def one(i):
        out = os.path.join(tmp, f"{i}.rgba")
        # Drawn at 1.5 times the size and reduced, which also calms the noise.
        big = size * 3 // 2
        subprocess.run([exe, str(big), str(samples), str(yaws[i]), str(tilt), out], check=True)
        a = np.fromfile(out, np.uint8).reshape(big, big, 4)
        # Reduce with colour weighted by alpha, or edges pick up a dark fringe.
        im = Image.fromarray(a, "RGBA").convert("RGBa").resize((size, size), Image.LANCZOS).convert("RGBA")
        return im
    with ThreadPoolExecutor(max(1, (os.cpu_count() or 2) - 2)) as ex:
        return list(ex.map(one, range(len(yaws))))

def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("what", choices=["look", "make"]); p.add_argument("object"); p.add_argument("out")
    p.add_argument("--quick", action="store_true", help="look: rough and four times faster, while the shape is not right yet")
    p.add_argument("--frames", type=int, default=36); p.add_argument("--size", type=int, default=320)
    p.add_argument("--samples", type=int, default=36); p.add_argument("--tilt", type=float, default=10)
    p.add_argument("--still", type=int, default=0, help="also write one small picture, this many pixels wide, for lists")
    p.add_argument("--quality", type=int, default=86)
    a = p.parse_args()
    if hasattr(os, "nice"): os.nice(12)          # stay out of the way of other work
    with tempfile.TemporaryDirectory() as tmp:
        exe = build(a.object, tmp)
        if a.what == "look":
            fs = frames(exe, tmp, [0, 40, 90, 180], 360, 4 if a.quick else 25, a.tilt)
            sheet = Image.new("RGB", (360 * 4, 720 + 90), (246, 243, 236)); sheet.paste((22, 20, 40), (0, 360, 1440, 720))
            for i, f in enumerate(fs):
                sheet.paste(f, (i * 360, 0), f); sheet.paste(f, (i * 360, 360), f)
                s = f.resize((64, 64), Image.LANCZOS); sheet.paste(s, (i * 360 + 148, 733), s)
            sheet.save(a.out); print(f"{a.out}: front, 40, side, back; on light, on dark, and at 64 px"); return
        cols = math.ceil(math.sqrt(a.frames)); rows = math.ceil(a.frames / cols)
        fs = frames(exe, tmp, [i * 360 / a.frames for i in range(a.frames)], a.size, a.samples, a.tilt)
        edge = max(max(np.asarray(f)[[0, -1], :, 3].max(), np.asarray(f)[:, [0, -1], 3].max()) for f in fs)
        if edge > 8: print("WARNING: it touches the edge of its cell in some frame. Make the object smaller.", file=sys.stderr)
        atlas = Image.new("RGBA", (cols * a.size, rows * a.size))
        for i, f in enumerate(fs): atlas.paste(f, (i % cols * a.size, i // cols * a.size))
        atlas.save(a.out, quality=a.quality, method=6) if a.out.endswith(".webp") else atlas.save(a.out)
        if a.still:
            small = os.path.splitext(a.out)[0] + "_still.webp"
            fs[round(a.frames * 335 / 360) % a.frames].resize((a.still, a.still), Image.LANCZOS).save(small, quality=90)
        mb = atlas.width * atlas.height * 4 / 1e6
        print(f"{a.out}: {a.frames} frames, {cols} x {rows}, {atlas.width} x {atlas.height} px, {os.path.getsize(a.out)/1024:.0f} KB on disk, {mb:.0f} MB in memory")
main()
