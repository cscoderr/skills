import 'dart:math' as m;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/services.dart';

/// Vector art described in small text files (assets/art).
///
/// `@name` starts a drawing. Then one shape per line, back to front:
///   f RRGGBB path               fill
///   s RRGGBB width path         round-capped stroke
///   d RRGGBB width on off path  dashed stroke
///   clip path ... endclip       draw inside a shape
///   eye x,y rx,ry tilt pupil     white eye whose round pupil looks around
///
/// Path kinds: S smooth closed, C smooth open, P polygon, L polyline,
/// E ellipse, R rounded rect, B closed run of outward arcs (hair, beards).
/// A `!` after a point makes it a corner. `?tag` lines only draw when that tag
/// is active, which is how expressions are switched.
class Art {
  Art._(this.ops);
  final List<ArtOp> ops;

  static final Map<String, Art> _all = {};
  static Art of(String name) => _all[name] ?? (throw ArgumentError('No drawing called $name'));
  static Iterable<String> get names => _all.keys;

  /// Loads every drawing in the given files. Call before runApp.
  static Future<void> load(List<String> assets) async {
    for (final f in assets) {
      parse(await rootBundle.loadString(f));
    }
  }

  static void parse(String src) {
    List<ArtOp>? cur;
    for (var line in src.split('\n')) {
      line = line.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      if (line.startsWith('@')) {
        cur = [];
        _all[line.substring(1)] = Art._(cur);
        continue;
      }
      cur!.add(ArtOp.parse(line.split(RegExp(r'\s+'))));
    }
    for (final a in _all.values) {
      var inside = false;
      for (final o in a.ops) {
        if (o.kind == 'clip') inside = true;
        o.outline = !inside && (o.kind == 'f' || o.kind == 's');
        if (o.kind == 'endclip') inside = false;
      }
    }
  }

  static final _fill = Paint();
  static final _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// Paints in the art's own units. The eyes look towards [gaze] (radians, 0 is
  /// right, pi/2 down), [reach] 0 straight ahead to 1 fully aside; [blink] 0 open to 1 shut, [border] the white die-cut
  /// margin and [edge] the thin line around it (opaque, as strokes overlap).
  void paint(
    Canvas c, {
    Set<String> tags = const {},
    double gaze = 0,
    double reach = 0,
    double blink = 0,
    double border = 0,
    Color edge = const Color(0xFFE2E2E8),
    Color? tint,
  }) {
    if (border > 0) {
      for (final (w, col) in [
        (border * 2 + 3.2, edge),
        (border * 2, const Color(0xFFFFFFFF)),
      ]) {
        _stroke.color = col;
        for (final o in ops) {
          if (!o.outline || !o.active(tags)) continue;
          _stroke.strokeWidth = w + (o.kind == 's' ? o.width : 0);
          c.drawPath(o.path!, _stroke);
        }
      }
    }
    for (final o in ops) {
      if (!o.active(tags)) continue;
      switch (o.kind) {
        case 'f':
          _fill.color = tint != null && o.color!.computeLuminance() < .5 ? tint : o.color!;
          c.drawPath(o.path!, _fill);
        case 's' || 'd':
          _stroke
            ..color = tint ?? o.color!
            ..strokeWidth = o.width;
          c.drawPath(o.path!, _stroke);
        case 'clip':
          c.save();
          c.clipPath(o.path!);
        case 'endclip':
          c.restore();
        case 'eye':
          _eye(c, o, gaze, reach, blink);
      }
    }
  }

  static void _eye(Canvas c, ArtOp o, double gaze, double reach, double blink) {
    final [x, y, rx, ry, tilt, pupil] = o.eye!;
    c.save();
    c.translate(x, y);
    c.rotate(tilt * m.pi / 180);
    c.scale(1, lerpDouble(1, .07, blink)!);
    final white = Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2);
    _fill.color = const Color(0xFFFFFFFF);
    c.drawOval(white, _fill);
    c.clipPath(Path()..addOval(white));
    final a = gaze - tilt * m.pi / 180;
    final at = Offset(m.cos(a) * (rx - pupil * .7), m.sin(a) * (ry - pupil * .7)) * reach;
    _fill.color = const Color(0xFF241A1C);
    c.drawCircle(at, pupil, _fill);
    _fill.color = const Color(0xFFFFFFFF);
    c.drawCircle(at + Offset(pupil * .32, -pupil * .36), pupil * .26, _fill);
    c.restore();
  }
}

class ArtOp {
  ArtOp(this.kind, this.tag, this.color, this.width, this.path, this.eye);
  final String kind;
  final String? tag;
  final Color? color;
  final double width;
  final Path? path;
  final List<double>? eye;
  bool outline = false;

