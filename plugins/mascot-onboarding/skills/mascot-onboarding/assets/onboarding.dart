import 'dart:math' as m;

import 'package:flutter/widgets.dart';

import 'core/kit.dart';
import 'core/motion.dart';
import 'shared/widgets/controls.dart';
import 'core/pen.dart';
import 'core/stage.dart';

/// Everything the user said. Saved after every step, so that leaving in the
/// middle is not starting again. A null was skipped and has a default.
class Answers {
  int step = 0, minutes = 20;
  int? part;
  bool? reminder;

  Map<String, Object?> toJson() => {'step': step, 'minutes': minutes, 'part': part, 'reminder': reminder};
  Answers();
  Answers.from(Map<String, Object?> j)
      : step = j['step'] as int? ?? 0,
        minutes = j['minutes'] as int? ?? 20,
        part = j['part'] as int?,
        reminder = j['reminder'] as bool?;
}

/// A first run in five steps, led by one character that never leaves the
/// screen: hello, how long, when, reminder, plan. Replace the words, the
/// character and [_body]; keep the shape.
class Onboarding extends Scene {
  Onboarding(super.clock, {Answers? answers, this.save, this.askReminder, this.finished}) : a = answers ?? Answers() {
    at = Spring(clock, a.step.toDouble(), response: .5, damping: .9);
    _steps.at.snap(a.step.toDouble());
    _dial = Dial(clock, from: 1, to: 12, start: a.minutes ~/ 5, pitch: 30, major: 3, changed: (v) {
      a.minutes = v * 5;
      _digits.to(a.minutes);
    });
    _digits = Digits(clock, a.minutes);
    if (a.part != null) _picked[a.part!].snap(1);
    clock.after(.35, () => _reply(''));
    _blinks();
  }

  final Answers a;

  /// Called after every page with what to keep.
  final void Function(Answers)? save;

  /// Shows the system's question and says what the user chose.
  final Future<bool> Function()? askReminder;
  final void Function(Answers)? finished;

  static const count = 5;
  static const parts = [('Morning', 'Before the day gets loud', '7:30'), ('Lunch', 'A break that counts', '12:30'), ('Evening', 'To wind down', '20:00')];
  static const kits = [
    Kit(paper: Color(0xFFFFE9C7), accent: Color(0xFF1F5B4C), soft: Color(0xFF6B5A3C), off: Color(0xFFF3DCB4), onOff: Color(0xFF66553A)),
    Kit(paper: Color(0xFFD9F0E3), accent: Color(0xFF1F5B4C), soft: Color(0xFF45645A), off: Color(0xFFC5E2D3), onOff: Color(0xFF3F5C52)),
    Kit(paper: Color(0xFFE6E4FB), accent: Color(0xFF4A3FA8), soft: Color(0xFF5A5779), off: Color(0xFFD5D2F2), onOff: Color(0xFF54516F)),
    Kit(paper: Color(0xFFFFE1DB), accent: Color(0xFFA33A2A), soft: Color(0xFF7A524B), off: Color(0xFFF6CFC7), onOff: Color(0xFF6E4841)),
    Kit(paper: Color(0xFFFFF3D1), accent: Color(0xFF1F5B4C), soft: Color(0xFF6A5B36), off: Color(0xFFF2E3B8), onOff: Color(0xFF635532)),
  ];

  late final Spring at;
  late final Dial _dial;
  late final Digits _digits;
  late final _steps = Steps(clock, count);
  late final _cta = Cta(clock, label);
  late final _say = Say(clock);
  late final _picked = [for (final _ in parts) Spring(clock, 0, response: .3, damping: .8)];
  late final _hop = Spring(clock, 0, response: .38, damping: .42);
  late final _blink = Spring(clock, 0, response: .11, damping: 1);
  final _chance = m.Random(3);
  bool _asking = false;

  int get page => a.step;
  Kit get kit => kits[page];

  // -------------------------------------------------------------- words

  String get _title => const ['I grow when you practise', 'How long can you practise a day?', 'When does it fit best?', 'Shall I remind you?', 'Your plan'][page];

