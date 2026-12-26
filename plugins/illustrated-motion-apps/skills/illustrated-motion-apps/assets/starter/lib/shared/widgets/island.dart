import 'dart:math' as m;
import 'dart:ui';

import '../../core/motion.dart';
import '../../core/pen.dart';

/// A message that comes out of the Dynamic Island as a drop of ink, and is
/// swallowed again. Without an island it comes from above the screen.
///
/// Width, height, place and words each have their own spring, so that they can
/// lead and follow: it falls narrow, opens wide, then speaks.
class Island {
  Island(this.clock, {this.feel});
  final Clock clock;

  /// Called with 'drop' when it lets go and 'gulp' when it is swallowed.
  final void Function(String)? feel;

  static const double tall = 76, black = 37;
  static const _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);

  late final _wide = Spring(clock, 0), _tall = Spring(clock, 0), _down = Spring(clock, 0), _say = Spring(clock, 0);
  late final _isle = Spring(clock, 0, response: .4, damping: .36), _nudge = Spring(clock, 0, response: .3, damping: .6);
  String title = '', body = '', act = '';
  void Function()? _then;
  void Function(Pen p, double size)? _picture;
  bool out = false;
  int _turn = 0;
  double _pull = 0;

  void _later(double t, void Function() f) {
    final mine = _turn;
    clock.after(t, () {
      if (mine == _turn) f();
    });
  }

  /// [picture] is drawn round 0, 0 as wide as it is told. [act] is a button.
  void tell(String title, String body, {void Function(Pen p, double size)? picture, String act = '', void Function()? then, double seconds = 5}) {
    this
      ..title = title
      ..body = body
      ..act = act;
    _then = then;
    _picture = picture;
    _turn++;
    _pull = 0;
    // One that is out already only changes its words, with a nudge.
    if (out) {
      _say
        ..snap(.4)
        ..to(1, response: .3, damping: .7);
      if (!clock.reduceMotion) _nudge.kick(9);
      return _later(seconds, hide);
    }
    out = true;
    feel?.call('drop');
    if (!clock.reduceMotion) _isle.kick(5);
    _down.to(1, response: .46, damping: .66);
    _tall.to(.12, response: .3, damping: .8);
    _later(.09, () {
      _wide.to(1, response: .5, damping: .62);
      _tall.to(1, response: .46, damping: .6);
    });
    _later(.2, () => _say.to(1, response: .36, damping: .74));
    _later(seconds, hide);
  }

  /// Words first, then it draws itself in, rises, and is swallowed.
  void hide() {
    if (!out) return;
    out = false;
    _turn++;
    _say.to(0, response: .2, damping: 1);
    _tall.to(.9, response: .2, damping: 1);
    _later(.05, () => _wide.to(0, response: .4, damping: .84));
    _later(.11, () => _tall.to(0, response: .36, damping: .8));
    _later(.17, () => _down.to(0, response: .44, damping: 1));
    _later(.44, () {
      feel?.call('gulp');
      if (!clock.reduceMotion) _isle.kick(8);
    });
  }

  void _do() {
    final f = _then;
    _then = null;
    hide();
    f?.call();
  }

  /// Paint it last. [top] is the safe area: above 50 there is an island.
  void paint(Pen p, double width, double top, {double Function(String id)? press}) {
    if (!out && _down.x < .004 && _wide.x.abs() < .004 && _isle.settled) return;
    final mid = width / 2, has = top > 50, swell = _isle.x, wide = width - 24;
    final isle = Rect.fromCenter(center: Offset(mid, 32.5 + swell * 1.5), width: 126 + swell * 22, height: black + swell * 9);
    final rest = has ? top + 6 : top + 4, from = has ? 14.0 : -90.0;
    // Pulled down it stretches; pushed up it squeezes.
    final h = lerp(black, tall, _tall.x) + (_pull > 0 ? _pull * .5 : _pull * .12);
    final y = lerp(from, rest, _down.x) + (_pull < 0 ? _pull * .8 : _pull * .2);
    final w = lerp(has ? 122 : 150, wide, _wide.x) + _nudge.x * 8;
    final r = Rect.fromLTWH(mid - w / 2, y, w, m.max(8, h)), round = m.min(r.height / 2, 36.0), away = unit((r.top - isle.bottom) / 24);
    p.shadow(r.deflate(4), round, blur: 34, dy: 12, a: .26 * unit(_down.x) * unit(_tall.x));

    // While they are close and moving, both are blurred together and the edge
    // is made sharp again: what is near enough flows into one, like ink.
    final still = _down.settled && _tall.settled && _isle.settled;
    final runny = has && !still ? 8.5 * unit((1.35 - away) * 1.6) * unit(_isle.v.abs() + _down.v.abs() + (1 - _down.x).abs() * 20) : 0.0;
    if (runny > .4) {
      final all = Rect.fromLTWH(0, -40, width, top + 180);
      p.c
        ..saveLayer(all, Paint()..colorFilter = const ColorFilter.matrix([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 16, -1912]))
        ..saveLayer(all, Paint()..imageFilter = ImageFilter.blur(sigmaX: runny, sigmaY: runny, tileMode: TileMode.decal));
    }
    p.box(r, round, _black);
    if (has) {
      p.box(isle, isle.height / 2, _black);
      // A neck joins them: full while they overlap, thin as they part, gone
      // once it snaps.
      if (away < 1 && (!out || _down.x < .98 || _tall.x < .9)) _neck(p, mid, r, isle);
    }
    if (runny > .4) {
      p.c
        ..restore()
        ..restore();
    }
    if (_say.x > .02) {
      p.c.save();
      p.c.clipRRect(RRect.fromRectAndRadius(r, Radius.circular(round)));
      final s = _say.x;
      p.fade(unit(s * 1.3 - .3), () => p.at(mid, r.center.dy - 8 * (1 - s), scale: lerp(.82, 1, s), () => _words(p, wide, press?.call('undo') ?? 0)));
      p.c.restore();
    }
    if (!out) return;
    final all = Rect.fromLTWH(12, rest, wide, tall);
    p.hit(all, 'note',
        label: '$title. $body',
        grab: Grab(
          move: (d) => _pull = rubber(d.dy, -30, 0, give: 40),
          end: (v) {
            // The springs take over from where the finger was.
            final moved = (_pull < 0 ? _pull * .8 : _pull * .2) / (rest - from), go = _pull < -12 || v.dy < -300;
            _down
              ..snap(_down.x + moved)
              ..to(1, response: .4, damping: .6);
            if (_pull > 0) {
              _tall
                ..snap(_tall.x + _pull * .5 / (tall - black))
                ..to(1, response: .4, damping: .5);
            }
            _pull = 0;
            if (go) hide();
          },
        ));
    if (act.isNotEmpty) p.hit(Rect.fromLTRB(all.right - 96, all.top + 8, all.right - 6, all.bottom - 8), 'undo', label: act, tap: _do);
  }

  void _words(Pen p, double wide, double press) {
    final k = p.type.clamp(1.0, 1.2), left = -wide / 2 + 14, room = act.isEmpty ? wide - 100 : wide - 186;
    p.at(left + 24, 0, () => _picture?.call(p, 48));
    p.text(title, left + 60, -3, 16 * k, w: FontWeight.w700, col: _white, maxWidth: room);
    p.text(body, left + 60, 17 * k, 14 * k, col: const Color(0xFFB4B4BD), maxWidth: room);
    if (act.isEmpty) return;
    p.at(wide / 2 - 51, 0, scale: 1 - .07 * press, () {
      p.box(const Rect.fromLTRB(-37, -19, 37, 19), 19, const Color(0xFF2C2C31));
      p.text(act, 0, 5.5 * k, 15 * k, w: FontWeight.w700, col: _white, align: .5, maxWidth: 66);
    });
  }

  void _neck(Pen p, double mid, Rect r, Rect isle) {
    final gap = r.top - isle.bottom, a = isle.width / 2, thin = 1 - unit(_wide.x * 4), b = m.min(r.width / 2, a * 1.1);
    final neck = m.min(a, b) * m.pow(unit((24 - gap) / 40), 1.5) + .8;
    final y0 = isle.center.dy, y1 = lerp(r.top + 8, r.center.dy, thin), ym = lerp(isle.bottom, r.top, .5);
    final reach = (isle.bottom - y0) * .55, foot = m.max(4.0, (y1 - r.top) * .55), ink = Paint()..color = _black;
    for (final s in [-1.0, 1.0]) {
      p.c.drawPath(
          Path()
            ..moveTo(mid, y0)
            ..lineTo(mid + s * a, y0)
            ..cubicTo(mid + s * a, y0 + reach * 1.5, mid + s * neck, ym - m.max(2, gap * .3), mid + s * neck, ym)
            ..cubicTo(mid + s * neck, ym + m.max(2, gap * .3), mid + s * b, y1 - foot, mid + s * b, y1)
            ..lineTo(mid, y1)
            ..close(),
          ink);
    }
    p.c.drawRect(Rect.fromLTRB(mid - .5, y0, mid + .5, y1), ink);
  }
}
