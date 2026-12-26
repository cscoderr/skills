import 'dart:math' as m;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../core/motion.dart';
import '../../core/pen.dart';

/// A tiny character that peeks over an edge, watches the finger and ducks when touched.
class Peeper {
  Peeper(this.clock, this.seed, {this.box = false}) {
    clock.after(1.2 + seed * .7 % 1.9, _rise);
  }
  final Clock clock;
  final int seed;

  /// Hides in a cardboard box instead of behind an edge.
  final bool box;
  late final up = Spring(clock, 0, response: .42, damping: .55),
      _look = Spring(clock, 0, response: .24, damping: .8),
      _shut = Spring(clock, 0, response: .1, damping: 1);
  late final _chance = m.Random(seed);
  Offset _at = Offset.zero;
  int _turn = 0;

  /// Set while off screen.
  bool idle = false;

  void _rise() {
    final mine = ++_turn;
    if (!idle) {
      up.to(.8 + .25 * _chance.nextDouble(), response: .42, damping: .5);
      _look.to(_chance.nextBool() ? 1 : -1);
      clock.after(.7, () => mine == _turn ? _look.to(-_look.target) : null);
      clock.after(1.5, () {
        if (mine != _turn) return;
        _shut.to(1);
        clock.after(.1, () => _shut.to(0));
      });
    }
    clock.after(2.6 + _chance.nextDouble() * 2.5, () {
      if (mine != _turn) return;
      if (!clock.reduceMotion) up.to(box ? .12 : 0, response: .3, damping: .8);
      clock.after(1.2 + _chance.nextDouble() * 2.4, () => mine == _turn ? _rise() : null);
    });
  }

  /// Reacts to a touch at [o].
  void startle(Offset o) {
    if (idle || (o - _at.translate(0, -16)).distance > 54) {
      _look.to(((o.dx - _at.dx) / 70).clamp(-1, 1));
      return;
    }
    final mine = ++_turn;
    up.to(0, response: .16, damping: 1);
    clock.after(1.1, () => mine == _turn ? _rise() : null);
  }

  /// [edge] is the middle of the line it hides behind. Paint the covering shape afterwards.
  void paint(Pen p, Offset edge, Color col, {double size = 1}) {
    _at = edge;
    final k = clock.reduceMotion ? 1.0 : up.x;
    final light = Color.lerp(col, const Color(0xFFFFFFFF), .3)!;
    void eyes(double y, Color c) {
      for (final s in [-1.0, 1.0]) {
        p.box(
          Rect.fromCenter(center: Offset(s * 8 + _look.x * 5, y), width: 7, height: 17 * (1 - .88 * unit(_shut.x))),
          3.5,
          c,
        );
      }
    }

    p.at(edge.dx, edge.dy, scale: size, () {
      if (!box) {
        if (k < .02) return;
        p.at(0, 6 + 44 * (1 - k), turn: _look.x * .06, () {
          final r = const Rect.fromLTRB(-27, -46, 27, 30);
          p.c.drawRRect(
            RRect.fromRectAndRadius(r, const Radius.circular(27)),
            Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [light, col]),
          );
          eyes(-22, const Color(0xFF17172A));
        });
        return;
      }
      const card = Color(0xFFD9A066), shade = Color(0xFFB87F48);
      p.box(const Rect.fromLTRB(-30, -34, 30, 14), 5, const Color(0xFF6B4526));
      p.at(0, 30 * (1 - k) - 14, () {
        final r = const Rect.fromLTRB(-23, -38, 23, 34);
        p.c.save();
        p.c.clipRect(Rect.fromLTRB(-40, -80, 40, 14 - 30 * (1 - k)));
        p.c.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(23)),
          Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [light, col]),
        );
        eyes(-14, const Color(0xFF17172A));
        p.c.restore();
      });
      p.box(const Rect.fromLTRB(-33, -20, 33, 26), 5, card);
      p.box(const Rect.fromLTRB(-7, -20, 7, 26), 0, const Color(0xFFEBC48F));
      p.at(0, -20 - 34 * unit(k), turn: -.16 * k + _look.x * .07, () {
        p.box(const Rect.fromLTRB(-37, -11, 37, 3), 4, shade);
        p.box(const Rect.fromLTRB(-7, -11, 7, 3), 0, const Color(0xFFEBC48F));
      });
    });
  }
}