  String get help => switch (page) {
        0 => 'A little every day. That is the whole idea.',
        1 => '${a.minutes} minutes a day is ${(a.minutes * 30 / 60).toStringAsFixed(a.minutes % 10 == 0 && a.minutes * 30 % 60 == 0 ? 0 : 1)} hours in a month',
        2 => 'You can move it any day.',
        3 => 'One quiet message at ${parts[a.part ?? 2].$3}. Nothing else, ever.',
        _ => 'Change it whenever life does.',
      };

  /// The button is the user's answer.
  String get label => switch (page) {
        0 => 'Get started',
        1 => a.minutes <= 10 ? 'That is all I have' : (a.minutes < 45 ? 'Sounds good' : 'Let us go for it'),
        2 => a.part == null ? 'Pick a time first' : '${parts[a.part!].$1} it is',
        3 => 'Remind me at ${parts[a.part ?? 2].$3}',
        _ => 'Start the first ${a.minutes} minutes',
      };

  bool get ready => page != 2 || a.part != null;

  // ------------------------------------------------------------ actions

  void _reply(String s) => _say.say(s.isEmpty ? const ['Hello!', 'Be honest', 'I am always free', 'Only if you like', 'Look at us'][page] : s);

  void _go(int to) {
    a.step = to.clamp(0, count - 1);
    save?.call(a);
    at.to(page.toDouble());
    _steps.at.to(page.toDouble());
    _say.say('');
    final now = page;
    clock.after(.4, () {
      if (now == page) _reply('');
    });
    if (page == count - 1) clock.after(.3, () => _hop.kick(clock.reduceMotion ? 0 : 9));
  }

  Future<void> next() async {
    if (_asking) return;
    if (page == 3) {
      // The system asks now; a second tap must not ask twice.
      _asking = true;
      a.reminder = await askReminder?.call() ?? false;
      _asking = false;
    }
    if (page == count - 1) return finished?.call(a);
    _go(page + 1);
  }

  void skip() {
    if (page == 3) a.reminder = false;
    _go(page + 1);
  }

  void pick(int i) {
    a.part = i;
    for (var k = 0; k < parts.length; k++) {
      _picked[k].to(k == i ? 1 : 0);
    }
    _hop.kick(clock.reduceMotion ? 0 : 4);
    _reply(const ['Early bird, I see', 'With crumbs, then', 'My favourite'][i]);
  }

  @override
  bool get canBack => page > 0;
  @override
  bool back() {
    if (page == 0) return false;
    _go(page - 1);
    return true;
  }

  void _blinks() => clock.after(2 + _chance.nextDouble() * 3, () {
        _blink.to(1);
        clock.after(.09, () => _blink.to(0));
        _blinks();
      });

  // ----------------------------------------------------------- painting

  @override
  void paint(Pen p) {
    final i = at.x.floor().clamp(0, count - 2), t = unit(at.x - i);
    p.c.drawRect(Rect.fromLTWH(0, 0, Scene.width, height), Paint()..color = Color.lerp(kits[i].paper, kits[i + 1].paper, t)!);
    final top = safe.top + 8, button = Rect.fromLTWH(Gap.margin, height - safe.bottom - 16 - Tall.button, Scene.width - Gap.margin * 2, Tall.button);

    if (page > 0) {
      _back(p, Offset(36, top + 22));
      _steps.paint(p, Rect.fromLTWH(68, top + 19, 218, 6), on: kit.accent, off: kit.off);
    }
    if (page == 3) {
      p.text('Not now', Scene.width - Gap.margin, top + 28, 16, w: FontWeight.w600, col: kit.ink, align: 1);
      p.hit(Rect.fromLTWH(Scene.width - 84, top, 72, 44), 'skip', label: 'Not now', tap: skip);
    }

    // What belongs to a page is gone before the next one is there.
    final here = 1 - unit((at.x - page).abs() * 2.2);
    var y = top + 64;
    p.fade(here, () {
      final x = (page - at.x) * 60;
      y += p.para(_title, Gap.margin + x, y, 32, width: 362, w: FontWeight.w700, col: kit.ink, lead: 1.12, maxType: 1.35);
      y += Gap.tight + p.para(help, Gap.margin + x, y + Gap.tight, 17, width: 362, col: kit.soft);
      _input(p, y, button.top, x);
    });
    // The space between the words and the input is the character's.
    // Where large text leaves none, it waits off stage: words come first.
    final feet = _inputTop(p, y, button.top) - 8, room = feet - y - 76;
    if (room > 60) _character(p, feet, m.min(250, room));

    _cta.paint(p, button, 'next', label: label, enabled: ready, kit: kit, press: press('next'), tap: next);
  }

