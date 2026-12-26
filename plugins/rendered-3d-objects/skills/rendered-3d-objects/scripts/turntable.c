// A small path tracer for turntables: one object, one soft studio, clear
// background. Built and run by turntable.py, which gives it an object file.
//   turntable <size> <samples> <yaw degrees> <tilt degrees> <out.rgba>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>

typedef struct { float x, y, z; } V;
typedef struct { float d; int m; } R;                  // distance, material number
typedef struct { V col; float rough, metal, coat, glow; } M;
#define PI 3.14159265f
static inline V v(float x, float y, float z) { return (V){x, y, z}; }
static inline V add(V a, V b) { return v(a.x + b.x, a.y + b.y, a.z + b.z); }
static inline V sub(V a, V b) { return v(a.x - b.x, a.y - b.y, a.z - b.z); }
static inline V mul(V a, float k) { return v(a.x * k, a.y * k, a.z * k); }
static inline V tint(V a, V b) { return v(a.x * b.x, a.y * b.y, a.z * b.z); }
static inline float dot(V a, V b) { return a.x * b.x + a.y * b.y + a.z * b.z; }
static inline V cross(V a, V b) { return v(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x); }
static inline float len(V a) { return sqrtf(dot(a, a)); }
static inline V norm(V a) { return mul(a, 1 / fmaxf(len(a), 1e-9f)); }
static inline float cl(float x, float a, float b) { return x < a ? a : x > b ? b : x; }
static inline float mix(float a, float b, float t) { return a + (b - a) * t; }
static inline V mixv(V a, V b, float t) { return add(mul(a, 1 - t), mul(b, t)); }
static inline float hyp(float a, float b) { return sqrtf(a * a + b * b); }
// Colours as they are written in CSS: 0xRRGGBB.
static V rgb(int h) {
  float c[3] = {(h >> 16 & 255) / 255.f, (h >> 8 & 255) / 255.f, (h & 255) / 255.f};
  for (int i = 0; i < 3; i++) c[i] = c[i] < .04045f ? c[i] / 12.92f : powf((c[i] + .055f) / 1.055f, 2.4f);
  return v(c[0], c[1], c[2]);
}

// ---- shapes: distance from p, y up, z towards the viewer at yaw 0
static float ball(V p, float r) { return len(p) - r; }
static float egg(V p, V r) { float a = len(v(p.x / r.x, p.y / r.y, p.z / r.z)), b = len(v(p.x / (r.x * r.x), p.y / (r.y * r.y), p.z / (r.z * r.z))); return b < 1e-6f ? -fminf(r.x, fminf(r.y, r.z)) : a * (a - 1) / b; }
static float stick(V p, V a, V b, float r) { V q = sub(p, a), d = sub(b, a); return len(sub(q, mul(d, cl(dot(q, d) / dot(d, d), 0, 1)))) - r; }
static float ring(V p, float big, float thin) { return hyp(hyp(p.x, p.z) - big, p.y) - thin; }   // lies flat
static float brick(V p, V h, float r) { V q = v(fabsf(p.x) - h.x + r, fabsf(p.y) - h.y + r, fabsf(p.z) - h.z + r); return len(v(fmaxf(q.x, 0), fmaxf(q.y, 0), fmaxf(q.z, 0))) + fminf(fmaxf(q.x, fmaxf(q.y, q.z)), 0) - r; }
static float can(V p, float r, float h, float e) { float a = hyp(p.x, p.z) - r + e, b = fabsf(p.y) - h + e; return fminf(fmaxf(a, b), 0) + hyp(fmaxf(a, 0), fmaxf(b, 0)) - e; }
static float cone(V p, float r0, float r1, float h, float e) { float t = cl(p.y / (2 * h) + .5f, 0, 1), r = mix(r0, r1, t), k = 1 / sqrtf(1 + (r0 - r1) * (r0 - r1) / (4 * h * h)); float a = (hyp(p.x, p.z) - r) * k + e, b = fabsf(p.y) - h + e; return fminf(fmaxf(a, b), 0) + hyp(fmaxf(a, 0), fmaxf(b, 0)) - e; }
static float star2(float x, float y, float r, float in) {
  static const float k1x = .809016994f, k1y = -.587785252f;
  x = fabsf(x); float t = 2 * fmaxf(k1x * x + k1y * y, 0); x -= t * k1x; y -= t * k1y;
  t = 2 * fmaxf(-k1x * x + k1y * y, 0); x += t * k1x; y -= t * k1y; x = fabsf(x); y -= r;
  float bx = in * -k1y, by = in * k1x - 1, h = cl((x * bx + y * by) / (bx * bx + by * by), 0, r);
  return hyp(x - bx * h, y - by * h) * (y * bx - x * by > 0 ? 1 : -1);
}
// ---- putting shapes together
static R join(R a, R b) { return a.d < b.d ? a : b; }
static float smin(float a, float b, float k) { float h = fmaxf(k - fabsf(a - b), 0) / k; return fminf(a, b) - h * h * k * .25f; }
static float smax(float a, float b, float k) { return -smin(-a, -b, k); }
static V turnx(V p, float deg) { float a = deg * PI / 180, c = cosf(a), s = sinf(a); return v(p.x, c * p.y - s * p.z, s * p.y + c * p.z); }
static V turny(V p, float deg) { float a = deg * PI / 180, c = cosf(a), s = sinf(a); return v(c * p.x + s * p.z, p.y, -s * p.x + c * p.z); }
static V turnz(V p, float deg) { float a = deg * PI / 180, c = cosf(a), s = sinf(a); return v(c * p.x - s * p.y, s * p.x + c * p.y, p.z); }

