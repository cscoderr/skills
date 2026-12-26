import 'dart:math' as m;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../core/kit.dart';
import '../../core/motion.dart';
import '../../core/pen.dart';

/// Controls that keep their own springs. Make each once, in the scene, and
/// call its `paint` where it belongs; that also makes it touchable.

const _bold = FontWeight.w600;

/// The main button. Its words change in place, so it can answer the user,
/// name an amount, or say what is still missing.
class Cta {
  Cta(this.clock, this._now);
  final Clock clock;
  String _now, _was = '';
  late final _turn = Spring(clock, 1, response: .3, damping: 1);
  late final _on = Spring(clock, 1, response: .25, damping: 1);
  late final _shake = Spring(clock, 0, response: .18, damping: .3);

  void _say(String s) {
    if (s == _now) return;
    _was = _now;
    _now = s;
    _turn
      ..snap(0)
      ..to(1);
  }

  /// While not [enabled] it stays readable and answers a tap with a small
  /// shake, so [label] should then tell what to do: "Pick a day first".
  void paint(
    Pen p,
    Rect r,
    String id, {
    required String label,
    required VoidCallback tap,
    required double press,
    Kit kit = const Kit(),
    Color? fill,
    Color? on,
    bool enabled = true,
    double radius = Corner.button,
  }) {
    _say(label);
    if (_on.target != (enabled ? 1 : 0)) _on.to(enabled ? 1 : 0);
    final f = Color.lerp(kit.off, fill ?? kit.accent, unit(_on.x))!,
        t = Color.lerp(kit.onOff, on ?? kit.onAccent, unit(_on.x))!;
    p.at(r.center.dx + _shake.x * 60, r.center.dy, scale: 1 - .035 * press, () {
      final b = Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height);
      p.box(b, radius, Color.lerp(f, const Color(0xFF000000), .08 * press)!);
      // The words grow with the user's text size as far as the button allows.
      final k = unit(_turn.x), big = 17 * p.type.clamp(1.0, 1.35);
      if (k < 1) {
        p.fade(
          1 - k * 2,
          () => p.text(_was, 0, big * .36 - 12 * k, big, w: _bold, col: t, align: .5, maxWidth: r.width - 32),
        );
      }
      p.fade(
        k * 2 - 1,
        () => p.text(_now, 0, big * .36 + 12 * (1 - k), big, w: _bold, col: t, align: .5, maxWidth: r.width - 32),
      );
    });
    p.hit(r, id, label: label, enabled: enabled, tap: enabled ? tap : () => _shake.kick(clock.reduceMotion ? 0 : 3));
  }
}

/// A whole number whose digits roll. Each place turns on its own, so 109 to
/// 110 moves two wheels and leaves the first alone.
class Digits {
  Digits(this.clock, int start, {this.decimals = 0}) : _value = start {
    _fit();
    for (final w in _wheels) {
      w.snap(w.target);
    }
  }
  final Clock clock;

  /// How many of the digits come after a point: 24 with one reads 2.4.
  final int decimals;
  int _value;
  int get value => _value;
  final List<Spring> _wheels = [];

  void to(int v) {
    if (v == _value || v < 0) return;
    _value = v;
    _fit();
  }

  void _fit() {
    var place = 1;
    for (var i = 0; i < m.max('$_value'.length, decimals + 1) || i < _wheels.length; i++, place *= 10) {
      final want = (_value ~/ place).toDouble();
      if (i == _wheels.length) _wheels.add(Spring(clock, 0, response: .5, damping: .9));
      final w = _wheels[i];
      // At most one turn and a bit: more is a blur, not a number.
      if ((want - w.x).abs() > 12) w.x = want - 12 * (want - w.x).sign;
      w.to(want);
    }
  }

  /// Baseline at [y]. Returns the width. The caller gives it a label. With
  /// [comma] thousands are set apart: 1,240.
  double paint(
    Pen p,
    double x,
    double y,
    double size, {
    FontWeight w = FontWeight.w700,
    Color col = const Color(0xFF111113),
    double align = 0,
    bool comma = false,
  }) {
    final cell = Pen.layout('0', size, w, col, 0, null, true).width,
        n = m.max('$_value'.length, decimals + 1),
        gap = comma ? size * .27 : 0.0,
        point = decimals > 0 ? size * .27 : 0.0;
    double before(int i) => i * cell + (i ~/ 3) * gap + (i >= decimals ? point : 0);
    final width = before(n - 1) + cell, right = x - width * align + width;
    // A window as tall as the digits, so that they never roll over other words.
    p.c.save();
    p.c.clipRect(Rect.fromLTRB(x - width * align - size, y - size * .8, right + size, y + size * .2));
    for (var i = 0; i < _wheels.length; i++) {
      final at = _wheels[i].x, low = at.floor(), part = at - low, mid = right - before(i) - cell / 2;
      for (final (d, off) in [(low, -part), (low + 1, 1 - part)]) {
        if (d < 0 || (d == 0 && i > decimals)) continue;
        p.fade(
          1 - off.abs() * 1.15,
          () => p.text('${d % 10}', mid, y + off * size * .8, size, w: w, col: col, align: .5, tabular: true),
        );
      }
      if (decimals > 0 && i == decimals) p.text('.', mid + cell / 2 + point / 2, y, size, w: w, col: col, align: .5);
      if (comma && i > 0 && i % 3 == 0) {
        p.fade(unit(at), () => p.text(',', mid + cell / 2 + gap / 2, y, size, w: w, col: col, align: .5));
      }
    }
    p.c.restore();
    return width;
  }
}

