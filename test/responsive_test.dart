import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamechidan/features/encyclopedia/encyclopedia.dart';
import 'package:hamechidan/features/game/game_models.dart';
import 'package:hamechidan/features/game/home_screen.dart';
import 'package:hamechidan/features/game/quiz_screen.dart';
import 'package:hamechidan/features/game/result_screen.dart';
import 'package:hamechidan/features/game/scoring.dart';
import 'package:hamechidan/features/game/splash_screen.dart';
import 'package:hamechidan/features/game/world_map_screen.dart';

import 'support/harness.dart';

/// Pumps every main screen at phone, tablet and emulator sizes, portrait and
/// landscape, and fails on any layout overflow or exception (no goldens).
void main() {
  late GameContent content;
  setUpAll(() async => content = await setUpHarness());

  for (final device in testDevices.entries) {
    group(device.key, () {
      testWidgets('splash', (tester) async {
        useDevice(tester, device.value);
        await pumpApp(tester, await newProgress(content), const SplashScreen());
        expect(tester.takeException(), isNull);
        await tearDownApp(tester);
      });

      testWidgets('home and settings sheet', (tester) async {
        useDevice(tester, device.value);
        await pumpApp(tester, await newProgress(content), const HomeScreen());
        expect(tester.takeException(), isNull);
        await tester.tap(find.byTooltip('تنظیمات'));
        await settle(tester);
        expect(find.text('تنظیمات بازی'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(4, 4));
        await settle(tester);
        await tester.scrollUntilVisible(find.text('کتابخانهٔ دانش'), 200, scrollable: find.byType(Scrollable).first);
        await tester.pump();
        expect(tester.takeException(), isNull);
        await tearDownApp(tester);
      });

      testWidgets('world map and level sheet', (tester) async {
        useDevice(tester, device.value);
        final world = content.worlds.first;
        await pumpApp(
            tester, await newProgress(content), WorldMapScreen(worldId: world.id, openLevelId: world.levels.first.id));
        await precacheImages(tester);
        await settle(tester);
        expect(find.text('بزن بریم!'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tearDownApp(tester);
      });

      testWidgets('quiz question and feedback', (tester) async {
        useDevice(tester, device.value);
        final level = content.worlds.first.levels.first;
        await pumpApp(tester, await newProgress(content), QuizScreen(levelId: level.id));
        expect(tester.takeException(), isNull);
        // Answer wrong so the longest feedback (with the correct answer) shows.
        final wrong = find.text(level.questions.first.wrong.first);
        await tester.ensureVisible(wrong);
        await tester.pump();
        await tester.tap(wrong);
        await settle(tester);
        expect(find.textContaining('می‌دانستی؟', findRichText: true), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tearDownApp(tester);
      });

      testWidgets('results', (tester) async {
        useDevice(tester, device.value);
        final progress = await newProgress(content);
        final level = content.worlds.first.levels.first;
        final run = RunState(total: level.questions.length, hearts: GameRules.hearts);
        for (var i = 0; i < level.questions.length; i++) {
          run.answer(isCorrect: i != 2, secondsLeft: 12, secondsTaken: 8);
          run.next();
        }
        final outcome = await progress.recordRun(level, run);
        await pumpApp(tester, progress, ResultScreen(levelId: level.id, run: run, outcome: outcome));
        await settle(tester, total: const Duration(seconds: 3));
        expect(tester.takeException(), isNull);
        await tearDownApp(tester);
      });

      testWidgets('library tabs and answer', (tester) async {
        useDevice(tester, device.value);
        await pumpApp(tester, await newProgress(content), const LibraryScreen());
        expect(find.text('کتابخانهٔ دانش 📚'), findsOneWidget);
        expect(tester.takeException(), isNull);
        for (final tab in ['دسته‌ها', 'جست‌وجو', 'ذخیره‌ها', 'خانه']) {
          await tester.tap(find.text(tab).last);
          await settle(tester, total: const Duration(milliseconds: 500));
          expect(tester.takeException(), isNull, reason: 'tab $tab');
        }
        await tester.tap(find.text('برای خواندن پاسخ بزن'));
        await settle(tester);
        expect(tester.takeException(), isNull);
        await tearDownApp(tester);
      });

      testWidgets('library settings', (tester) async {
        useDevice(tester, device.value);
        await pumpApp(tester, await newProgress(content), const LibraryScreen());
        await tester.tap(find.byTooltip('تنظیمات'));
        await settle(tester);
        expect(find.text('ظاهر کتابخانه'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tearDownApp(tester);
      });
    });
  }
}
