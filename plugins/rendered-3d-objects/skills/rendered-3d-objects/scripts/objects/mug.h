// An enamel mug of cocoa with two marshmallows.
static R shape(V p) {
  p = sub(p, v(-.10f, -.10f, 0));
  float wall = cone(p, .50f, .56f, .55f, .07f), hole = cone(sub(p, v(0, .12f, 0)), .43f, .49f, .55f, .05f);
  R o = {smax(wall, -hole, .05f), 0};
  o = join(o, (R){can(sub(p, v(0, .43f, 0)), .48f, .02f, .01f), 1});
  V h = sub(p, v(.56f, .0f, 0)); float grip = hyp(hyp(h.x * 1.05f, h.y * .86f) - .27f, h.z * .8f) - .062f;
  o.d = smin(o.d, fmaxf(grip, -(hyp(p.x, p.z) - .50f)), .05f);
  o = join(o, (R){can(turnz(turnx(sub(p, v(-.14f, .50f, .12f)), 14), 12), .155f, .11f, .06f), 2});
  o = join(o, (R){can(turnz(turnx(sub(p, v(.17f, .49f, -.10f)), -16), -18), .145f, .10f, .06f), 3});
  return o;
}
static M look(int m, V p) {
  if (m == 1) return (M){rgb(0x6B3A22), .1f, 0, .9f, 0};
  if (m == 2) return (M){rgb(0xFFF7EE), .8f, 0, 0, 0};
  if (m == 3) return (M){rgb(0xFFC9CF), .8f, 0, 0, 0};
  p = sub(p, v(-.10f, -.10f, 0));
  if (p.y > .485f) return (M){rgb(0x2D3A72), .1f, 0, 1, 0};                    // dark rim
  float a = atan2f(p.x, p.z) * 8 / (2 * PI), row = roundf((p.y + .05f) / .3f), u = a + .5f * fabsf(row); u -= roundf(u);
  float dx = u * 2 * PI * .54f / 8, dy = p.y + .05f - row * .3f;
  if (hyp(p.x, p.z) > .48f && fabsf(row) < 2 && star2(dx, dy, .075f, .45f) < 0) return (M){rgb(0xFFE3A0), .15f, 0, 1, 0};
  return (M){rgb(0x5A74D8), .1f, 0, 1, 0};
}