/// A ruler that slides under a fixed pointer.
class Dial {
  Dial(
    this.clock, {
    required this.from,
    required this.to,
    required int start,
    this.pitch = 14,
    this.major = 4,
    required this.changed,
  }) : value = start,
       _at = start.toDouble() {
    at.snap(_at);
  }
  final Clock clock;
  final int from, to, major;
  final double pitch;
  final void Function(int) changed;
  final double _at;
  int value;
  double _held = 0;
  late final at = Spring(clock, _at, response: .42, damping: .92);

  void set(int v, {double? velocity}) {
    final to = v.clamp(from, this.to);
    at.to(to.toDouble(), velocity: velocity);
    _tell(to);
  }

  void _tell(int v) {
    if (v == value) return;
    value = v;
    HapticFeedback.selectionClick();
    changed(v);
  }

  void paint(
    Pen p,
    Rect r,
    String id, {
    required String label,
    required String Function(int) say,
    Color ink = const Color(0xFF1C1B22),
    Color mark = const Color(0xFF3D5BD9),
  }) {
    final mid = r.center.dx, reach = r.width / 2;
    for (var i = m.max(from, (at.x - reach / pitch).floor()); i <= m.min(to, (at.x + reach / pitch).ceil()); i++) {
      final x = (i - at.x) * pitch, near = unit(1 - x.abs() / (pitch * 3)), big = (i - from) % major == 0;
      final h = r.height * ((big ? .5 : .3) + .22 * smooth(near));
      p.fade(
        unit((reach - x.abs()) / 60) * (big ? .9 : .5),
        () => p.box(Rect.fromCenter(center: Offset(mid + x, r.center.dy), width: 3, height: h), 1.5, ink),
      );
    }
    p.box(Rect.fromCenter(center: r.center, width: 5, height: r.height), 2.5, mark);
    p.hit(
      r,
      id,
      label: label,
      value: say(value),
      adjust: (by) => set(value + by),
      after: (by) => say((value + by).clamp(from, to)),
      grab: Grab(
        down: () => _held = at.x,
        start: () => _held = at.x,
        move: (d) {
          at.snap(rubber(_held - d.dx / pitch, from.toDouble(), to.toDouble(), give: 2.5));
          _tell(at.x.round().clamp(from, to));
        },
        end: (v) => set(landing(at.x, -v.dx / pitch).round(), velocity: (-v.dx / pitch).clamp(-60.0, 60.0)),
      ),
    );
  }
}

/// Press and hold until it has filled. For a moment that should feel weighty.
/// Letting go early drains it. A screen reader's double tap does it at once.
class Hold {
  Hold(this.clock, {this.seconds = 1.4, required this.done});
  final Clock clock;
  final double seconds;
  final VoidCallback done;
  double fill = 0;
  bool held = false, finished = false;
  int _ticks = 0;

  void reset() {
    fill = 0;
    held = finished = false;
  }

  void _finish() {
    if (finished) return;
    finished = true;
    held = false;
    fill = 1;
    HapticFeedback.mediumImpact();
    done();
  }

  void _start() {
    if (finished || held) return;
    held = true;
    clock.run((dt) {
      if (finished) return false;
      fill = unit(fill + (held ? dt / seconds : -dt / .3));
      final t = (fill * 8).floor();
      if (held && t > _ticks) HapticFeedback.selectionClick();
      _ticks = t;
      if (fill >= 1) _finish();
      return !finished && (held || fill > 0);
    });
  }

  /// Draw the thing itself from [fill]; this only makes [r] touchable.
  void touch(Pen p, Rect r, String id, {required String label}) => p.hit(
    r,
    id,
    label: label,
    assist: _finish,
    grab: Grab(down: _start, end: (_) => held = false),
  );
}

enum Slid { ready, waiting, done }

/// Slide to confirm, for what is hard to undo. [slid] should start the work;
/// set [state] when the answer comes, so it never claims more than is true.
class Slide {
  Slide(this.clock, {required this.slid});
  final Clock clock;
  final VoidCallback slid;
  Slid _state = Slid.ready;
  late final at = Spring(clock, 0, response: .36, damping: .86);
  late final _words = Spring(clock, 1, response: .3, damping: 1);
  double _held = 0;

