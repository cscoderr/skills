import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'stage.dart';

/// One finger from down to up: (frame, x, y) at 60 fps, in design points.
typedef Stroke = List<(double, double, double)>;

/// Scripted touches, sent through the same code as real ones.
class Player {
  Player(this.scene, this.strokes) {
    scene.replaying = true;
  }
  final Scene scene;
  final List<Stroke> strokes;

  static Offset _at(Stroke s, double f) {
    for (var i = 0; i < s.length - 1; i++) {
      final (a, x0, y0) = s[i];
      final (b, x1, y1) = s[i + 1];
      if (f <= b) return Offset.lerp(Offset(x0, y0), Offset(x1, y1), unit((f - a) / (b - a)))!;
    }
    return Offset(s.last.$2, s.last.$3);
  }

  void feed(int frame) {
    for (var i = 0; i < strokes.length; i++) {
      final s = strokes[i], a = s.first.$1.round(), b = s.last.$1.round();
      if (frame < a || frame > b) continue;
      final p = _at(s, frame.toDouble()), t = frame / 60;
      if (frame == a) {
        scene.down(i, p, t);
      } else {
        // A lift where the finger already was must not add a movement.
        if (p != _at(s, frame - 1)) scene.move(i, p, t);
        if (frame == b) scene.up(i, p, t);
      }
    }
  }

  Offset? finger(int f) {
    for (final s in strokes) {
      if (f >= s.first.$1 && f <= s.last.$1 + 1) return _at(s, f.toDouble());
    }
    return null;
  }

  /// One frame: touches, then a sixtieth of a second, then paint. Painting
  /// every frame matters because it is what registers the touchable areas.
  void frame(int f, Canvas c) {
    if (f == 0) scene.render(Canvas(ui.PictureRecorder()));
    feed(f);
    if (f > 0) scene.clock.step(1 / 60);
    scene.render(c);
  }

  void paintFinger(Canvas c, int f) {
    final p = finger(f);
    if (p == null) return;
    c.drawCircle(p, 11, Paint()..color = const Color(0x66808088));
  }
}

File get _request => File('${Directory.systemTemp.path}/capture_request.json');

/// Built with --dart-define=DEMO=true. Plays the script on screen in a loop;
/// or, when scripts/capture.sh has left a request, writes exact frames as PNGs.
class Demo extends StatelessWidget {
  const Demo({super.key, required this.create, required this.strokes, required this.length});
  final Scene Function(Clock) create;
  final List<Stroke> strokes;
  final int length;

  @override
  Widget build(BuildContext context) => Directionality(
      textDirection: TextDirection.ltr, child: _request.existsSync() ? _Capture(this) : DemoPlayback(this));
}

class DemoPlayback extends StatefulWidget {
  const DemoPlayback(this.demo, {super.key});
  final Demo demo;
  @override
  State<DemoPlayback> createState() => DemoPlaybackState();
}

class DemoPlaybackState extends State<DemoPlayback> with SingleTickerProviderStateMixin {
  static const pause = 60;
  final _repaint = ValueNotifier(0);
  late final Ticker _ticker;
  late Player player;
  Duration _last = Duration.zero;
  double _due = 0;
  int frame = 0;

  @override
  void initState() {
    super.initState();
    _restart();
    _ticker = createTicker(_tick)..start();
  }

  void _restart() {
    frame = 0;
    player = Player(widget.demo.create(Clock()), widget.demo.strokes);
    player.frame(0, Canvas(ui.PictureRecorder()));
  }

  void _tick(Duration t) {
    _due += ((t - _last).inMicroseconds * 60 / 1e6).clamp(0, 6);
    _last = t;
    // Half a frame of slack keeps display jitter from doubling steps.
    while (_due >= .5) {
      _due -= 1;
      frame >= widget.demo.length + pause ? _restart() : player.frame(++frame, Canvas(ui.PictureRecorder()));
    }
    _repaint.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _repaint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Center(
          child: AspectRatio(
            aspectRatio: Scene.width / 874,
            child: ClipRect(child: CustomPaint(painter: _PlaybackPainter(this, _repaint), size: Size.infinite)),
          ),
        ),
      );
}

class _PlaybackPainter extends CustomPainter {
  _PlaybackPainter(this.s, Listenable repaint) : super(repaint: repaint);
  final DemoPlaybackState s;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / Scene.width);
    s.player.scene.render(canvas);
    s.player.paintFinger(canvas, s.frame);
  }

  @override
  bool shouldRepaint(_PlaybackPainter old) => true;
}

class _Capture extends StatefulWidget {
  const _Capture(this.demo);
  final Demo demo;
  @override
  State<_Capture> createState() => _CaptureState();
}

class _CaptureState extends State<_Capture> {
  String _status = 'Capturing frames';

  @override
  void initState() {
    super.initState();
    _run().catchError((Object e) {
      if (mounted) setState(() => _status = 'Capture failed: $e');
    });
  }

  /// "0:600:20,33" is every 20th frame up to 600, and frame 33.
  static Set<int> parse(String s) => {
        for (final part in s.split(','))
          if (part.split(':').map(int.parse).toList() case final n)
            if (n.length == 1) n[0] else for (var i = n[0]; i < n[1]; i += n.length > 2 ? n[2] : 1) i,
      };

  Future<void> _run() async {
    final job = jsonDecode(_request.readAsStringSync()) as Map<String, dynamic>;
    // Used once: the next launch plays on screen.
    _request.deleteSync();
    final run = job['run'] as String, want = parse(job['frames'] as String), last = want.reduce((a, b) => a > b ? a : b);
    // Every run has its own folder, so old frames can never pass for new ones.
    final dir = Directory('${Directory.systemTemp.path}/capture/$run')..createSync(recursive: true);
    final player = Player(widget.demo.create(Clock()), widget.demo.strokes);
    for (var f = 0; f <= last; f++) {
      final rec = ui.PictureRecorder(), c = Canvas(rec)..scale(2);
      player.frame(f, c);
      player.paintFinger(c, f);
      final pic = rec.endRecording();
      if (want.contains(f)) {
        final img = await pic.toImage((Scene.width * 2).round(), 874 * 2);
        final png = await img.toByteData(format: ui.ImageByteFormat.png);
        File('${dir.path}/${'$f'.padLeft(4, '0')}.png').writeAsBytesSync(png!.buffer.asUint8List());
        img.dispose();
      }
      pic.dispose();
      if (f % 40 == 0) await Future<void>.delayed(Duration.zero);
    }
    File('${dir.path}/done').writeAsStringSync('${want.length}');
    if (mounted) setState(() => _status = 'Captured ${want.length} frames. Relaunch to watch the demo.');
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
      color: const Color(0xFFFFFFFF),
      child: Center(child: Text(_status, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF000000), fontSize: 17))));
}
