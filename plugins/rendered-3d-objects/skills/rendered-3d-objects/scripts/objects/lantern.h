// An enamel camping lantern with a lit glass.
static R shape(V p) {
  R o = {can(add(p, v(0, .80f, 0)), .47f, .09f, .05f), 0};                                     // foot
  o = join(o, (R){cone(add(p, v(0, .645f, 0)), .42f, .33f, .075f, .03f), 0});
  o = join(o, (R){egg(add(p, v(0, .17f, 0)), v(.35f, .42f, .35f)), 1});                        // lit glass
  for (int i = 0; i < 4; i++) { V q = turny(p, 45 + 90 * i); o = join(o, (R){stick(q, v(.43f, -.62f, 0), v(.41f, .22f, 0), .026f), 2}); }
  o = join(o, (R){ring(add(p, v(0, .17f, 0)), .425f, .024f), 2});
  o = join(o, (R){cone(add(p, v(0, -.31f, 0)), .47f, .24f, .11f, .035f), 0});                  // hood
  o = join(o, (R){can(add(p, v(0, -.46f, 0)), .17f, .07f, .03f), 2});
  o = join(o, (R){ball(add(p, v(0, -.555f, 0)), .085f), 0});
  V h = add(p, v(0, -.33f, 0)); float bow = hyp(hyp(h.x * 1.12f, h.y) - .52f, h.z) - .022f;            // handle
  o = join(o, (R){fmaxf(bow, -h.y - .10f), 2});
  o = join(o, (R){stick(h, v(-.10f, .52f, 0), v(.10f, .52f, 0), .05f), 3});
  return o;
}
static M look(int m, V p) {
  if (m == 1) return (M){mixv(rgb(0xFF8A1F), rgb(0xFFD26A), cl(1 - fabsf(p.y + .22f) * 2.4f, 0, 1)), 1, 0, 0, 1.25f};
  if (m == 2) return (M){rgb(0xE0A95C), .3f, 1, 0, 0};
  if (m == 3) return (M){rgb(0xC98B5A), .6f, 0, .5f, 0};
  return (M){rgb(0x2F6F6A), .12f, 0, 1, 0};
}