// The object: R shape(V p) and M look(int m, V p). It must fit in a ball of radius 1.
#include OBJECT
#ifndef CAREFUL
#define CAREFUL .8f       // lower it (.5) if thin or bumpy parts show holes
#endif

static float yaw, tilt;
static V into(V p) { return turny(turnx(p, -tilt), -yaw); }
static uint32_t seed;
static float rnd(void) { seed ^= seed << 13; seed ^= seed >> 17; seed ^= seed << 5; return (seed >> 8) / 16777216.f; }

// The studio, fixed to the camera: a large warm key top left, a cool rim on the
// right, and a gentle dome. The object turns in it, so the light never does.
typedef struct { V to; float cosr; V glow; } Lamp;
static Lamp lamp[2];
static V dome(V d) { float t = d.y * .5f + .5f; return add(mixv(v(.20f, .19f, .24f), v(.62f, .64f, .74f), t * t), mul(v(.5f, .5f, .55f), powf(fmaxf(d.z, 0), 3) * .35f)); }

static int march(V o, V d, float far, float *t, int *m) {
  float b = dot(o, d), c = dot(o, o) - 1.1f, h = b * b - c;
  if (h < 0) return 0;
  h = sqrtf(h); if (-b + h < 0) return 0;
  *t = fmaxf(*t, -b - h); far = fminf(far, -b + h);
  for (int i = 0; i < 220 && *t < far; i++) {
    R r = shape(into(add(o, mul(d, *t))));
    if (r.d < 6e-4f) { *m = r.m; return 1; }
    *t += r.d * CAREFUL;
  }
  return 0;
}
static V slope(V p) {
  const float e = 9e-4f; V n = v(0, 0, 0);
  static const signed char k[4][3] = {{1, -1, -1}, {-1, -1, 1}, {-1, 1, -1}, {1, 1, 1}};
  for (int i = 0; i < 4; i++) { V d = v(k[i][0], k[i][1], k[i][2]); n = add(n, mul(d, shape(into(add(p, mul(d, e)))).d)); }
  return norm(n);
}
static void frame(V n, V *a, V *b) { *a = norm(cross(fabsf(n.y) > .9f ? v(1, 0, 0) : v(0, 1, 0), n)); *b = cross(n, *a); }
static V around(V n, float cosmin) { float z = mix(1, cosmin, rnd()), r = sqrtf(fmaxf(0, 1 - z * z)), a = 2 * PI * rnd(); V s, t; frame(n, &s, &t); return add(add(mul(s, r * cosf(a)), mul(t, r * sinf(a))), mul(n, z)); }

static V sheen(V o, V d, V n, float rough) {               // the clear coat: one look at the studio
  V r = sub(d, mul(n, 2 * dot(d, n))), x, y; float g = rough * rough, z = powf(1 - rnd(), g / (2 - g + 1e-4f)), s = sqrtf(fmaxf(0, 1 - z * z)), q = 2 * PI * rnd(), t = 6e-3f; int m;
  frame(r, &x, &y); V k = norm(add(add(mul(x, s * cosf(q)), mul(y, s * sinf(q))), mul(r, z))); if (dot(k, n) <= 0) k = r;
  if (march(o, k, 20, &t, &m)) return mul(look(m, into(add(o, mul(k, t)))).col, .35f);
  V sky = dome(k); for (int i = 0; i < 2; i++) sky = add(sky, mul(lamp[i].glow, cl((dot(k, lamp[i].to) - lamp[i].cosr) * 40, 0, 1)));
  return sky;
}

