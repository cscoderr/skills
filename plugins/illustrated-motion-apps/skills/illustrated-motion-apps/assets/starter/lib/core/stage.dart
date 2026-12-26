import 'dart:math' as m;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'pen.dart';

/// Everything on screen: its state, its touches and how it is painted.
/// Extend this. Split a big app into several parts that each own their state
/// and have their own `paint(Pen)`, and call them from here in depth order.
abstract class Scene {
  Scene(this.clock) {
    clock.onStep = step;
    clock.ambient = () => gliding;
  }

  /// All measurements are points on a canvas this wide.
  static const double width = 402;

  /// Shorter screens shrink the canvas so at least this much height fits.
  static const double minHeight = 700;

  final Clock clock;
  double height = 874;
  EdgeInsets safe = const EdgeInsets.only(top: 62, bottom: 34);

  /// The text size chosen in the system settings, 1 when normal.
  double type = 1;

  /// Set while a replay drives the scene, to silence haptics and idle chance.
  bool replaying = false;

  void paint(Pen p);
  void step(double dt) {}

  /// Return true while non-spring motion (a glide, a counter) needs frames.
  bool get gliding => false;

  /// True while there is something for [back] to close, so that Android's back
  /// gesture comes here first and leaves the app only when this is false.
  bool get canBack => false;

  /// The left-edge swipe, and Back on Android. Return false when there is nothing to go back to.
  bool back() => false;

  void render(Canvas c) {
    final p = Pen(c, type: type);
    paint(p);
    hits = p.hits;
  }

  // ------------------------------------------------------------- touches

  List<Hit> hits = const [];
  Hit? _tapHit, _grabHit;
  int? _finger;
  Offset _start = Offset.zero;
  bool _moved = false, _edge = false;
  final List<(double, Offset)> _trail = [];
  final Map<String, Spring> _press = {};

  /// 0 at rest to 1 held, for shrinking or tinting what is under the finger.
  double press(String id) => _press[id]?.x ?? 0;
  void _setPress(String id, double to) =>
      (_press[id] ??= Spring(clock, 0, response: .22, damping: 1)).to(to);

  /// [t] is the time of the event in seconds: the clock's own time stands
  /// still while it sleeps, so it cannot be used for speed.
  void down(int id, Offset at, double t) {
    if (_finger != null) return;
    _finger = id;
    _start = at;
    _moved = false;
    _edge = at.dx < 20;
    _trail
      ..clear()
      ..add((t, at));
    final under = hits.reversed.where((h) => h.rect.contains(at));
    _tapHit = under.where((h) => h.tap != null).firstOrNull;
    _grabHit = under.where((h) => h.grab != null).firstOrNull;
    _grabHit?.grab!.down?.call();
    if (_tapHit != null) _setPress(_tapHit!.id, 1);
    clock.wake();
  }

  void move(int id, Offset at, double t) {
    if (id != _finger) return;
    _trail.add((t, at));
    if (_trail.length > 24) _trail.removeAt(0);
    if (!_moved && (at - _start).distance > 8) {
      _moved = true;
      if (_tapHit != null) _setPress(_tapHit!.id, 0);
      if (!_edge) _grabHit?.grab!.start?.call();
      // Count from here, so the content does not leap by the slop.
      _start = at;
    }
    if (_moved && !_edge) _grabHit?.grab!.move?.call(at - _start);
    clock.wake();
  }

  void up(int id, Offset at, double t) {
    if (id != _finger) return;
    final v = _velocity(t);
    if (_moved && _edge && at.dx - _start.dx > 0 && (at.dx - _start.dx > 70 || v.dx > 400)) {
      back();
      _release(Offset.zero);
    } else if (_moved) {
      _release(v);
    } else {
      final tap = _tapHit;
      _release(Offset.zero);
      if (tap != null && tap.rect.inflate(12).contains(at)) tap.tap!();
    }
  }

  void cancel(int id) {
    if (id == _finger) _release(Offset.zero);
  }

  void _release(Offset v) {
    _finger = null;
    if (_tapHit != null) _setPress(_tapHit!.id, 0);
    _grabHit?.grab!.end?.call(v);
    _tapHit = _grabHit = null;
    clock.wake();
  }

  /// Average over the last 50 ms. A finger that paused before lifting has none.
  Offset _velocity(double t) {
    final recent = _trail.where((e) => t - e.$1 <= .05).toList();
    if (recent.length < 2) return Offset.zero;
    return (recent.last.$2 - recent.first.$2) / m.max(.008, recent.last.$1 - recent.first.$1);
  }
}

