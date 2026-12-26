import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/shared/widgets/island.dart';
import 'package:starter/core/kit.dart';
import 'package:starter/core/motion.dart';
import 'package:starter/core/part.dart';
import 'package:starter/shared/widgets/controls.dart';
import 'package:starter/shared/widgets/peeper.dart';
import 'package:starter/core/pen.dart';
import 'package:starter/core/stage.dart';

/// Paints one part, and lets a test touch it like a finger would.
class Bench extends Scene {
  Bench(super.clock);
  late void Function(Pen) draw;
  int backs = 0;
  bool deep = false;
  @override
  void paint(Pen p) => draw(p);
  @override
  bool get canBack => deep;
  @override
  bool back() {
    backs++;
    deep = false;
    return true;
  }

  void look() => render(Canvas(ui.PictureRecorder()));
  void wait(double seconds) {
    for (var i = 0; i < seconds * 60; i++) {
      clock.step(1 / 60);
      look();
    }
  }

  void drag(Offset from, Offset by, {double seconds = .3}) {
    down(1, from, clock.now);
    for (var i = 1; i <= 10; i++) {
      clock.step(seconds / 10);
      move(1, from + by * (i / 10), clock.now);
      look();
    }
    up(1, from + by, clock.now);
  }

  Hit get(String id) => hits.lastWhere((h) => h.id == id);
}

/// Writes down when it was painted.
class Mark extends Part {
  const Mark(this.log, this.name);
  final List<String> log;
  final String name;
  @override
  void paint(Pen p) => log.add(name);
}

class Pair extends PartStack {
  const Pair(this.log);
  final List<String> log;
  @override
  List<Part> build() => [Mark(log, 'b'), Mark(log, 'c')];
}

class Page extends StandingPage {
  const Page(this.log);
  final List<String> log;
  @override
  List<Part> build() => [Mark(log, 'a'), Pair(log)];
  @override
  List<Part> buildFront() => [Mark(log, 'front')];
}

