import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'app/theme_mode.dart';
import 'features/game/game_models.dart';
import 'features/game/game_scope.dart';
import 'features/game/progress.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Every screen adapts to portrait and landscape (tablets, emulator windows).
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  await Hive.initFlutter();
  await Hive.openBox<String>('favorites');
  await Hive.openBox<String>('recent');
  await Hive.openBox<dynamic>('settings');
  final progressBox = await Hive.openBox<dynamic>('progress');
  themeModeNotifier.value = loadThemeMode();
  final content = await GameContent.load();
  final progress = ProgressController(HiveStore(progressBox), content);
  runApp(ProviderScope(child: HamechidanApp(progress: progress)));
}
