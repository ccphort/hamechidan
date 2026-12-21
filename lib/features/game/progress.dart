import 'package:flutter/foundation.dart';

import 'game_models.dart';
import 'scoring.dart';

/// Minimal key-value storage so the progress logic works with Hive in the app
/// and with an in-memory map in tests.
abstract class KeyValueStore {
  Object? read(String key);
  Future<void> write(String key, Object value);
  Iterable<String> get keys;
}

class MemoryStore implements KeyValueStore {
  final Map<String, Object> _data = {};
  @override
  Object? read(String key) => _data[key];
  @override
  Future<void> write(String key, Object value) async => _data[key] = value;
  @override
  Iterable<String> get keys => _data.keys;
}

/// Result of saving a finished level.
class LevelOutcome {
  const LevelOutcome({
    required this.stars,
    required this.score,
    required this.previousStars,
    required this.previousBest,
    required this.unlockedNextLevel,
    required this.unlockedWorld,
  });

  final int stars;
  final int score;
  final int previousStars;
  final int previousBest;
  final bool unlockedNextLevel;
  final GameWorld? unlockedWorld;

  bool get passed => stars > 0;
  bool get newRecord => score > previousBest && passed;
}

/// Persistent player progress: best stars and scores per level, totals and
/// unlock rules.
class ProgressController extends ChangeNotifier {
  ProgressController(this.store, this.content);

  final KeyValueStore store;
  final GameContent content;

  static String _starsKey(String levelId) => 'stars:$levelId';
  static String _scoreKey(String levelId) => 'score:$levelId';

  int starsFor(String levelId) => (store.read(_starsKey(levelId)) as int?) ?? 0;
  int bestScoreFor(String levelId) => (store.read(_scoreKey(levelId)) as int?) ?? 0;

  int get totalStars {
    var sum = 0;
    for (final w in content.worlds) {
      for (final l in w.levels) {
        sum += starsFor(l.id);
      }
    }
    return sum;
  }

  int get maxStars => content.worlds.fold(0, (s, w) => s + w.maxStars);

  int get totalScore {
    var sum = 0;
    for (final w in content.worlds) {
      for (final l in w.levels) {
        sum += bestScoreFor(l.id);
      }
    }
    return sum;
  }

  int get correctAnswers => (store.read('stat:correct') as int?) ?? 0;
  int get gamesPlayed => (store.read('stat:games') as int?) ?? 0;
  int get bestStreak => (store.read('stat:bestStreak') as int?) ?? 0;

  int worldStars(GameWorld world) => world.levels.fold(0, (s, l) => s + starsFor(l.id));

  int starsNeededFor(GameWorld world) => world.index * GameRules.starsPerWorldGate;

  bool isWorldUnlocked(GameWorld world) => totalStars >= starsNeededFor(world);

  /// A level is open when its world is open and the previous level in the
  /// same world has at least one star.
  bool isLevelUnlocked(GameLevel level) {
    final world = content.world(level.worldId);
    if (!isWorldUnlocked(world)) return false;
    if (level.index == 0) return true;
    return starsFor(world.levels[level.index - 1].id) > 0;
  }

  bool isLevelCompleted(GameLevel level) => starsFor(level.id) > 0;

  /// The first unlocked level without three stars, preferring unplayed ones.
  GameLevel? get nextLevel {
    GameLevel? firstImprovable;
    for (final w in content.worlds) {
      for (final l in w.levels) {
        if (!isLevelUnlocked(l)) continue;
        if (!isLevelCompleted(l)) return l;
        if (firstImprovable == null && starsFor(l.id) < 3) firstImprovable = l;
      }
    }
    return firstImprovable ?? content.worlds.first.levels.first;
  }

  GameLevel? levelAfter(GameLevel level) {
    final world = content.world(level.worldId);
    if (level.index + 1 < world.levels.length) return world.levels[level.index + 1];
    if (world.index + 1 < content.worlds.length) return content.worlds[world.index + 1].levels.first;
    return null;
  }

  Future<LevelOutcome> recordRun(GameLevel level, RunState run) async {
    final world = content.world(level.worldId);
    final lockedWorlds = content.worlds.where((w) => !isWorldUnlocked(w)).toList();
    final next = level.index + 1 < world.levels.length ? world.levels[level.index + 1] : null;
    final nextWasLocked = next != null && !isLevelUnlocked(next);

    final stars = Scoring.stars(
      correct: run.correct,
      total: level.questions.length,
      averageSeconds: run.averageSeconds,
      secondsPerQuestion: level.secondsPerQuestion,
      outOfHearts: run.outOfHearts,
    );
    final previousStars = starsFor(level.id);
    final previousBest = bestScoreFor(level.id);
    if (stars > previousStars) await store.write(_starsKey(level.id), stars);
    if (stars > 0 && run.score > previousBest) await store.write(_scoreKey(level.id), run.score);
    await store.write('stat:correct', correctAnswers + run.correct);
    await store.write('stat:games', gamesPlayed + 1);
    if (run.bestStreak > bestStreak) await store.write('stat:bestStreak', run.bestStreak);

    GameWorld? unlockedWorld;
    for (final w in lockedWorlds) {
      if (isWorldUnlocked(w)) {
        unlockedWorld = w;
        break;
      }
    }
    notifyListeners();
    return LevelOutcome(
      stars: stars,
      score: run.score,
      previousStars: previousStars,
      previousBest: previousBest,
      unlockedNextLevel: nextWasLocked && isLevelUnlocked(next),
      unlockedWorld: unlockedWorld,
    );
  }

  bool get soundOn => (store.read('setting:sound') as bool?) ?? true;
  bool get hapticsOn => (store.read('setting:haptics') as bool?) ?? true;
  bool get seenIntro => (store.read('setting:seenIntro') as bool?) ?? false;

  Future<void> setSound(bool value) async {
    await store.write('setting:sound', value);
    notifyListeners();
  }

  Future<void> setHaptics(bool value) async {
    await store.write('setting:haptics', value);
    notifyListeners();
  }

  Future<void> markIntroSeen() => store.write('setting:seenIntro', true);

  Future<void> resetAll() async {
    for (final key in store.keys.toList()) {
      if (key.startsWith('stars:') || key.startsWith('score:') || key.startsWith('stat:')) {
        await store.write(key, 0);
      }
    }
    notifyListeners();
  }
}
