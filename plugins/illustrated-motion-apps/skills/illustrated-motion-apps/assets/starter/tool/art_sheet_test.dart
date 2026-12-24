// Renders every drawing and chosen demo frames to PNG, without a simulator:
//   OUT=/some/folder flutter test tool/art_sheet_test.dart
//   OUT=/some/folder FRAMES=0,30,60 flutter test tool/art_sheet_test.dart
import 'dart:io';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:starter/app.dart';
import 'package:starter/main.dart' show artFiles;
import 'package:starter/script.dart';
import 'package:starter/stage/art.dart';
import 'package:starter/stage/demo.dart';
import 'package:starter/stage/motion.dart';

const system = '/System/Library/Fonts/SFNS.ttf';

Future<void> save(String name, double w, double h, void Function(Canvas) draw) async {
  final r = PictureRecorder();
  draw(Canvas(r)..drawColor(const Color(0xFFFFFFFF), BlendMode.src));
  final img = await r.endRecording().toImage(w.toInt(), h.toInt());
  final b = await img.toByteData(format: ImageByteFormat.png);
  final f = File('${Platform.environment['OUT']}/$name.png')..createSync(recursive: true);
  f.writeAsBytesSync(b!.buffer.asUint8List());
}

void main() {
  testWidgets('sheets', (t) async {
    await t.runAsync(() async {
      for (final f in artFiles) {
        Art.parse(File(f).readAsStringSync());
      }
      // Tests draw text as boxes unless a real font is loaded.
      if (File(system).existsSync()) {
        final font = ByteData.sublistView(File(system).readAsBytesSync());
        for (final family in ['CupertinoSystemText', 'CupertinoSystemDisplay']) {
          await (FontLoader(family)..addFont(Future.value(font))).load();
        }
      }
      final all = Art.names.toList();
      // Rows: calm, happy, blinking and looking left; then small, to judge the shape.
      const cell = 300.0;
      await save('art', all.length * cell, cell * 3 + 90, (c) {
        for (var i = 0; i < all.length; i++) {
          void one(double x, double y, double s, {Set<String> tags = const {'calm'}, double reach = 0, double blink = 0}) {
            c.save();
            c.translate(x, y);
            c.scale(s);
            Art.of(all[i]).paint(c, tags: tags, gaze: 3.14, reach: reach, blink: blink, border: 9);
            c.restore();
          }

          one(i * cell + 10, 10, .7);
          one(i * cell + 10, cell + 10, .7, tags: {'happy'});
          one(i * cell + 10, cell * 2 + 10, .7, reach: 1, blink: .4);
          one(i * cell + 10, cell * 3 + 10, .16);
        }
      });
      final want = (Platform.environment['FRAMES'] ?? '').split(',').where((e) => e.isNotEmpty).map(int.parse).toList()..sort();
      if (want.isEmpty) return;
      final p = Player(App(Clock()), script);
      for (var f = 0; f <= want.last; f++) {
        if (!want.contains(f)) {
          p.frame(f, Canvas(PictureRecorder()));
        } else {
          await save('frames/${'$f'.padLeft(4, '0')}', 804, 1748, (c) {
            c.scale(2);
            p.frame(f, c);
            p.paintFinger(c, f);
          });
        }
      }
    });
  });
}
