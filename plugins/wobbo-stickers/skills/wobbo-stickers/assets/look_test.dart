// Draws the stickers in a file, to look at:
// STICKER=assets/pip.sticker OUT=/tmp/pip.png flutter test tool/look_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wobbo/wobbo.dart';

void main() {
  testWidgets('look', (t) async {
    final file = Platform.environment['STICKER'], out = Platform.environment['OUT'];
    if (file == null || out == null) fail('Set STICKER to a .sticker file and OUT to a .png.');
    final all = Drawing.parse(File(file).readAsStringSync());

    Widget one(Drawing d, double size, {String? mood, Map<String, num> inputs = const {}}) => Padding(
      padding: const EdgeInsets.all(12),
      child: Sticker.drawing(d, size: size, mood: mood, inputs: inputs, blinks: false),
    );
    Widget row(List<Widget> children, [Color? color]) => ColoredBox(
      color: color ?? Colors.white,
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );

    t.view
      ..physicalSize = Size(1240, all.length * 1500)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: const ValueKey('sheet'),
            child: ColoredBox(
              color: Colors.white,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final d in all) ...[
                    row([
                      one(d, 320),
                      ColoredBox(
                        color: const Color(0xFF1B1B20),
                        child: Row(children: [one(d, 200), one(d, 96), one(d, 48), one(d, 28)]),
                      ),
                    ]),
                    row([for (final m in const ['calm', 'happy', 'sad', 'angry', 'surprised', 'sleepy', 'asleep', 'wink', 'laugh']) one(d, 110, mood: m)]),
                    for (final i in d.script.inputs)
                      row([for (final at in const [0, .25, .5, .75, 1]) one(d, 170, inputs: {i.name: i.from + (i.to - i.from) * at})]),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // Part of the way through a wave, so that joints show.
    await t.pump(const Duration(milliseconds: 450));
    final sheet = t.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('sheet')));
    await t.runAsync(() async {
      final png = await (await sheet.toImage()).toByteData(format: ui.ImageByteFormat.png);
      File(out).writeAsBytesSync(png!.buffer.asUint8List());
    });
    await t.pumpWidget(const SizedBox());
  });
}
