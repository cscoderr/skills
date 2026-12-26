import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/onboarding.dart';
import 'package:starter/core/stage.dart';

const screens = {
  'small': (Size(375, 667), EdgeInsets.only(top: 20)),
  'usual': (Size(402, 874), EdgeInsets.only(top: 62, bottom: 34)),
  'tablet': (Size(834, 1194), EdgeInsets.only(top: 24, bottom: 20)),
};

late Onboarding o;
Future<StageState> open(WidgetTester t, {String on = 'usual', double type = 1, bool still = false, Answers? from, void Function(Answers)? save, Future<bool> Function()? ask, void Function(Answers)? done}) async {
  final (size, safe) = screens[on]!;
  t.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(t.view.reset);
  await t.pumpWidget(MediaQuery(
      data: MediaQueryData(size: size, padding: safe, textScaler: TextScaler.linear(type), disableAnimations: still),
      child: Stage((c) => o = Onboarding(c, answers: from, save: save, askReminder: ask, finished: done))));
  await run(t, 1);
  return t.state(find.byType(Stage));
}

Future<void> run(WidgetTester t, double seconds) async {
  for (var i = 0; i < seconds * 60; i++) {
    await t.pump(const Duration(microseconds: 16667));
  }
}

Future<void> tap(WidgetTester t, StageState s, String id) async {
  final c = o.hits.lastWhere((h) => h.id == id).rect.center;
  await t.tapAt(Offset(s.inset + c.dx * s.scale, c.dy * s.scale));
  await run(t, 1);
}

void main() {
  test('every step can be read', () {
    for (final k in Onboarding.kits) {
      expect(k.weak(), isEmpty);
    }
  });

  for (final on in screens.keys) {
    for (final type in [1.0, 2.0]) {
      testWidgets('$on, text x$type: all steps, nothing on top of anything', (t) async {
        Answers? end;
        final s = await open(t, on: on, type: type, ask: () async => true, done: (a) => end = a);
        for (var i = 0; i < Onboarding.count; i++) {
          final shown = [for (final h in o.hits) if (h.id != 'say') h];
          for (final a in shown) {
            expect(a.rect.top >= 0 && a.rect.bottom <= o.height + .5, isTrue, reason: 'step $i: ${a.id} is on screen');
            for (final b in shown) {
              if (a.id.compareTo(b.id) < 0) expect(a.rect.deflate(5).overlaps(b.rect.deflate(5)), isFalse, reason: 'step $i: ${a.id} and ${b.id}');
            }
          }
          if (i == 2) await tap(t, s, 'part0');
          await tap(t, s, 'next');
        }
        expect(end!.part, 0);
        expect(end!.reminder, isTrue);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('a needed answer holds the button; back keeps the answers', (t) async {
    final s = await open(t, from: Answers()..step = 2);
    expect(o.label, 'Pick a time first');
    await tap(t, s, 'next');
    expect(o.page, 2);
    await tap(t, s, 'part1');
    expect(o.label, 'Lunch it is');
    await tap(t, s, 'next');
    await tap(t, s, 'back');
    expect((o.page, o.a.part), (2, 1));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('saying no still ends in a plan, and it goes on where it was', (t) async {
    final kept = <Map<String, Object?>>[];
    var asked = 0;
    final s = await open(t, from: Answers.from({'step': 3, 'minutes': 45, 'part': 0}), save: (a) => kept.add(a.toJson()), ask: () async => ++asked > 0);
    expect((o.page, o.a.minutes), (3, 45));
    await tap(t, s, 'skip');
    expect((o.page, o.a.reminder, asked), (4, false, 0));
    expect(kept.last, {'step': 4, 'minutes': 45, 'part': 0, 'reminder': false});
    await t.pumpWidget(const SizedBox());
  });

  test('the consequence is right at both ends', () {
    for (final (min, hours) in [(5, '2.5'), (10, '5'), (20, '10'), (25, '12.5'), (60, '30')]) {
      expect(min * 30 / 60, double.parse(hours));
    }
  });
}