  Slid get state => _state;
  set state(Slid s) {
    if (s == _state) return;
    _state = s;
    at.to(s == Slid.ready ? 0 : 1);
    _words
      ..snap(0)
      ..to(1);
  }

  void _go() {
    if (_state != Slid.ready) return;
    HapticFeedback.mediumImpact();
    state = Slid.waiting;
    slid();
  }

  void paint(
    Pen p,
    Rect r,
    String id, {
    required String ready,
    required String waiting,
    required String done,
    Kit kit = const Kit(),
    void Function(Pen p, double size)? knob,
  }) {
    const pad = 5.0;
    final size = r.height - pad * 2, way = r.width - size - pad * 2, x = r.left + pad + way * at.x;
    p.box(r, r.height / 2, Color.lerp(kit.off, kit.accent, unit(at.x))!);
    final words = switch (_state) {
      Slid.ready => ready,
      Slid.waiting => waiting,
      Slid.done => done,
    };
    // The words make room for the knob, whichever side it is on.
    final mid = r.center.dx + size / 2 * (_state == Slid.ready ? 1 : -1);
    p.fade(
      _words.x * (_state == Slid.ready ? unit(1 - at.x * 1.8) : 1),
      () => p.text(
        words,
        mid,
        r.center.dy + 6,
        17,
        w: _bold,
        col: _state == Slid.ready ? kit.onOff : kit.onAccent,
        align: .5,
        maxWidth: r.width - size - 40,
      ),
    );
    p.at(x + size / 2, r.center.dy, turn: at.x * m.pi * 2, () {
      p.c.drawCircle(Offset.zero, size / 2, Paint()..color = kit.card);
      if (knob != null) {
        knob(p, size);
      } else {
        p.c.drawPath(
          Path()
            ..moveTo(-3, -7)
            ..lineTo(4, 0)
            ..lineTo(-3, 7),
          Paint()
            ..color = kit.ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );
      }
    });
    p.hit(
      r,
      id,
      label: words,
      enabled: _state == Slid.ready,
      assist: _state == Slid.ready ? _go : null,
      grab: _state != Slid.ready
          ? null
          : Grab(
              down: () => _held = at.x,
              move: (d) => at.snap(unit(_held + d.dx / way)),
              end: (v) => landing(at.x, v.dx / way) > .85 && at.x > .3 ? _go() : at.to(0, velocity: v.dx / way),
            ),
    );
  }
}

/// A sheet from the bottom that is dragged away. While it is open, nothing
/// beneath it can be touched or read aloud.
class Sheet {
  Sheet(this.clock);
  final Clock clock;
  late final x = Spring(clock, 0, response: .4, damping: .9);
  double _held = 0;

  bool get open => x.target == 1;
  void show() => x.to(1, response: .4, damping: .9);
  void hide() => x.to(0, response: .32, damping: 1);

  /// [inside] gets the sheet's rectangle and how far it has opened. Call this
  /// after everything that lies beneath.
  void paint(
    Pen p,
    Size screen,
    double tall,
    void Function(Rect r, double open) inside, {
    Kit kit = const Kit(),
    double shade = .36,
    double inset = 8,
    void Function(Rect r)? behind,
  }) {
    final s = x.x;
    if (s < .002) return;
    p.c.drawRect(Offset.zero & screen, Paint()..color = Color.fromRGBO(12, 10, 24, shade * unit(s)));
    final r = Rect.fromLTWH(inset, screen.height - (tall + inset) * s, screen.width - inset * 2, tall);
    if (open) {
      p.hits.clear();
      p.hit(Offset.zero & screen, 'shade', label: 'Close', tap: hide);
      p.hit(
        r,
        'sheet',
        grab: Grab(
          down: () => _held = x.x,
          move: (d) => x.snap(rubber(_held - d.dy / tall, 0, 1, give: .06)),
          end: (v) => landing(x.x, -v.dy / tall) < .5
              ? x.to(0, response: .32, damping: 1, velocity: -v.dy / tall)
              : x.to(1, velocity: -v.dy / tall),
        ),
      );
    }
    behind?.call(r);
    // A bounce lifts it a little: paint on below, so no gap opens.
    p.box(Rect.fromLTRB(r.left, r.top, r.right, r.bottom + (s > 1 ? inset + 40 : 0)), Corner.sheet, kit.card);
    p.box(
      Rect.fromCenter(center: Offset(r.center.dx, r.top + 11), width: 36, height: 5),
      2.5,
      kit.line.withValues(alpha: .5),
    );
    inside(r, s);
  }
}