  /// Heights come from the words, so they are right at every text size.
  double _card(Pen p, int i, bool full) =>
      m.max(60, 20 + p.para(parts[i].$1, 0, 0, 17, width: _wide, w: FontWeight.w600, measure: true) + (full ? p.para(parts[i].$2, 0, 0, 15, width: _wide, measure: true) : 0));
  static const _wide = 226.0;

  double _cards(Pen p, bool full) => [for (var i = 0; i < parts.length; i++) _card(p, i, full) + 10].fold(6, (a, b) => a + b);

  /// The second line of each choice goes first when there is no room.
  bool _full(Pen p, double y, double bottom) => y + 10 + _cards(p, true) <= bottom;

  double _planTall(Pen p) => 40 + p.para('1', 0, 0, 28, width: 318, maxType: 1.3, measure: true) + p.para(_plan, 0, 0, 17, width: 318, measure: true) + p.para('1', 0, 0, 15, width: 318, measure: true);

  double _inputTop(Pen p, double y, double bottom) => bottom - switch (page) { 1 => 190, 2 => _cards(p, _full(p, y, bottom)), 4 => _planTall(p) + 22, _ => 28 };

  String get _plan => 'Every ${parts[a.part ?? 2].$1.toLowerCase()} at ${parts[a.part ?? 2].$3}';

