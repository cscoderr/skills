import 'dart:math' as m;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// An object seen from every side: all angles in one picture, row by row,
/// made by turntable.py. Frame 0 faces the viewer.
class Turntable {
  Turntable(this.atlas, {this.frames = 36}) : columns = m.sqrt(frames).ceil();

  /// Load when it is about to be shown and [dispose] when it is gone: a
  /// picture of 6 x 6 frames of 480 px takes 33 MB of memory.
  static Future<Turntable> load(String asset, {int frames = 36, AssetBundle? bundle}) async {
    final data = await (bundle ?? rootBundle).load(asset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    return Turntable(image, frames: frames);
  }

  final ui.Image atlas;
  final int frames, columns;
  static final _paint = Paint()..filterQuality = FilterQuality.medium;

  /// Draws it in [r], turned by [turns] (1 is once round, to the right).
  /// Between two angles both are drawn, so that a slow turn does not tick.
  void paint(Canvas c, Rect r, double turns, {double opacity = 1}) {
    final at = turns * frames, i = at.floor(), part = at - i, s = atlas.width / columns;
    void one(int i, double a) {
      if (a < .02) return;
      // Half a pixel in, or the neighbouring frame bleeds along the edges.
      final from = Rect.fromLTWH(i % frames % columns * s, i % frames ~/ columns * s, s, s).deflate(.5);
      c.drawImageRect(atlas, from, r, _paint..color = Color.fromRGBO(0, 0, 0, a * opacity.clamp(0, 1)));
    }

    final mix = part * part * (3 - 2 * part);
    if (mix < .98) one(i, 1);
    one(i + 1, mix);
  }

  void dispose() => atlas.dispose();
}

/// A [Turntable] that is turned with a finger, keeps turning when flicked, and
/// can be turned by a quarter with a screen reader or the arrow keys.
class TurntableView extends StatefulWidget {
  const TurntableView(this.object, {super.key, required this.label, this.size = 280, this.start = -.07});
  final Turntable object;

  /// What it is, for a screen reader: "Gold star".
  final String label;
  final double size, start;
  @override
  State<TurntableView> createState() => _TurntableViewState();
}

class _TurntableViewState extends State<TurntableView> with SingleTickerProviderStateMixin {
  late final turns = ValueNotifier(widget.start);
  late final Ticker _ticker = createTicker(_tick);
  double _speed = 0;
  double? _goal;
  Duration _last = Duration.zero;

  void _tick(Duration t) {
    final dt = ((t - _last).inMicroseconds / 1e6).clamp(0.0, .05);
    _last = t;
    if (_goal case final goal?) {
      turns.value += (goal - turns.value) * (1 - m.exp(-dt * 12));
      if ((goal - turns.value).abs() < .002) {
        turns.value = goal;
        _stop();
      }
      return;
    }
    turns.value += _speed * dt;
    _speed *= m.exp(-dt * 2.4);
    if (_speed.abs() < .03) _stop();
  }

  void _stop() {
    _goal = null;
    _speed = 0;
    _ticker.stop();
  }

  void _run() {
    _last = Duration.zero;
    if (!_ticker.isActive) _ticker.start();
  }

  void _step(double by) {
    final goal = ((_goal ?? turns.value) + by);
    if (MediaQuery.disableAnimationsOf(context)) {
      _stop();
      turns.value = goal;
    } else {
      _goal = goal;
      _run();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Once across the object is half a turn, so it follows the finger.
    final perPoint = .5 / widget.size;
    return Semantics(
      container: true,
      image: true,
      label: widget.label,
      value: 'Turned ${((turns.value % 1) * 360).round()} degrees',
      increasedValue: 'Turned right',
      decreasedValue: 'Turned left',
      onIncrease: () => _step(.25),
      onDecrease: () => _step(-.25),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowRight): () => _step(.125),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _step(-.125),
        },
        child: Focus(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragDown: (_) => _stop(),
            onHorizontalDragUpdate: (d) => turns.value += d.delta.dx * perPoint,
            onHorizontalDragEnd: (d) {
              _speed = (d.velocity.pixelsPerSecond.dx * perPoint).clamp(-3, 3);
              if (!MediaQuery.disableAnimationsOf(context)) _run();
            },
            child: CustomPaint(size: Size.square(widget.size), painter: _TurntablePainter(widget.object, turns)),
          ),
        ),
      ),
    );
  }
}

class _TurntablePainter extends CustomPainter {
  _TurntablePainter(this.object, this.turns) : super(repaint: turns);
  final Turntable object;
  final ValueNotifier<double> turns;
  @override
  void paint(Canvas c, Size s) => object.paint(c, Offset.zero & s, turns.value);
  @override
  bool shouldRepaint(_TurntablePainter old) => old.object != object || old.turns != turns;
}
