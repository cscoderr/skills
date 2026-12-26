// A gold star with soft facets.
static R shape(V p) {
  p.y += .06f;
  float d2 = star2(p.x, p.y, .92f, .5f);
  return (R){smax(d2 * .8f, (fabsf(p.z) + d2 * .62f) * .82f, .06f) - .05f, 0};
}
static M look(int m, V p) { return (M){rgb(0xF2B53A), .34f, 1, 0, 0}; }