  void _input(Pen p, double y, double bottom, double x) {
    final top = _inputTop(p, y, bottom);
    if (page == 1) {
      final w = _digits.paint(p, Scene.width / 2 - 26 + x, top + 74, 80, col: kit.ink, align: .5);
      p.text('min', Scene.width / 2 - 26 + w / 2 + 8 + x, top + 74, 24, w: FontWeight.w600, col: kit.soft);
      _dial.paint(p, Rect.fromLTWH(0, top + 98, Scene.width, 72), 'dial', label: 'Minutes a day', say: (v) => '${v * 5} minutes', ink: kit.ink, mark: kit.accent);
    } else if (page == 2) {
      final full = _full(p, y, bottom);
      var next = top;
      for (var i = 0; i < parts.length; i++) {
        final r = Rect.fromLTWH(Gap.margin + x, next, 362, _card(p, i, full)), on = unit(_picked[i].x), who = parts[i];
        next = r.bottom + 10;
        p.at(r.center.dx, r.center.dy, scale: 1 - .03 * press('part$i'), () {
          final b = Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height);
          if (on > 0) p.box(b.inflate(3 * on), Corner.button + 3, kit.accent);
          p.box(b, Corner.button, kit.card);
          final one = p.para(who.$1, 0, 0, 17, width: _wide, w: FontWeight.w600, measure: true);
          final above = full ? (one + p.para(who.$2, 0, 0, 15, width: _wide, measure: true)) / 2 : one / 2;
          p.para(who.$1, b.left + 18, -above, 17, width: _wide, w: FontWeight.w600, col: kit.ink);
          if (full) p.para(who.$2, b.left + 18, one - above, 15, width: _wide, col: kit.soft);
          p.text(who.$3, b.right - 48, 6, 17 * p.type.clamp(1.0, 1.2), w: FontWeight.w600, col: kit.ink, align: 1, tabular: true);
          _tick(p, Offset(b.right - 28, 0), on);
        });
        p.hit(r, 'part$i', label: '${who.$1}, ${who.$3}. ${who.$2}', selected: a.part == i, tap: () => pick(i));
      }
    } else if (page == 4) {
      final r = Rect.fromLTWH(Gap.margin + x, top, 362, _planTall(p));
      p.shadow(r, Corner.card, a: .1);
      p.box(r, Corner.card, kit.card);
      var line = r.top + 20;
      line += p.para('${a.minutes} minutes', r.left + 22, line, 28, width: 318, w: FontWeight.w700, col: kit.ink, maxType: 1.3);
      line += p.para(_plan, r.left + 22, line, 17, width: 318, col: kit.ink);
      p.para(a.reminder == true ? 'I will remind you once' : 'No reminders', r.left + 22, line, 15, width: 318, col: kit.soft);
      p.hit(r, 'plan', label: 'Your plan: ${a.minutes} minutes. $_plan');
    }
  }

  void _tick(Pen p, Offset o, double on) {
    p.c.drawCircle(
        o,
        11,
        Paint()
          ..color = kit.line
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
    if (on < .02) return;
    p.c.drawCircle(o, 12 * on, Paint()..color = kit.accent);
    p.at(o.dx, o.dy, scale: on, () => _line(p, const [Offset(-5, 0), Offset(-1.5, 4), Offset(5, -4)], kit.onAccent, 2.6));
  }

  void _back(Pen p, Offset o) {
    _line(p, [o + const Offset(4, -8), o + const Offset(-4, 0), o + const Offset(4, 8)], kit.ink, 3);
    p.hit(Rect.fromCenter(center: o, width: 44, height: 44), 'back', label: 'Back', tap: back);
  }

  void _line(Pen p, List<Offset> at, Color col, double w) => p.c.drawPath(
      Path()..addPolygon(at, false),
      Paint()
        ..color = col
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round);

  /// The one character. It stands on [feet] and is [tall] when practising 20
  /// minutes; more minutes, a bigger plant.
  void _character(Pen p, double feet, double tall) {
    final grown = page == 0 ? .5 : unit((_dial.at.x - 1) / 11), size = tall * lerp(.62, 1, grown) / 220;
    final x = Scene.width / 2 + 80 * unit(at.x - 3), lift = _hop.x * 40;
    p.c.drawOval(Rect.fromCenter(center: Offset(x, feet), width: 130 * size, height: 14 * size), Paint()..color = const Color(0x22302010));
    p.at(x, feet - lift, scale: size, scaleY: size * (1 + (_hop.v * .01).clamp(-.1, .1)), () => _body(p, grown));
    _say.paint(p, Offset(x, feet - lift - 218 * size), fill: kit.card, ink: kit.ink);
  }

  /// A seedling in a pot, 220 tall, feet at 0. [grown] from 0 to 1.
  void _body(Pen p, double grown) {
    void leaf(double turn, double long) => p.at(0, -118, turn: turn, () {
          p.c.drawPath(
              Path()
                ..quadraticBezierTo(-long * .42, -long * .5, 0, -long)
                ..quadraticBezierTo(long * .42, -long * .5, 0, 0),
              Paint()..color = const Color(0xFF4FA36C));
        });
    leaf(-.85, 60 + 30 * grown);
    leaf(.85, 60 + 30 * grown);
    leaf(0, 70 + 30 * grown);
    final pot = Path()..addRRect(RRect.fromLTRBAndCorners(-62, -112, 62, 0, bottomLeft: const Radius.circular(34), bottomRight: const Radius.circular(34)));
    p.c.drawPath(pot, Paint()..color = const Color(0xFFE58A5C));
    p.box(const Rect.fromLTWH(-72, -126, 144, 30), 13, const Color(0xFFF2A377));
    final look = page == 1 ? (_dial.at.v * .6).clamp(-5.0, 5.0) : 0.0, open = lerp(.62, 1, grown) * (1 - _blink.x);
    for (final s in [-1.0, 1.0]) {
      p.c.drawOval(Rect.fromCenter(center: Offset(s * 24 + look, -62), width: 13, height: m.max(3, 19 * open)), Paint()..color = const Color(0xFF3B2118));
      p.c.drawOval(Rect.fromCenter(center: Offset(s * 42, -44), width: 16, height: 9), Paint()..color = const Color(0x66D9503C));
    }
    p.c.drawArc(Rect.fromCenter(center: Offset(look, -50), width: 22, height: 18), .3, m.pi - .6, false,
        Paint()
          ..color = const Color(0xFF3B2118)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round);
  }
}