/// A speech bubble that grows from its tail and re-fits when the words change.
class Say {
  Say(this.clock);
  final Clock clock;
  String _text = '';
  String get text => _text;
  late final size = Spring(clock, 0, response: .34, damping: .8);

  void say(String s) {
    if (s == _text && size.target == 1) return;
    _text = s;
    size
      ..snap(s.isEmpty ? size.x : .7)
      ..to(s.isEmpty ? 0 : 1);
  }

  /// [tip] is where the tail points, just above who is speaking.
  void paint(
    Pen p,
    Offset tip, {
    double maxWidth = 260,
    Color fill = const Color(0xFFFFFFFF),
    Color ink = const Color(0xFF1C1B22),
    double from = Gap.margin,
    double to = 382,
    String id = 'say',
  }) {
    if (size.x < .02 || _text.isEmpty) return;
    final big = 17 * p.type.clamp(1.0, 1.5);
    final one = Pen.layout(_text, big, _bold, ink, 0, null, false).width + 2, inner = m.min(one, maxWidth - 36);
    final h = p.para(_text, 0, 0, 17, width: inner, w: _bold, maxType: 1.5, measure: true), w = inner + 36;
    final left = (tip.dx - w / 2).clamp(from, m.max(from, to - w)).toDouble(),
        r = Rect.fromLTWH(left - tip.dx, -h - 34, w, h + 22);
    p.at(tip.dx, tip.dy, scale: size.x, () {
      p.fade(size.x * 1.6, () {
        p.box(r, 20, fill);
        p.c.drawPath(
          Path()
            ..moveTo(-9, -13)
            ..quadraticBezierTo(-3, -6, 0, 0)
            ..quadraticBezierTo(3, -6, 9, -13)
            ..close(),
          Paint()..color = fill.withValues(alpha: fill.a * unit(size.x * 1.6)),
        );
        p.para(_text, r.center.dx, r.top + 11, 17, width: inner, w: _bold, col: ink, align: .5, maxType: 1.5);
      });
    });
    p.hit(r.shift(tip), id, label: _text);
  }
}

/// Where you are in a flow: one bar per step, filled up to now.
class Steps {
  Steps(this.clock, this.count);
  final Clock clock;
  final int count;
  late final at = Spring(clock, 0, response: .45, damping: 1);

  void paint(Pen p, Rect r, {required Color on, required Color off}) {
    final w = (r.width - 6 * (count - 1)) / count;
    for (var i = 0; i < count; i++) {
      final b = Rect.fromLTWH(r.left + i * (w + 6), r.top, w, r.height), f = unit(at.x + 1 - i);
      p.box(b, r.height / 2, off);
      if (f > 0) p.box(Rect.fromLTWH(b.left, b.top, m.max(b.height, b.width * f), b.height), r.height / 2, on);
    }
    p.hit(r, 'steps', label: 'Step ${at.target.round() + 1} of $count');
  }
}

/// A floating tab bar for 3 to 5 places, always with their names.
class Tabs {
  Tabs(this.clock, this.names, {int start = 0}) : assert(names.length > 1 && names.length < 6), _start = start;
  final Clock clock;
  final List<String> names;
  final int _start;
  late final at = Spring(clock, _start.toDouble(), response: .34, damping: .68);
  late final _hop = [for (final _ in names) Spring(clock, 0, response: .36, damping: .36)];
  int get current => at.target.round();

  void paint(
    Pen p,
    Rect r, {
    required void Function(int) go,
    required void Function(Pen p, int i, Color col, double on) icon,
    required Color bar,
    required Color pill,
    required Color ink,
    required Color soft,
  }) {
    const pad = 5.0;
    final w = (r.width - pad * 2) / names.length, tall = r.height - pad * 2;
    p.box(r, r.height / 2, bar);
    p.box(Rect.fromLTWH(r.left + pad + w * at.x, r.top + pad, w, tall), tall / 2, pill);
    for (var i = 0; i < names.length; i++) {
      final on = unit(1 - (at.x - i).abs()), col = Color.lerp(soft, ink, on)!, x = r.left + pad + w * (i + .5);
      p.at(
        x,
        r.top + r.height * .38 - 5 * _hop[i].x,
        scale: 1 + .16 * _hop[i].x,
        turn: .1 * _hop[i].x,
        () => icon(p, i, col, on),
      );
      p.text(names[i], x, r.bottom - r.height * .2, 11, w: _bold, col: col, align: .5, maxWidth: w - 4);
      p.hit(
        Rect.fromLTWH(r.left + pad + w * i, r.top, w, r.height),
        'tab$i',
        label: names[i],
        value: 'Tab ${i + 1} of ${names.length}',
        selected: current == i,
        tap: () {
          if (!clock.reduceMotion) _hop[i].kick(9);
          go(i);
        },
      );
    }
  }
}
