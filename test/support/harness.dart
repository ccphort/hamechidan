import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamechidan/app/app.dart';
import 'package:hamechidan/features/encyclopedia/encyclopedia.dart';
import 'package:hamechidan/features/game/game_models.dart';
import 'package:hamechidan/features/game/progress.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Device sizes the layout must handle: (physical size, device pixel ratio).
/// Includes small and tall phones, LDPlayer's 900x1600 portrait and
/// 1600x900 landscape windows, and a 1280x800 tablet in landscape.
const testDevices = <String, (Size, double)>{
  'small 320x568': (Size(320, 568), 1),
  'phone 360x640': (Size(360, 640), 1),
  'tall 411x891': (Size(411, 891), 1),
  'ldplayer 900x1600 @1.5': (Size(900, 1600), 1.5),
  'ldplayer 900x1600 @2': (Size(900, 1600), 2),
  'ldplayer 900x1600 @1': (Size(900, 1600), 1),
  'tablet 1280x800': (Size(1280, 800), 1),
  'ldplayer 1600x900 @1': (Size(1600, 900), 1),
  'ldplayer 1600x900 @1.5': (Size(1600, 900), 1.5),
  'ldplayer 1600x900 @2': (Size(1600, 900), 2),
  'phone landscape 640x360': (Size(640, 360), 1),
};

Future<void> _loadFont(String family, List<String> assets) async {
  final loader = FontLoader(family);
  for (final a in assets) {
    loader.addFont(rootBundle.load(a));
  }
  await loader.load();
}

/// Loads the real app font (so text metrics match the device), the game
/// content and in-memory Hive boxes used by the library.
Future<GameContent> setUpHarness() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _loadFont('Vazirmatn', ['assets/fonts/Vazirmatn-Regular.ttf', 'assets/fonts/Vazirmatn-Bold.ttf']);
  final raw = await rootBundle.loadString('assets/content/encyclopedia_fa.json');
  EncyclopediaRepository.cache = EncyclopediaRepository.parse(raw);
  Hive.init(Directory.systemTemp.createTempSync('hamechidan_test').path);
  await Hive.openBox<String>('favorites');
  await Hive.openBox<String>('recent');
  return GameContent.parse(raw);
}

Future<ProgressController> newProgress(GameContent content) async {
  final progress = ProgressController(MemoryStore(), content);
  await progress.setSound(false);
  await progress.setHaptics(false);
  return progress;
}

void useDevice(WidgetTester tester, (Size, double) device) {
  tester.view.physicalSize = device.$1;
  tester.view.devicePixelRatio = device.$2;
  addTearDown(tester.view.reset);
}

/// Decodes every image on screen so mascots and logos get their real size.
Future<void> precacheImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate().toList()) {
      if (!e.mounted) continue;
      await precacheImage((e.widget as Image).image, e);
    }
  });
}

/// Pumps the app with [home] as its first screen.
Future<void> pumpApp(WidgetTester tester, ProgressController progress, Widget home) async {
  await tester.pumpWidget(HamechidanApp(progress: progress, home: home));
  await precacheImages(tester);
  await settle(tester);
}

/// Advances time in small steps (the game has endless idle animations, so
/// pumpAndSettle would never return).
Future<void> settle(WidgetTester tester, {Duration total = const Duration(milliseconds: 1200)}) async {
  const step = Duration(milliseconds: 100);
  for (var t = Duration.zero; t < total; t += step) {
    await tester.pump(step);
  }
}

/// Disposes the tree so timers and animations stop before the test ends.
Future<void> tearDownApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 3));
}
