// A cheeseburger with seeds.
#define CAREFUL .7f
static R shape(V p) {
  p.y += .04f; float a = atan2f(p.x, p.z), r = hyp(p.x, p.z);
  V t = sub(p, v(0, .22f, 0)); float bun = smax(egg(t, v(.78f, .50f, .78f)), -(t.y + .02f), .10f);
  R o = {bun, 0};
  o = join(o, (R){can(add(p, v(0, .52f, 0)), .74f, .13f, .11f), 0});
  o = join(o, (R){can(add(p, v(0, .245f, 0)), .77f + .012f * sinf(a * 17) * sinf(p.y * 40), .115f, .09f) - .012f * sinf(p.x * 31) * sinf(p.z * 29 + 1), 1});
  V s = turny(add(p, v(0, .095f, 0)), 28); float droop = .20f * powf(fmaxf(fmaxf(fabsf(s.x), fabsf(s.z)) - .52f, 0), 1.2f) * 2;
  o = join(o, (R){brick(v(s.x, s.y + droop, s.z), v(.73f, .022f, .73f), .02f) * .8f, 2});
  float wave = .035f * sinf(a * 11) + .02f * sinf(a * 23 + 1);
  o = join(o, (R){smax(fabsf(p.y - .045f - wave * cl(r * 1.6f - .5f, 0, 1)) - .018f, r - .83f - .02f * sinf(a * 7), .02f) * .7f, 3});
  o = join(o, (R){can(sub(p, v(0, .115f, 0)), .70f, .045f, .03f), 4});
  if (t.y > .1f) for (int i = 0; i < 26; i++) {
    float u = i * 2.39996f, q = .66f * sqrtf((i + .5f) / 26), x = q * cosf(u), z = q * sinf(u), y = .50f * sqrtf(fmaxf(0, 1 - q * q / .608f));
    o = join(o, (R){egg(turny(sub(t, v(x, y + .004f, z)), i * 77), v(.043f, .02f, .026f)), 5});
  }
  return o;
}
static M look(int m, V p) {
  if (m == 1) return (M){rgb(0x5A2B17), .6f, 0, .5f, 0};
  if (m == 2) return (M){rgb(0xFFB21F), .25f, 0, .8f, 0};
  if (m == 3) return (M){rgb(0x5DB23C), .3f, 0, .7f, 0};
  if (m == 4) return (M){rgb(0xD8301F), .15f, 0, 1, 0};
  if (m == 5) return (M){rgb(0xFFF0CE), .5f, 0, .4f, 0};
  return (M){mixv(rgb(0xE8A04A), rgb(0xBE6420), cl(p.y * 1.4f, 0, 1)), .28f, 0, .8f, 0};
}