static V trace(V o, V d, float *cover) {
  V sum = v(0, 0, 0), w = v(1, 1, 1); int shiny = 1;
  *cover = 0;
  for (int b = 0; b < 4; b++) {
    float t = b ? 4e-3f : 0; int m = 0;
    if (!march(o, d, 20, &t, &m)) {
      if (!b) return sum;
      V sky = dome(d);
      if (shiny) for (int i = 0; i < 2; i++) sky = add(sky, mul(lamp[i].glow, cl((dot(d, lamp[i].to) - lamp[i].cosr) * 40, 0, 1)));
      return add(sum, tint(w, sky));
    }
    if (!b) *cover = 1;
    V p = add(o, mul(d, t)), n = slope(p); M a = look(m, into(p));
    if (dot(n, d) > 0) n = mul(n, -1);
    if (a.glow > 0) { sum = add(sum, tint(w, mul(a.col, a.glow))); return sum; }
    float face = cl(-dot(n, d), 0, 1), edge = powf(1 - face, 5);
    if (a.metal < .5f && a.coat > 0 && b < 2) {
      float f = a.coat * (.045f + .6f * edge);
      sum = add(sum, tint(w, mul(sheen(add(p, mul(n, 2e-3f)), d, n, a.rough), f))); w = mul(w, 1 - f);
    }
    if (a.metal > .5f) {                                      // reflection
      w = tint(w, mixv(a.col, v(1, 1, 1), edge));
      V r = sub(d, mul(n, 2 * dot(d, n)));
      float g = a.rough * a.rough, u = rnd(), cosr = powf(1 - u, g / (2 - g + 1e-4f) );
      { float z = cosr, s = sqrtf(fmaxf(0, 1 - z * z)), q = 2 * PI * rnd(); V x, y; frame(r, &x, &y); d = norm(add(add(mul(x, s * cosf(q)), mul(y, s * sinf(q))), mul(r, z))); }
      if (dot(d, n) <= 0) d = r;
      shiny = 1;
    } else {                                                  // soft light
      w = tint(w, a.col);
      for (int i = 0; i < 2; i++) {
        V l = around(lamp[i].to, lamp[i].cosr); float c = dot(n, l), s = 5e-3f; int q;
        if (c > 0 && !march(add(p, mul(n, 2e-3f)), l, 20, &s, &q)) sum = add(sum, mul(tint(w, lamp[i].glow), c * 2 * (1 - lamp[i].cosr)));
      }
      d = norm(add(n, around(v(0, 0, 1), -1)));
      if (dot(d, n) < 1e-3f) d = n;
      shiny = 0;
    }
    o = add(p, mul(n, 2e-3f));
  }
  return sum;
}
static float film(float x) { x *= .82f; x = x * (2.51f * x + .03f) / (x * (2.43f * x + .59f) + .14f); x = cl(x, 0, 1); return x < .0031308f ? x * 12.92f : 1.055f * powf(x, 1 / 2.4f) - .055f; }

int main(int n, char **s) {
  if (n < 6) { fprintf(stderr, "turntable size samples yaw tilt out.rgba\n"); return 1; }
  int size = atoi(s[1]), spp = atoi(s[2]); yaw = atof(s[3]); tilt = atof(s[4]);
  lamp[0] = (Lamp){norm(v(-.62f, .78f, .62f)), cosf(27 * PI / 180), mul(v(1, .93f, .84f), 7.5f)};
  lamp[1] = (Lamp){norm(v(.95f, .25f, -.35f)), cosf(20 * PI / 180), mul(v(.72f, .82f, 1), 5.5f)};
  uint8_t *px = malloc(size * size * 4); const float back = 6, wide = 1.03f / sqrtf(back * back - 1.06f);
  int grid = (int)ceilf(sqrtf(spp));
  for (int y = 0; y < size; y++) for (int x = 0; x < size; x++) {
    V c = v(0, 0, 0); float a = 0; seed = (y * 7919 + x) * 2654435761u + 77; seed |= 1; rnd(); rnd();
    for (int i = 0; i < grid * grid; i++) {
      float u = ((x + (i % grid + rnd()) / grid) / size * 2 - 1) * wide, w = (1 - (y + (i / grid + rnd()) / grid) / size * 2) * wide, k;
      V q = trace(v(0, 0, back), norm(v(u, w, -1)), &k);
      float top = fmaxf(q.x, fmaxf(q.y, q.z)); if (top > 6) q = mul(q, 6 / top);
      c = add(c, q); a += k;
    }
    uint8_t *o = px + (y * size + x) * 4; if (a > 0) c = mul(c, 1 / a);
    o[0] = film(c.x) * 255 + .5f; o[1] = film(c.y) * 255 + .5f; o[2] = film(c.z) * 255 + .5f; o[3] = a / (grid * grid) * 255 + .5f;
  }
  FILE *f = fopen(s[5], "wb"); if (!f) return 1;
  fwrite(px, 4, size * size, f); fclose(f); return 0;
}
