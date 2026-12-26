import 'dart:math' as m;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'core/art.dart';
import 'core/motion.dart';
import 'core/pen.dart';
import 'core/stage.dart';

/// A sample to replace: three critters to flick between, pet and feed.
/// It shows one example of each technique the skill describes.
class App extends Scene {
  App(super.clock) {
    // The first screen arrives one piece after another.
    for (var i = 0; i < arrive.length; i++) {
      clock.after(.08 + i * .07, () => arrive[i].to(1));
    }
    _planBlink();
  }

  static const names = ['Sprout', 'Cloud', 'Pebble'];
  static const arts = ['sprout', 'cloud', 'pebble'];
  static const papers = [Color(0xFFFFF4DF), Color(0xFFE9F2FD), Color(0xFFF1EDF7)];
  static const inks = [Color(0xFFB4691C), Color(0xFF3F6FA6), Color(0xFF66578A)];
  static const ink = Color(0xFF1C1B22), soft = Color(0xFF6E6C78), white = Color(0xFFFFFFFF);

  /// Distance between neighbours in the carousel.
  static const double pitch = 290;

  int current = 0;
  final List<int> fed = [0, 0, 0];
  late final page = Spring(clock, 0, response: .42, damping: .86);
  late final arrive = [for (var i = 0; i < 4; i++) Spring(clock, 0, response: .45, damping: .62)];
  late final hop = Spring(clock, 0, response: .38, damping: .42);
  late final joy = Spring(clock, 0, response: .25, damping: 1);
  late final count = Spring(clock, 1, response: .3, damping: .5);
  late final sheet = Spring(clock, 0, response: .4, damping: .88);
  late final blink = Spring(clock, 0, response: .11, damping: 1);
  final List<(int, Spring)> _berries = [];

  double _grabbed = 0;
  int _joys = 0;
  final _chance = m.Random(7);

  bool get sheetOpen => sheet.target == 1;

  // ------------------------------------------------------------- actions

  void _buzz(Future<void> Function() f) {
    if (!replaying) f();
  }

  void go(int i, {double? velocity}) {
    final to = i.clamp(0, names.length - 1);
    if (to != current) _buzz(HapticFeedback.selectionClick);
    current = to;
    page.to(to.toDouble(), velocity: velocity);
  }

  void pet() {
    _buzz(HapticFeedback.lightImpact);
    hop.kick(clock.reduceMotion ? 0 : 9);
    _smile();
  }

  void _smile() {
    final mine = ++_joys;
    joy.to(1);
    clock.after(1.2, () {
      if (mine == _joys) joy.to(0);
    });
  }

  void feed() {
    _buzz(HapticFeedback.lightImpact);
    final who = current, flight = Spring(clock, 0, response: .5, damping: 1)..to(1);
    _berries.add((who, flight));
    // It is eaten when it gets there, not when the button is pressed.
    clock.after(.36, () {
      _berries.removeWhere((b) => b.$2 == flight);
      clock.remove(flight);
      fed[who]++;
      count.kick(6);
      hop.kick(clock.reduceMotion ? 0 : 5);
      _smile();
    });
  }

  void toggleSheet(bool open) {
    _buzz(HapticFeedback.selectionClick);
    sheet.to(open ? 1 : 0);
  }

  @override
  bool get canBack => sheetOpen;

  @override
  bool back() {
    if (!sheetOpen) return false;
    toggleSheet(false);
    return true;
  }

  void _planBlink() => clock.after(2 + _chance.nextDouble() * 3, () {
        blink.to(1);
        clock.after(.09, () => blink.to(0));
        _planBlink();
      });

  // ------------------------------------------------------------- painting

  double get _floor => height * .56;

  @override
  void paint(Pen p) {
    _paper(p);
    _title(p);
    _carousel(p);
    _button(p);
    _notes(p);
  }

  void _paper(Pen p) {
    final x = page.x.clamp(0.0, names.length - 1.0), i = x.floor().clamp(0, names.length - 2);
    p.c.drawRect(Rect.fromLTWH(0, 0, Scene.width, height), Paint()..color = Color.lerp(papers[i], papers[i + 1], x - i)!);
  }

  void _title(Pen p) {
    final a = arrive[0].x, y = safe.top + 44;
    p.fade(a, () {
      p.text('Little friends', 24, y + 12 * (1 - a), 34, w: FontWeight.w700, col: ink);
      p.at(24, y + 30, scale: count.x, () => p.text('Berries eaten: ${fed[current]}', 0, 0, 17, col: soft, tabular: true));
    });
    p.hit(Rect.fromLTWH(24, y + 14, 200, 22), 'count', label: 'Berries eaten', value: '${fed[current]}');
  }