/// Shows a [Scene] on any screen: fills a phone, centres on anything wider.
class Stage extends StatefulWidget {
  const Stage(this.create, {super.key});
  final Scene Function(Clock) create;
  @override
  State<Stage> createState() => StageState();
}

class StageState extends State<Stage> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final clock = Clock();
  late final Scene scene = widget.create(clock);
  final _spoken = ValueNotifier<List<Hit>>(const []);
  String _signature = '';
  double scale = 1, inset = 0, _checked = -1;
  bool _holdsBack = false;

  @override
  void initState() {
    super.initState();
    clock.addListener(_speak);
    clock.addListener(_claimBack);
    WidgetsBinding.instance.addObserver(this);
    clock.attach(this);
  }

  @override
  Future<bool> didPopRoute() async => scene.canBack && scene.back();

  /// Tells Android whether Back is for the app or for the system.
  void _claimBack() {
    if (scene.canBack == _holdsBack) return;
    _holdsBack = scene.canBack;
    SystemNavigator.setFrameworkHandlesBack(_holdsBack);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    clock.dispose();
    _spoken.dispose();
    super.dispose();
  }

  /// Refreshes what VoiceOver sees a few times a second, and once at rest.
  void _speak() {
    if (!SemanticsBinding.instance.semanticsEnabled) return;
    if (clock.now - _checked < .25 && _checked <= clock.now) return;
    _checked = clock.now;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final v = [for (final h in scene.hits) if (h.label != null) h];
      final sig = [for (final h in v) '${h.label}|${h.value}|${h.selected}|${h.enabled}|${h.rect.left.round()}|${h.rect.top.round()}'].join(';');
      if (sig == _signature) return;
      _signature = sig;
      _spoken.value = v;
      // Look once more when things have stopped.
      clock.after(.3, () {});
    });
  }

  Offset _local(PointerEvent e) => Offset((e.localPosition.dx - inset) / scale, e.localPosition.dy / scale);
  double _time(PointerEvent e) => e.timeStamp.inMicroseconds / 1e6;

  Rect _global(Rect r) => Rect.fromLTRB(inset + r.left * scale, r.top * scale, inset + r.right * scale, r.bottom * scale);

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context), size = mq.size;
    scale = m.min(size.width / Scene.width, size.height / Scene.minHeight);
    inset = (size.width - Scene.width * scale) / 2;
    clock.reduceMotion = mq.disableAnimations;
    scene
      ..height = size.height / scale
      ..safe = mq.padding / scale
      ..type = mq.textScaler.scale(17) / 17;
    clock.wake();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) => scene.down(e.pointer, _local(e), _time(e)),
        onPointerMove: (e) => scene.move(e.pointer, _local(e), _time(e)),
        onPointerUp: (e) => scene.up(e.pointer, _local(e), _time(e)),
        onPointerCancel: (e) => scene.cancel(e.pointer),
        child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: _ScenePainter(scene, scale, inset), isComplex: true, willChange: true)),
          Positioned.fill(
            child: ValueListenableBuilder(
              valueListenable: _spoken,
              builder: (_, hits, _) => Stack(children: [
                for (final h in hits)
                  Positioned.fromRect(
                    rect: _global(h.rect),
                    child: Semantics(
                      container: true,
                      label: h.label,
                      value: h.value,
                      button: h.tap != null || h.assist != null,
                      enabled: h.enabled ? null : false,
                      selected: h.selected ? true : null,
                      slider: h.adjust != null ? true : null,
                      onTap: h.enabled ? h.assist ?? h.tap : null,
                      increasedValue: h.adjust == null ? null : h.after?.call(1) ?? h.value,
                      decreasedValue: h.adjust == null ? null : h.after?.call(-1) ?? h.value,
                      onIncrease: h.adjust == null ? null : () => h.adjust!(1),
                      onDecrease: h.adjust == null ? null : () => h.adjust!(-1),
                      child: const SizedBox.expand(),
                    ),
                  ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.scene, this.scale, this.inset) : super(repaint: scene.clock);
  final Scene scene;
  final double scale, inset;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.translate(inset, 0);
    canvas.scale(scale);
    scene.render(canvas);
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.scene != scene || old.scale != scale || old.inset != inset;
}
