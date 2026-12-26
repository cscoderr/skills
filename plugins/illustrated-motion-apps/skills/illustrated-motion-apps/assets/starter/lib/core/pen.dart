import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// A finger's drag on a [Hit]. All positions are design points.
class Grab {
  const Grab({this.down, this.start, this.move, this.end});

  /// The finger landed: stop anything still gliding.
  final VoidCallback? down;

  /// The finger travelled far enough to be a drag, not a tap.
  final VoidCallback? start;

  /// Total offset since the drag began.
  final void Function(Offset total)? move;

  /// Finger lifted, with its speed in points per second. Also sent, with zero
  /// speed, when a press ends without dragging, so [down] is always undone.
  final void Function(Offset velocity)? end;
}

/// A touchable region, registered while painting so that what can be touched
/// (and what VoiceOver reads) always matches what is on screen.
class Hit {
  const Hit(this.rect, this.id, {this.label, this.value, this.tap, this.grab, this.selected = false, this.assist, this.adjust, this.after, this.enabled = true});
  final Rect rect;
  final String id;
  final String? label, value;
  final VoidCallback? tap;
  final Grab? grab;
  final bool selected;

  /// What a screen reader's double tap does, where a finger holds or slides.
  final VoidCallback? assist;

  /// Up (1) or down (-1) one step, for dials and sliders.
  final void Function(int by)? adjust;

  /// What [value] will be after such a step; a screen reader wants to know.
  final String Function(int by)? after;

  /// False for a button that is there but cannot be used yet.
  final bool enabled;
}

/// Drawing helpers over a canvas measured in design points.
class Pen {
  Pen(this.c, {this.type = 1});
  final Canvas c;
  final List<Hit> hits = [];
  double _alpha = 1;

  /// The text size the user chose, 1 when normal. [para] follows it.
  final double type;

  static const double minTarget = 44;

  /// Later hits sit on top. Small ones grow to a comfortable 44 pt.
  void hit(Rect r, String id, {String? label, String? value, VoidCallback? tap, Grab? grab, bool selected = false, VoidCallback? assist, void Function(int by)? adjust, String Function(int by)? after, bool enabled = true}) {
    final w = r.width < minTarget ? minTarget : r.width, h = r.height < minTarget ? minTarget : r.height;
    hits.add(Hit(Rect.fromCenter(center: r.center, width: w, height: h), id, label: label, value: value, tap: tap, grab: grab, selected: selected, assist: assist, adjust: adjust, after: after, enabled: enabled));
  }

  /// Draws [f] with its own origin at ([x], [y]).
  void at(double x, double y, VoidCallback f, {double scale = 1, double? scaleY, double turn = 0}) {
    c.save();
    c.translate(x, y);
    if (turn != 0) c.rotate(turn);
    c.scale(scale, scaleY ?? scale);
    f();
    c.restore();
  }

  /// Fades overlapping art as one picture. Costs an offscreen layer.
  void group(double a, VoidCallback f, {Rect? bounds}) {
    if (a <= .004) return;
    if (a >= .996) return f();
    c.saveLayer(bounds, Paint()..color = Color.fromRGBO(0, 0, 0, a));
    f();
    c.restore();
  }

  /// Fades simple, non-overlapping drawing without a layer.
  void fade(double a, VoidCallback f) {
    final was = _alpha;
    _alpha *= a.clamp(0.0, 1.0);
    if (_alpha > .004) f();
    _alpha = was;
  }

  void box(Rect r, double radius, Color col) => c.drawRSuperellipse(
      ui.RSuperellipse.fromRectAndRadius(r, Radius.circular(radius)), Paint()..color = col.withValues(alpha: col.a * _alpha));

  void shadow(Rect r, double radius, {double blur = 20, double dy = 6, double a = .1}) => c.drawRRect(
      RRect.fromRectAndRadius(r.translate(0, dy), Radius.circular(radius)),
      Paint()
        ..color = Color.fromRGBO(20, 20, 45, a * _alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur / 2));

