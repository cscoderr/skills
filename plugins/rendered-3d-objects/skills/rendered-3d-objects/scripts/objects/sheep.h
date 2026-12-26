// A small woolly sheep. The wool is many balls melted together.
#define CAREFUL .7f
static V tuft[90]; static int woolly;
static R shape(V p) {
  if (!woolly) { for (int i = 0; i < 90; i++) { float y = 1 - 2 * (i + .5f) / 90, a = i * 2.399963f, r = sqrtf(1 - y * y); tuft[i] = v(r * cosf(a) * .50f, y * .42f + .05f, r * sinf(a) * .60f - .08f); } woolly = 1; }
  V b = sub(p, v(0, .05f, -.08f)); float body = egg(b, v(.50f, .42f, .60f));
  if (body < .2f) for (int i = 0; i < 90; i++) { V q = sub(p, tuft[i]); float s = q.x * q.x + q.y * q.y + q.z * q.z; if (s < .1f) body = smin(body, sqrtf(s) - .105f, .035f); }
  else body -= .14f;
  R o = {body, 0};
  V h = sub(p, v(0, .20f, .62f));
  float head = smin(egg(h, v(.215f, .26f, .20f)), egg(sub(h, v(0, -.10f, .07f)), v(.165f, .15f, .17f)), .08f);
  V e = v(fabsf(h.x), h.y, h.z);
  o = join(o, (R){head, 1});
  o = join(o, (R){egg(turnz(sub(e, v(.29f, .06f, -.04f)), 24), v(.13f, .06f, .045f)), 1});
  for (int i = 0; i < 7; i++) { float a = i * .9f; o = join(o, (R){ball(sub(h, v(.12f * cosf(a) * (i > 0), .25f + (i ? .0f : .05f), -.03f + .10f * sinf(a) * (i > 0))), .095f), 0}); }
  o = join(o, (R){stick(e, v(.07f, .035f, .195f), v(.125f, .045f, .172f), .017f), 2});            // shut eyes
  V l = v(fabsf(p.x), p.y, fabsf(p.z + .08f));
  o = join(o, (R){stick(l, v(.22f, -.30f, .28f), v(.23f, -.68f, .29f), .075f), 1});
  return o;
}
static M look(int m, V p) {
  if (m == 0) return (M){rgb(0xF6EFE2), .9f, 0, 0, 0};
  if (m == 2) return (M){rgb(0xF6EFE2), .6f, 0, 0, 0};
  return (M){rgb(0x4B4163), .45f, 0, .7f, 0};
}
