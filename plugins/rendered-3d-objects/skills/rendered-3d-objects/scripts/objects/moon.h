// A sleeping crescent in unglazed clay, wearing a knitted cap.
#define CAREFUL .6f
static float crescent(V p) {
  float a = hyp(p.x, p.y) - .78f, b = hyp(p.x - .34f, p.y - .10f) - .60f, d2 = smax(a, -b, .06f);
  float puff = .27f; float x = fmaxf(d2 + puff, 0); return hyp(x, p.z * 1.05f) - puff;
}
static R whole(V p) {
  float body = crescent(p);
  V c[5] = {{-.62f, -.22f, .22f}, {-.36f, -.56f, .24f}, {-.60f, .16f, -.24f}, {-.42f, -.46f, -.24f}, {-.08f, -.70f, .12f}}; float s[5] = {.10f, .08f, .11f, .08f, .06f};
  for (int i = 0; i < 5; i++) body = smax(body, -(ball(sub(p, c[i]), s[i])), .05f);
  R o = {body, 0};
  V e = v(p.x, p.y, fabsf(p.z));
  o = join(o, (R){fmaxf(hyp(hyp(p.x + .42f, p.y - .09f) - .075f, e.z - .262f) - .016f, p.y - .085f), 1});   // shut eye, both sides
  o = join(o, (R){egg(sub(e, v(-.40f, -.12f, .245f)), v(.075f, .05f, .03f)), 2});
  if (len(sub(p, v(-.12f, .78f, 0))) > .75f) return o;                                            // far from the cap
  V k = turnz(sub(p, v(-.20f, .66f, 0)), -28);                                                    // cap
  float t = cl((k.y + .1f) / .55f, 0, 1), w = mix(.30f, .05f, powf(t, .8f)), around = atan2f(k.x, k.z);
  float knit = .014f * sinf(k.y * 62) * fabsf(sinf(around * 11 + sinf(k.y * 62) * .3f));
  V kk = v(k.x - .20f * t * t, k.y, k.z);
  float cap = smax((hyp(kk.x, kk.z) - w) * .86f, fmaxf(-k.y - .1f, k.y - .45f), .05f) - knit;
  o = join(o, (R){cap, 3});
  o = join(o, (R){ring(add(k, v(0, .09f, 0)), .29f, .068f) - .012f * fabsf(sinf(around * 16)), 4});
  V b = sub(k, v(.23f, .47f, 0)); o = join(o, (R){ball(b, .115f) - .014f * sinf(b.x * 70) * sinf(b.y * 70) * sinf(b.z * 70), 4});
  return o;
}
static R shape(V p) { const float k = .80f; R o = whole(v(p.x / k - .04f, p.y / k + .22f, p.z / k)); o.d *= k; return o; }
static M look(int m, V p) {
  if (m == 1) return (M){rgb(0x5B4A6E), .5f, 0, .4f, 0};
  if (m == 2) return (M){rgb(0xF2A38F), .8f, 0, 0, 0};
  if (m == 3) return (M){rgb(0x6C63C7), .9f, 0, 0, 0};
  if (m == 4) return (M){rgb(0xF7F0E6), .9f, 0, 0, 0};
  return (M){rgb(0xFFDC94), .6f, 0, .4f, 0};
}
