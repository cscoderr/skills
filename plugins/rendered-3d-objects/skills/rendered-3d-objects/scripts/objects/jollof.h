// A bowl of jollof rice with plantain, pepper and a sprig of green.
#define CAREFUL .62f
static float hash(float a, float b) { float s = sinf(a * 127.1f + b * 311.7f) * 43758.5f; return s - floorf(s); }
static R shape(V p) {
  p.y += .06f;
  V b = sub(p, v(0, .30f, 0)); float out = egg(b, v(.86f, .84f, .86f)), in = egg(b, v(.79f, .76f, .79f));
  float bowl = smax(smax(out, -in, .03f), p.y - .24f, .04f);
  R o = {smin(bowl, can(add(p, v(0, .52f, 0)), .34f, .06f, .03f), .06f), 0};
  float r = hyp(p.x, p.z), top = .26f + .19f * (1 - r * r / .6f);
  float mound = smax((p.y - top) * .8f, in + .02f, .05f);
  if (mound < .12f) {                                            // grains, one in each cell
    float best = 9; int ci = (int)floorf(p.x / .085f), cj = (int)floorf(p.z / .085f);
    for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) {
      float gx = ci + i + .5f, gz = cj + j + .5f, h = hash(gx, gz), x = (gx + (h - .5f) * .5f) * .085f, z = (gz + (hash(gz, gx) - .5f) * .5f) * .085f, rr = x * x + z * z;
      if (rr > .56f) continue;
      float y = .26f + .19f * (1 - rr / .6f) + .012f * h, a = h * 6.3f;
      V d = v(cosf(a) * .045f, (h - .5f) * .04f, sinf(a) * .045f), c = v(x, y, z);
      best = fminf(best, stick(p, sub(c, d), add(c, d), .026f));
    }
    if (best < mound) { o = join(o, (R){best, 1}); }
  }
  o = join(o, (R){mound + .012f, 1});
  for (int i = 0; i < 3; i++) { V q = turnz(turny(sub(p, v(-.36f + i * .15f, .46f - .012f * i, .30f - .10f * i)), 40 + i * 14), 16); o = join(o, (R){egg(q, v(.17f, .045f, .115f)), 2}); }
  o = join(o, (R){ring(turnx(turnz(sub(p, v(.26f, .455f, .16f)), 14), -8), .10f, .032f), 3});
  o = join(o, (R){ring(turnx(turnz(sub(p, v(.14f, .47f, -.20f)), -12), 14), .09f, .03f), 4});
  for (int i = 0; i < 5; i++) { V q = turny(sub(p, v(.40f, .43f, -.12f)), i * 72); o = join(o, (R){egg(turnz(sub(q, v(.075f, .02f, 0)), -20), v(.08f, .014f, .04f)), 4}); }
  return o;
}
static M look(int m, V p) {
  if (m == 1) { float h = hash(floorf(p.x / .085f), floorf(p.z / .085f)); return (M){mixv(rgb(0xD9481C), rgb(0xF07A2E), h), .35f, 0, .6f, 0}; }
  if (m == 2) return (M){mixv(rgb(0xE79A2B), rgb(0x9A4E17), cl(hyp(p.x * 7, p.z * 7) - floorf(hyp(p.x * 7, p.z * 7)), 0, 1) * .5f), .3f, 0, .8f, 0};
  if (m == 3) return (M){rgb(0xC9241E), .15f, 0, 1, 0};
  if (m == 4) return (M){rgb(0x3F9A3C), .3f, 0, .7f, 0};
  return (M){p.y > .15f ? rgb(0x1F6E5C) : rgb(0xF4EBDC), .12f, 0, 1, 0};
}
