import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamechidan/features/game/game_models.dart';
import 'package:hamechidan/features/game/home_screen.dart';
import 'package:hamechidan/features/game/quiz_screen.dart';
import 'package:hamechidan/features/game/world_map_screen.dart';

import 'support/harness.dart';

/// Regression test for "the start button of level 1 does nothing": the level
/// sheet was height-capped, its column overflowed on short screens and the
/// start button ended up outside the sheet's hit-test area.
void main() {
  late GameContent content;
  setUpAll(() async => content = await setUpHarness());

  Future<void> tapStartAndExpectQuiz(WidgetTester tester) async {
    final start = find.byKey(const ValueKey('level-start'));
    expect(start, findsOneWidget);
    expect(find.text('بزن بریم!'), findsOneWidget);
    // The button must be fully on screen and hit-testable.
    final rect = tester.getRect(start);
    final screen = Offset.zero & tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(screen.contains(rect.topLeft) && screen.contains(rect.bottomRight - const Offset(1, 1)), isTrue,
        reason: 'start button $rect is outside the screen $screen');
    await tester.tap(start);
    await settle(tester);
    expect(find.byType(QuizScreen), findsOneWidget);
    final level = content.worlds.first.levels.first;
    expect(find.text(level.questions.first.prompt), findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  for (final device in testDevices.entries) {
    testWidgets('home → "شروع ماجرا!" → "بزن بریم!" opens level 1 on ${device.key}', (tester) async {
      useDevice(tester, device.value);
      final progress = await newProgress(content);
      await pumpApp(tester, progress, const HomeScreen());
      final begin = find.text('شروع ماجرا!');
      await tester.ensureVisible(begin);
      await tester.pump();
      await tester.tap(begin);
      await settle(tester);
      await precacheImages(tester);
      await settle(tester, total: const Duration(milliseconds: 500));
      await tapStartAndExpectQuiz(tester);
      await tearDownApp(tester);
    });
  }

  testWidgets('tapping the level 1 node on the world map starts the level', (tester) async {
    useDevice(tester, testDevices['ldplayer 1600x900 @1.5']!);
    final progress = await newProgress(content);
    await pumpApp(tester, progress, WorldMapScreen(worldId: content.worlds.first.id));
    final node = find.text('۱').first;
    await tester.ensureVisible(node);
    await tester.pump();
    await tester.tap(node);
    await settle(tester);
    await tapStartAndExpectQuiz(tester);
    await tearDownApp(tester);
  });
}