  void _carousel(Pen p) {
    p.hit(
      Rect.fromLTWH(0, _floor - 270, Scene.width, 330),
      'carousel',
      grab: Grab(
        down: () => page.snap(page.x),
        start: () => _grabbed = page.x,
        move: (d) => page.snap(rubber(_grabbed - d.dx / pitch, 0, names.length - 1.0, give: .5)),
        // Where the flick would coast to decides the page; the finger's own
        // speed carries into the spring, so letting go is not noticeable.
        end: (v) => go(landing(page.x, -v.dx / pitch).round().clamp(current - 1, current + 1), velocity: -v.dx / pitch),
      ),
    );
    for (var i = 0; i < names.length; i++) {
      final off = i - page.x;
      if (off.abs() > 1.6) continue;
      final near = unit(1 - off.abs()), a = arrive[1].x;
      final x = Scene.width / 2 + off * pitch, lift = i == current ? hop.x * 60 : 0.0;
      final size = lerp(.52, .74, smooth(near)) * a;
      // The shadow stays on the floor and shrinks as its owner leaves it.
      final w = (150 - lift.clamp(0, 80)) * size;
      p.c.drawOval(Rect.fromCenter(center: Offset(x, _floor), width: w, height: w * .13), Paint()..color = const Color(0x1F28203A));
      // Volume is kept: taller when rising, wider when landing.
      final stretch = 1 + (i == current ? hop.v * .012 : 0).clamp(-.12, .12);
      p.at(x, _floor - lift, scale: size / stretch, scaleY: size * stretch, turn: off * .06, () {
        p.at(-200, -364, () {
          Art.of(arts[i]).paint(p.c,
              tags: {joy.x > .5 && i == current ? 'happy' : 'calm'},
              // Neighbours look towards the middle; the middle one looks at you.
              gaze: off > 0 ? m.pi : 0,
              reach: unit(off.abs() * 1.6),
              blink: unit(blink.x),
              border: 9);
        });
      });
      if (i == current && !sheetOpen) {
        p.hit(Rect.fromCenter(center: Offset(x, _floor - 120), width: 210, height: 240), 'critter', label: names[i], value: joy.target == 1 ? 'Happy' : 'Calm', tap: pet);
      } else if (!sheetOpen) {
        p.hit(Rect.fromCenter(center: Offset(x, _floor - 90), width: 130, height: 180), 'critter$i', label: 'Show ${names[i]}', tap: () => go(i));
      }
    }
    for (final (who, s) in _berries) {
      final t = s.x, x = Scene.width / 2 + (who - page.x) * pitch;
      // Along a curve, so it is thrown rather than slid.
      final at = Offset(lerp(Scene.width / 2, x, t), lerp(_buttonTop, _floor - 62, t) - 120 * m.sin(m.pi * t));
      p.at(at.dx, at.dy, scale: lerp(.42, .24, t), turn: t * 5, () => p.at(-50, -50, () => Art.of('berry').paint(p.c, border: 5)));
    }
    final a = arrive[2].x;
    p.fade(a, () {
      p.text(names[current], Scene.width / 2, _floor + 48 + 10 * (1 - a), 22, w: FontWeight.w600, col: ink, align: .5);
      p.text('About ${names[current]}', Scene.width / 2, _floor + 74 + 10 * (1 - a), 15, w: FontWeight.w500, col: inks[current], align: .5);
    });
    p.hit(Rect.fromCenter(center: Offset(Scene.width / 2, _floor + 69), width: 150, height: 32), 'about', label: 'About ${names[current]}', tap: () => toggleSheet(true));
  }

  double get _buttonTop => height - safe.bottom - 74;

  void _button(Pen p) {
    final a = arrive[3].x, r = Rect.fromLTWH(24, _buttonTop, Scene.width - 48, 54);
    p.fade(a, () {
      p.at(r.center.dx, r.center.dy + 20 * (1 - a), scale: 1 - .04 * press('feed'), () {
        final b = Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height);
        p.box(b, 18, Color.lerp(inks[current], ink, .18 * press('feed'))!);
        p.text('Give a berry', 0, 6, 17, w: FontWeight.w600, col: white, align: .5);
      });
    });
    if (!sheetOpen) p.hit(r, 'feed', label: 'Give a berry', tap: feed);
  }

  void _notes(Pen p) {
    final s = sheet.x;
    if (s < .002) return;
    p.c.drawRect(Rect.fromLTWH(0, 0, Scene.width, height), Paint()..color = Color.fromRGBO(20, 16, 30, .32 * unit(s)));
    // Registered after everything below it, so it covers those touches too.
    if (sheetOpen) p.hit(Rect.fromLTWH(0, 0, Scene.width, height), 'shade', label: 'Close', tap: () => toggleSheet(false));
    const h = 250.0;
    final top = height - h * s;
    p.box(Rect.fromLTWH(8, top, Scene.width - 16, h + 60), 34, white);
    p.box(Rect.fromLTWH(Scene.width / 2 - 18, top + 9, 36, 5), 2.5, const Color(0xFFD5D4DB));
    p.text(names[current], 32, top + 58, 28, w: FontWeight.w700, col: ink);
    const about = [
      ['Grows best on a sunny sill.', 'Hums when nobody is listening.'],
      ['Has never once rained indoors.', 'Naps in the afternoon.'],
      ['Older than the garden wall.', 'Very good at staying put.'],
    ];
    for (var i = 0; i < 2; i++) {
      final a = ramp(s, .35 + i * .15, .8 + i * .15);
      p.fade(a, () => p.text(about[current][i], 32, top + 96 + i * 28 + 8 * (1 - a), 17, col: soft));
    }
    if (sheetOpen) {
      p.hit(
        Rect.fromLTWH(8, top, Scene.width - 16, h),
        'sheet',
        label: '${names[current]}. ${about[current].join(' ')}',
        grab: Grab(
          down: () => _grabbed = sheet.x,
          move: (d) => sheet.snap(rubber(_grabbed - d.dy / h, 0, 1, give: .08)),
          end: (v) => sheet.to(landing(sheet.x, -v.dy / h) < .5 ? 0 : 1, velocity: -v.dy / h),
        ),
      );
    }
  }
}
