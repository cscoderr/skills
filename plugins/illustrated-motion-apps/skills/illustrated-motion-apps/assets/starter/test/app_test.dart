import 'dart:io';
import 'dart:math' as m;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/app.dart';
import 'package:starter/main.dart' show artFiles;
import 'package:starter/script.dart';
import 'package:starter/stage/art.dart';
import 'package:starter/stage/demo.dart';
import 'package:starter/stage/motion.dart';
import 'package:starter/stage/stage.dart';

const screens = {
  'iPhone SE': (Size(375, 667), EdgeInsets.only(top: 20)),
  'iPhone 17': (Size(402, 874), EdgeInsets.only(top: 62, bottom: 34)),
  'iPhone Pro Max': (Size(440, 956), EdgeInsets.only(top: 62, bottom: 34)),
  'iPad': (Size(834, 1194), EdgeInsets.only(top: 24, bottom: 20)),
};

Future<StageState> open(WidgetTester t, {String on = 'iPhone 17', bool still = false}) async {
  final (size, safe) = screens[on]!;
  t.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(t.view.reset);
  await t.pumpWidget(MediaQuery(data: MediaQueryData(size: size, padding: safe, disableAnimations: still), child: const Stage(App.new)));
  await run(t, 1.2);
  return t.state(find.byType(Stage));
}

Future<void> run(WidgetTester t, double seconds) async {
  for (var i = 0; i < seconds * 60; i++) {
    await t.pump(const Duration(microseconds: 16667));
  }
}

/// The centre of a touchable area, in screen points.
Offset at(StageState s, String id) {
  final c = s.scene.hits.lastWhere((h) => h.id == id).rect.center;
  return Offset(s.inset + c.dx * s.scale, c.dy * s.scale);
}

/// Leaves nothing scheduled behind, whatever the test did.
Future<void> close(WidgetTester t) => t.pumpWidget(const SizedBox());

void main() {
  setUpAll(() {
    for (final f in artFiles) {
      Art.parse(File(f).readAsStringSync());
    }
  });

  for (final name in screens.keys) {
    testWidgets('$name: everything touchable is on screen and works', (t) async {
      final s = await open(t, on: name), app = s.scene as App, size = screens[name]!.$1;
      for (final id in ['critter', 'about', 'feed']) {
        final r = app.hits.lastWhere((h) => h.id == id).rect;
        expect(r.top * s.scale, greaterThanOrEqualTo(0), reason: id);
        expect(r.bottom * s.scale, lessThanOrEqualTo(size.height), reason: id);
      }
      await t.tapAt(at(s, 'feed'));
      await run(t, 1);
      expect(app.fed[0], 1);
      await t.flingFrom(at(s, 'critter'), const Offset(-120, 0), 900);
      await run(t, 1);
      expect(app.current, 1);
      expect(app.page.x, closeTo(1, .01));
      expect(t.takeException(), isNull);
      await close(t);
    });
  }

  testWidgets('a flick can be caught and thrown back without a jump', (t) async {
    final s = await open(t), app = s.scene as App;
    await t.flingFrom(const Offset(300, 400), const Offset(-120, 0), 900);
    await run(t, .1);
    final was = app.page.x;
    expect(was, inExclusiveRange(0, 1));
    final g = await t.startGesture(const Offset(150, 400));
    await run(t, .2);
    expect(app.page.x, closeTo(was, .001), reason: 'held still under the finger');
    await g.up();
    await run(t, 1);
    expect(app.page.x, closeTo(app.current.toDouble(), .01), reason: 'never left between pages');
    await close(t);
  });

  testWidgets('the edge swipe closes the sheet', (t) async {
    final s = await open(t), app = s.scene as App;
    await t.tapAt(at(s, 'about'));
    await run(t, .6);
    expect(app.sheetOpen, isTrue);
    await t.dragFrom(const Offset(4, 400), const Offset(160, 0));
    await run(t, .6);
    expect(app.sheetOpen, isFalse);
    await close(t);
  });

  testWidgets('Reduce Motion removes the overshoot', (t) async {
    final s = await open(t, still: true), app = s.scene as App;
    app.go(1);
    var most = 0.0;
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(microseconds: 16667));
      most = m.max(most, app.page.x);
    }
    expect(most, lessThanOrEqualTo(1.0001));
    await close(t);
  });

  testWidgets('the clock sleeps when nothing moves', (t) async {
    final s = await open(t);
    var asleep = 0;
    for (var i = 0; i < 300; i++) {
      await t.pump(const Duration(microseconds: 16667));
      if (!s.clock.awake) asleep++;
    }
    // Idle life (a blink every few seconds) is allowed; constant work is not.
    expect(asleep, greaterThan(200));
    await close(t);
  });

  testWidgets('hundreds of random touches leave it in a sound state', (t) async {
    final s = await open(t), app = s.scene as App, r = m.Random(3);
    for (var i = 0; i < 250; i++) {
      final from = Offset(r.nextDouble() * 402, r.nextDouble() * 874);
      if (r.nextBool()) {
        await t.tapAt(from);
      } else {
        final g = await t.startGesture(from);
        await g.moveBy(Offset(r.nextDouble() * 300 - 150, r.nextDouble() * 300 - 150));
        await t.pump(Duration(milliseconds: r.nextInt(40)));
        r.nextInt(6) == 0 ? await g.cancel() : await g.up();
      }
      await t.pump(Duration(milliseconds: r.nextInt(120)));
      expect(app.page.x.isFinite, isTrue);
    }
    await run(t, 2);
    expect(t.takeException(), isNull);
    expect(app.page.x, closeTo(app.current.toDouble(), .01));
    expect(app.sheet.x, closeTo(app.sheet.target, .01));
    await close(t);
  });

  testWidgets('VoiceOver can read and use every control', (t) async {
    final h = t.ensureSemantics();
    final s = await open(t), app = s.scene as App;
    await run(t, 1);
    for (final l in ['Sprout', 'About Sprout', 'Give a berry']) {
      expect(find.bySemanticsLabel(l), findsOneWidget, reason: l);
    }
    t.semantics.tap(find.semantics.byLabel('Give a berry'));
    await run(t, 1);
    expect(app.fed[0], 1);
    await close(t);
    h.dispose();
  });

  test('the spring lands the same whatever the step', () {
    double after(int steps) {
      final c = Clock(), s = Spring(c, 0, response: .4, damping: .6)..to(1);
      for (var i = 0; i < steps; i++) {
        c.step(.2 / steps);
      }
      return s.x;
    }

    expect(after(6), closeTo(after(48), 1e-6));
  });

  test('the demo script reaches what it aims at', () {
    final p = Player(App(Clock()), script), app = p.scene as App;
    for (var f = 0; f <= length + 60; f++) {
      p.frame(f, Canvas(ui.PictureRecorder()));
    }
    expect(app.current, 2);
    expect(app.fed[2], 2);
    expect(app.sheet.target, 0, reason: 'the sheet was opened and dragged away');
  });

  testWidgets('the demo plays on screen', (t) async {
    await t.pumpWidget(const Demo(create: App.new, strokes: script, length: length));
    await run(t, 1);
    expect(t.state<DemoPlaybackState>(find.byType(DemoPlayback)).frame, inInclusiveRange(55, 62));
    expect(find.byType(Text), findsNothing);
    await close(t);
  });
}