const bar = Rect.fromLTWH(20, 700, 362, 56);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the colours can be read', () => expect(const Kit().weak(), isEmpty));
  test('contrast is the WCAG ratio', () {
    expect(contrast(const Color(0xFFFFFFFF), const Color(0xFF000000)), closeTo(21, .01));
    expect(contrast(const Color(0xFF777777), const Color(0xFFFFFFFF)), closeTo(4.48, .01));
  });

  test('digits land on the number, whatever came between', () {
    final c = Clock(), d = Digits(c, 7);
    for (final v in [9, 10, 480, 1207, 98]) {
      d.to(v);
      c.step(.05);
    }
    final b = Bench(c)..draw = (p) => d.paint(p, 20, 200, 60);
    b.wait(3);
    expect(d.value, 98);
    d.to(1234567);
    b.wait(2);
    final p = Pen(Canvas(ui.PictureRecorder()));
    expect(d.paint(p, 0, 0, 60, comma: true) - d.paint(p, 0, 0, 60), closeTo(2 * 60 * .27, .01));
  });

  test('a disabled button says why and does nothing', () {
    var taps = 0;
    final b = Bench(Clock()), cta = Cta(b.clock, 'Go');
    b.draw = (p) => cta.paint(p, bar, 'go', label: 'Pick a day first', enabled: false, press: b.press('go'), tap: () => taps++);
    b.look();
    b
      ..down(1, bar.center, 0)
      ..up(1, bar.center, .1);
    expect(taps, 0);
    expect(b.get('go').label, 'Pick a day first');
    expect(b.get('go').enabled, isFalse);
  });

  test('the dial: drag, flick, past the end, and one step at a time', () {
    final heard = <int>[];
    final b = Bench(Clock()), d = Dial(b.clock, from: 0, to: 40, start: 20, changed: heard.add);
    b.draw = (p) => d.paint(p, bar, 'dial', label: 'Length', say: (v) => '$v minutes');
    b.look();
    b.drag(bar.center, const Offset(-70, 0), seconds: 3);
    b.wait(1);
    expect(d.value, inInclusiveRange(24, 26));
    b.drag(bar.center, const Offset(-170, 0), seconds: .1);
    b.wait(1.5);
    expect(d.value, 40);
    expect(d.at.x, closeTo(40, .01));
    b.get('dial').adjust!(-1);
    b.wait(1);
    expect(d.value, 39);
    expect(b.get('dial').value, '39 minutes');
    expect(heard.toSet().length, heard.length > 1 ? greaterThan(1) : 1);
  });

  test('hold: early release drains, a full hold finishes once', () {
    var done = 0;
    final b = Bench(Clock()), h = Hold(b.clock, seconds: 1, done: () => done++);
    b.draw = (p) => h.touch(p, bar, 'hold', label: 'Hold to sleep');
    b.look();
    b.down(1, bar.center, 0);
    b.wait(.5);
    expect(h.fill, closeTo(.5, .05));
    b.up(1, bar.center, .5);
    b.wait(.5);
    expect(h.fill, 0);
    b.down(1, bar.center, 1);
    b.wait(2);
    b.up(1, bar.center, 3);
    b.wait(.5);
    expect(done, 1);
    h.reset();
    b.get('hold').assist!();
    expect(done, 2, reason: 'without holding, for a screen reader');
  });

  test('slide: half way returns, all the way waits for an answer', () {
    var sent = 0;
    final b = Bench(Clock()), s = Slide(b.clock, slid: () => sent++);
    b.draw = (p) => s.paint(p, bar, 'pay', ready: 'Slide to pay', waiting: 'Asking', done: 'Paid');
    b.look();
    b.drag(const Offset(48, 728), const Offset(120, 0), seconds: 2);
    b.wait(1);
    expect((s.state, sent), (Slid.ready, 0));
    expect(s.at.x, closeTo(0, .01));
    b.drag(const Offset(48, 728), const Offset(310, 0));
    b.wait(1);
    expect((s.state, sent), (Slid.waiting, 1));
    s.state = Slid.done;
    b.wait(.5);
    expect(b.get('pay').label, 'Paid');
  });

  test('an open sheet hides what is beneath from touch and speech', () {
    final b = Bench(Clock()), s = Sheet(b.clock);
    b.draw = (p) {
      p.hit(bar, 'under', label: 'Under');
      s.paint(p, const Size(402, 874), 300, (r, open) => p.hit(Rect.fromLTWH(r.left + 20, r.top + 40, 200, 50), 'in', label: 'In'));
    };
    s.show();
    b.wait(1);
    expect([for (final h in b.hits) h.id], ['shade', 'sheet', 'in']);
    b.drag(const Offset(200, 700), const Offset(0, 200), seconds: .2);
    b.wait(1);
    expect(s.open, isFalse);
    expect([for (final h in b.hits) h.id], ['under']);
  });

  test('a bubble stays inside the screen at large text', () {
    final b = Bench(Clock())..type = 2;
    final s = Say(b.clock)..say('A rather long thing for somebody small to say');
    b.draw = (p) => s.paint(p, const Offset(370, 300));
    b.wait(1);
    final r = b.get('say').rect;
    expect(r.left, greaterThanOrEqualTo(19));
    expect(r.right, lessThanOrEqualTo(383));
  });

  testWidgets('a screen reader can turn the dial and finish a hold', (t) async {
    final h = t.ensureSemantics();
    var done = 0;
    late Dial d;
    await t.pumpWidget(MediaQuery(
        data: const MediaQueryData(size: Size(402, 874)),
        child: Stage((c) {
          d = Dial(c, from: 0, to: 9, start: 3, changed: (_) {});
          final hold = Hold(c, done: () => done++);
          return Bench(c)
            ..draw = (p) {
              d.paint(p, const Rect.fromLTWH(0, 300, 402, 72), 'dial', label: 'Length', say: (v) => '$v hours');
              hold.touch(p, const Rect.fromLTWH(20, 450, 362, 56), 'hold', label: 'Hold to sleep');
            };
        })));
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    final node = find.semantics.byLabel('Length');
    expect(node.evaluate().single.getSemanticsData().increasedValue, '4 hours');
    t.semantics.increase(node);
    t.semantics.tap(find.semantics.byLabel('Hold to sleep'));
    await t.pump(const Duration(milliseconds: 50));
    expect((d.value, done), (4, 1));
    await t.pumpWidget(const SizedBox());
    h.dispose();
  });

  testWidgets('what finishes loading after the screen has gone does no harm', (t) async {
    late Clock c;
    await t.pumpWidget(MediaQuery(data: const MediaQueryData(size: Size(402, 874)), child: Stage((k) => Bench(c = k)..draw = (_) {})));
    await t.pumpWidget(const SizedBox());
    c.wake();
    c.after(1, () {});
    Spring(c, 0).to(1);
    expect(c.awake, isFalse);
  });

  testWidgets('Back on Android closes what is open, then leaves', (t) async {
    late Bench b;
    final told = <Object?>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (c) async {
      if (c.method == 'SystemNavigator.setFrameworkHandlesBack') told.add(c.arguments);
      return null;
    });
    await t.pumpWidget(MediaQuery(
        data: const MediaQueryData(size: Size(402, 874), textScaler: TextScaler.linear(1.5)),
        child: Stage((c) => b = Bench(c)
          ..draw = (_) {}
          ..deep = true)));
    await t.pump(const Duration(milliseconds: 50));
    expect(b.type, 1.5);
    expect(told, [true]);
    expect(await t.binding.handlePopRoute(), isTrue);
    b.clock.wake();
    await t.pump(const Duration(milliseconds: 50));
    expect(b.backs, 1);
    expect(told, [true, false]);
    await t.pumpWidget(const SizedBox());
  });

  test('a page paints its parts from back to front, with room for the character', () {
    final log = <String>[], page = Page(log);
    Bench(Clock())
      ..draw = (p) {
        page.paint(p);
        log.add('character');
        page.front(p);
      }
      ..look();
    expect(log, ['a', 'b', 'c', 'character', 'front']);
  });

  test('time can be held for a hit, and goes on by itself', () {
    final clock = Clock(), x = Spring(clock, 0, response: .2, damping: 1)..to(1);
    clock.hold(.1);
    clock.step(.05);
    expect(x.x, 0);
    for (var i = 0; i < 60; i++) {
      clock.step(1 / 60);
    }
    expect(x.x, closeTo(1, .01));
  });

  test('digits with a decimal say and draw the point', () {
    final clock = Clock(), d = Digits(clock, 24, decimals: 1), whole = Digits(clock, 24);
    late double wide, plain;
    Bench(clock)
      ..draw = (p) {
        wide = d.paint(p, 0, 100, 40);
        plain = whole.paint(p, 0, 200, 40);
      }
      ..look();
    expect(wide, greaterThan(plain));
  });

  test('a message drops from the island, can be undone and is swallowed', () {
    final clock = Clock(), felt = <String>[], island = Island(clock, feel: felt.add);
    var undone = 0;
    final bench = Bench(clock)..draw = (p) => island.paint(p, Scene.width, 62);
    island.tell('Jollof', '390 kcal', act: 'Undo', then: () => undone++);
    bench.wait(1);
    expect(bench.get('note').label, 'Jollof. 390 kcal');
    bench.get('undo').tap!();
    bench.wait(1.5);
    expect((undone, island.out, felt.join(' ')), (1, false, 'drop gulp'));
    expect(bench.hits.where((h) => h.id == 'note'), isEmpty);

    island.tell('Again', '');
    bench.wait(7);
    expect(island.out, isFalse, reason: 'it leaves by itself');

    island.tell('Again', '');
    bench.wait(1);
    bench.drag(const Offset(200, 90), const Offset(0, -60));
    expect(island.out, isFalse, reason: 'a push upwards sends it back');
  });

  test('a peeper ducks when it is touched and comes back', () {
    final clock = Clock(), small = Peeper(clock, 1);
    final bench = Bench(clock)..draw = (p) => small.paint(p, const Offset(100, 300), const Color(0xFF5563F2));
    for (var i = 0; i < 400 && small.up.target < .5; i++) {
      bench.wait(1 / 60);
    }
    small.startle(const Offset(100, 290));
    expect(small.up.target, 0);
    var back = false;
    for (var i = 0; i < 300; i++) {
      bench.wait(1 / 60);
      back |= small.up.target > .5;
    }
    expect(back, isTrue);
  });
}