  /// Wrapped text with its top at [y]. Grows with the user's text size, so lay
  /// out what follows from the height it returns. [measure] draws nothing.
  double para(String s, double x, double y, double size,
      {required double width,
      FontWeight w = FontWeight.w400,
      Color col = const Color(0xFF111113),
      double align = 0,
      double lead = 1.32,
      int? maxLines,
      double maxType = 2,
      bool measure = false}) {
    final big = size * type.clamp(1.0, maxType);
    final a = measure ? 1.0 : (_alpha * 48).round() / 48;
    final key = (s, big, w, col, a, width, align, lead, maxLines);
    final was = _cache.remove(key);
    if (was == null && _cache.length > 600) _cache.remove(_cache.keys.first)!.dispose();
    final t = _cache[key] = was ??
        (TextPainter(
          text: TextSpan(
              text: s,
              style: TextStyle(
                fontFamily: big < 20 ? 'CupertinoSystemText' : 'CupertinoSystemDisplay',
                fontSize: big,
                fontWeight: w,
                color: a >= 1 ? col : col.withValues(alpha: col.a * a),
                letterSpacing: tracking(big),
                height: lead,
              )),
          textDirection: TextDirection.ltr,
          textAlign: align == 0 ? TextAlign.left : (align == 1 ? TextAlign.right : TextAlign.center),
          maxLines: maxLines,
          ellipsis: maxLines == null ? null : '…',
        )..layout(minWidth: width, maxWidth: width));
    if (!measure && a > 0) t.paint(c, Offset(x - width * align, y));
    return t.height;
  }

  static final Map<Object, TextPainter> _cache = {};

  static TextPainter layout(String s, double size, FontWeight w, Color col, double track, double? maxWidth, bool tabular) {
    final key = (s, size, w, col, track, maxWidth, tabular);
    // Re-inserting on a hit keeps the most recently used at the end.
    final hit = _cache.remove(key);
    if (hit != null) return _cache[key] = hit;
    if (_cache.length > 600) _cache.remove(_cache.keys.first)!.dispose();
    return _cache[key] = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(
            // SF Pro Text below 20 pt, SF Pro Display from there up.
            fontFamily: size < 20 ? 'CupertinoSystemText' : 'CupertinoSystemDisplay',
            fontSize: size,
            fontWeight: w,
            color: col,
            letterSpacing: track + tracking(size),
            height: 1,
            fontFeatures: tabular ? const [ui.FontFeature.tabularFigures()] : null,
          )),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: maxWidth == null ? null : '…',
    )..layout(maxWidth: maxWidth ?? double.infinity);
  }

  /// Apple's tracking for the system font, which Flutter does not apply.
  static double tracking(double size) {
    const at = [10.0, 11, 12, 13, 14, 15, 16, 17, 18, 20, 22, 24, 28, 34];
    const by = [.12, .06, 0.0, -.08, -.15, -.23, -.31, -.43, -.44, -.45, -.26, .07, .38, .40];
    if (size <= at.first) return by.first;
    for (var i = 1; i < at.length; i++) {
      if (size <= at[i]) return by[i - 1] + (by[i] - by[i - 1]) * (size - at[i - 1]) / (at[i] - at[i - 1]);
    }
    return by.last;
  }

  /// Draws [s] with its baseline at [y] and returns its width.
  /// [align]: 0 left, .5 centre, 1 right.
  double text(String s, double x, double y, double size,
      {FontWeight w = FontWeight.w400, Color col = const Color(0xFF111113), double track = 0, double align = 0, double? maxWidth, bool tabular = false}) {
    // Stepping the opacity keeps fades from filling the cache.
    final a = (_alpha * 48).round() / 48;
    if (a <= 0 || s.isEmpty) return 0;
    final t = layout(s, size, w, a >= 1 ? col : col.withValues(alpha: col.a * a), track, maxWidth, tabular);
    t.paint(c, Offset(x - t.width * align, y - t.computeDistanceToActualBaseline(TextBaseline.alphabetic)));
    return t.width;
  }
}
