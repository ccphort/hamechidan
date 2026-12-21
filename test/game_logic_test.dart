import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamechidan/features/game/game_models.dart';
import 'package:hamechidan/features/game/progress.dart';
import 'package:hamechidan/features/game/scoring.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Scoring', () {
    test('combo multiplier grows with the streak', () {
      expect(Scoring.comboMultiplier(1), 1.0);
      expect(Scoring.comboMultiplier(3), 1.5);
      expect(Scoring.comboMultiplier(5), 2.0);
    });

    test('points reward speed and combos', () {
      expect(Scoring.pointsFor(secondsLeft: 0, streak: 1), 100);
      expect(Scoring.pointsFor(secondsLeft: 10, streak: 1), 150);
      expect(Scoring.pointsFor(secondsLeft: 10, streak: 3), 225);
    });

    test('stars depend on accuracy and speed', () {
      int s(int c, double avg, {bool dead = false}) =>
          Scoring.stars(correct: c, total: 5, averageSeconds: avg, secondsPerQuestion: 20, outOfHearts: dead);
      expect(s(5, 6), 3);
      expect(s(5, 15), 2);
      expect(s(4, 5), 2);
      expect(s(3, 5), 1);
      expect(s(2, 5), 0);
      expect(s(3, 5, dead: true), 0);
    });

    test('run state tracks hearts, streaks and score', () {
      final run = RunState(total: 5, hearts: 3);
      run.answer(isCorrect: true, secondsLeft: 10, secondsTaken: 10);
      run.answer(isCorrect: false, secondsLeft: 0, secondsTaken: 20);
      expect(run.hearts, 2);
      expect(run.streak, 0);
      expect(run.bestStreak, 1);
      expect(run.score, 150);
      expect(run.averageSeconds, 15);
    });
  });

  group('Progress', () {
    late GameContent content;
    late ProgressController progress;

    setUp(() async {
      content = GameContent.parse(await rootBundle.loadString('assets/content/encyclopedia_fa.json'));
      progress = ProgressController(MemoryStore(), content);
    });

    test('first world and its first level start unlocked', () {
      final first = content.worlds.first;
      expect(progress.isWorldUnlocked(first), isTrue);
      expect(progress.isLevelUnlocked(first.levels[0]), isTrue);
      expect(progress.isLevelUnlocked(first.levels[1]), isFalse);
      expect(progress.isWorldUnlocked(content.worlds[1]), isFalse);
    });

    test('winning a level saves stars and unlocks the next one', () async {
      final level = content.worlds.first.levels.first;
      final run = RunState(total: 5, hearts: 3);
      for (var i = 0; i < 5; i++) {
        run.answer(isCorrect: true, secondsLeft: 15, secondsTaken: 5);
        run.next();
      }
      final outcome = await progress.recordRun(level, run);
      expect(outcome.stars, 3);
      expect(outcome.unlockedNextLevel, isTrue);
      expect(progress.starsFor(level.id), 3);
      expect(progress.totalStars, 3);
      expect(progress.isLevelUnlocked(content.worlds.first.levels[1]), isTrue);
    });

    test('a worse replay never lowers the saved stars', () async {
      final level = content.worlds.first.levels.first;
      final good = RunState(total: 5, hearts: 3);
      for (var i = 0; i < 4; i++) {
        good.answer(isCorrect: true, secondsLeft: 15, secondsTaken: 5);
      }
      await progress.recordRun(level, good);
      final bad = RunState(total: 5, hearts: 3)..answer(isCorrect: true, secondsLeft: 1, secondsTaken: 19);
      await progress.recordRun(level, bad);
      expect(progress.starsFor(level.id), 2);
    });

    test('options shuffle keeps the correct answer findable', () {
      final q = content.worlds.first.questions.first;
      final shuffled = q.shuffled(Random(3));
      expect(shuffled.options[shuffled.correctIndex], q.correct);
      expect(shuffled.options.toSet(), {q.correct, ...q.wrong});
    });
  });
}