  bool active(Set<String> tags) => tag == null || tags.contains(tag);

  static ArtOp parse(List<String> t) {
    String? tag;
    if (t[0].startsWith('?')) {
      tag = t[0].substring(1);
      t = t.sublist(1);
    }
    Color col(String h) => Color(0xFF000000 | int.parse(h, radix: 16));
    switch (t[0]) {
      case 'f':
        return ArtOp('f', tag, col(t[1]), 0, _path(t.sublist(2)), null);
      case 's':
        return ArtOp('s', tag, col(t[1]), double.parse(t[2]), _path(t.sublist(3)), null);
      case 'd':
        final p = _dash(_path(t.sublist(5)), double.parse(t[3]), double.parse(t[4]));
        return ArtOp('d', tag, col(t[1]), double.parse(t[2]), p, null);
      case 'clip':
        return ArtOp('clip', tag, null, 0, _path(t.sublist(1)), null);
      case 'eye':
        return ArtOp('eye', tag, null, 0, null, [for (final v in t.skip(1).expand((e) => e.split(','))) double.parse(v)]);
      default:
        return ArtOp(t[0], tag, null, 0, null, null);
    }
  }

  static Path _dash(Path p, double on, double off) {
    final out = Path();
    for (final k in p.computeMetrics()) {
      for (var s = 0.0; s < k.length; s += on + off) {
        out.addPath(k.extractPath(s, m.min(s + on, k.length)), Offset.zero);
      }
    }
    return out;
  }

  static Path _path(List<String> t) {
    final kind = t[0];
    final n = [
      for (final s in t.skip(1))
        for (final v in s.replaceAll('!', '').split(':').first.split(',')) double.parse(v),
    ];
    final p = Path();
    switch (kind) {
      case 'E':
        final rot = n.length > 4 ? n[4] * m.pi / 180 : 0.0;
        final o = Path()..addOval(Rect.fromCenter(center: Offset.zero, width: n[2] * 2, height: n[3] * 2));
        final c = m.cos(rot), s = m.sin(rot);
        return o.transform(
          Float64List.fromList([c, s, 0, 0, -s, c, 0, 0, 0, 0, 1, 0, n[0], n[1], 0, 1]),
        );
      case 'R':
        return p..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(n[0], n[1], n[2], n[3]), Radius.circular(n[4])));
      case 'P' || 'L':
        p.moveTo(n[0], n[1]);
        for (var i = 2; i < n.length; i += 2) {
          p.lineTo(n[i], n[i + 1]);
        }
        if (kind == 'P') p.close();
        return p;
      case 'B':
        final pts = [for (var i = 0; i < n.length; i += 2) Offset(n[i], n[i + 1])];
        final bulge = [for (final s in t.skip(1)) s.contains(':') ? double.parse(s.split(':')[1]) : .3];
        p.moveTo(pts[0].dx, pts[0].dy);
        for (var i = 0; i < pts.length; i++) {
          final a = pts[i], b = pts[(i + 1) % pts.length], d = b - a;
          final k = Offset(d.dy, -d.dx) * (bulge[i] * 4 / 3);
          final c1 = a + k - d * .05, c2 = b + k + d * .05;
          p.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
        }
        return p..close();
    }
    return spline(
      [for (var i = 0; i < n.length; i += 2) Offset(n[i], n[i + 1])],
      kind == 'S',
      [for (final s in t.skip(1)) s.endsWith('!')],
    );
  }

  /// Catmull-Rom through the points, with corners where asked.
  static Path spline(List<Offset> q, bool closed, [List<bool>? corner]) {
    final n = q.length;
    final tan = <Offset?>[
      for (var i = 0; i < n; i++)
        (corner?[i] ?? false) || (!closed && (i == 0 || i == n - 1))
            ? null
            : (q[(i + 1) % n] - q[(i - 1 + n) % n]) / 6,
    ];
    final p = Path()..moveTo(q[0].dx, q[0].dy);
    for (var i = 0; i < (closed ? n : n - 1); i++) {
      final a = q[i], b = q[(i + 1) % n];
      final len = (b - a).distance;
      Offset lim(Offset t) => t.distance <= len * .4 ? t : t * (len * .4 / t.distance);
      final ta = tan[i], tb = tan[(i + 1) % n];
      var c1 = ta == null ? null : a + lim(ta);
      var c2 = tb == null ? null : b - lim(tb);
      if (c1 == null && c2 == null) {
        c1 = a + (b - a) / 3;
        c2 = b - (b - a) / 3;
      }
      c1 ??= a + (c2! - a) / 2;
      c2 ??= b + (c1 - b) / 2;
      p.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
    }
    if (closed) p.close();
    return p;
  }
}
