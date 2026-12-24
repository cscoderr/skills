import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'script.dart';
import 'stage/art.dart';
import 'stage/demo.dart';
import 'stage/stage.dart';

const artFiles = ['assets/art/critters.txt'];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
  await Art.load(artFiles);
  runApp(const bool.fromEnvironment('DEMO') ? const Demo(create: App.new, strokes: script, length: length) : const Stage(App.new));
}
