// A twin-bell alarm clock, both sides finished so that it can be turned round.
static R shape(V p) {
  p.y += .06f; V q = turnx(p, -90);                               // q.y runs through the clock
  R o = {can(q, .62f, .20f, .07f), 0};
  float in = can(sub(q, v(0, .20f, 0)), .52f, .045f, .01f);
  o.d = smax(o.d, -in, .02f);
  o = join(o, (R){can(sub(q, v(0, .16f, 0)), .53f, .012f, .004f), 1});
  o = join(o, (R){hyp(hyp(p.x, p.y) - .545f, p.z - .205f) - .03f, 2});
  float a = atan2f(p.x, p.y), s = PI / 6, k = roundf(a / s) * s; V t = turnz(p, k * 180 / PI);
  int big = ((int)roundf(a / s) + 12) % 3 == 0;
  o = join(o, (R){brick(sub(t, v(0, .43f, .176f)), v(big ? .02f : .011f, big ? .05f : .03f, .008f), .006f), 3});
  o = join(o, (R){stick(p, v(0, 0, .188f), v(-.20f, .155f, .188f), .021f), 3});
  o = join(o, (R){stick(p, v(0, 0, .20f), v(.27f, .19f, .20f), .015f), 3});
  o = join(o, (R){ball(sub(p, v(0, 0, .2f)), .042f), 2});
  V m = v(fabsf(p.x), p.y, p.z), b = turnz(sub(m, v(.40f, .66f, 0)), 32);
  float dome = smax(ball(b, .245f), -(b.y + .02f), .03f);
  o = join(o, (R){dome, 2});
  o = join(o, (R){stick(m, v(.30f, .50f, 0), v(.38f, .64f, 0), .035f), 2});
  o = join(o, (R){ball(sub(b, v(0, .26f, 0)), .038f), 0});
  o = join(o, (R){stick(p, v(0, .56f, 0), v(0, .80f, 0), .022f), 2});
  o = join(o, (R){can(turnz(sub(p, v(0, .82f, 0)), 90), .06f, .09f, .025f), 0});
  o = join(o, (R){stick(m, v(.36f, -.46f, 0), v(.50f, -.78f, 0), .055f), 2});
  o = join(o, (R){can(add(q, v(0, .22f, 0)), .09f, .05f, .02f), 2});  // winder
  return o;
}
static M look(int m, V p) {
  if (m == 1) return (M){rgb(0xFFF6E4), .4f, 0, .5f, 0};
  if (m == 2) return (M){rgb(0xE9B765), .24f, 1, 0, 0};
  if (m == 3) return (M){rgb(0x2B2540), .4f, 0, .6f, 0};
  return (M){rgb(0xE2553F), .1f, 0, 1, 0};
}
