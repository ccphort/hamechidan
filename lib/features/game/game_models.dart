import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

/// One multiple-choice question built from an encyclopedia entry.
class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.worldId,
    required this.prompt,
    required this.correct,
    required this.wrong,
    required this.title,
    required this.explanation,
  });

  final String id;
  final String worldId;
  final String prompt;
  final String correct;
  final List<String> wrong;

  /// The encyclopedia question title (used for "read more").
  final String title;

  /// Full encyclopedia answer, shown as "did you know?" after answering.
  final String explanation;

  /// First paragraph of the explanation, short enough for the feedback sheet.
  String get shortExplanation => explanation.split('\n\n').first;

  /// The four options in a shuffled order. The correct answer's index is
  /// returned by [ShuffledQuestion.correctIndex].
  ShuffledQuestion shuffled(Random random) {
    final options = [correct, ...wrong]..shuffle(random);
    return ShuffledQuestion(this, options, options.indexOf(correct));
  }

  factory QuizQuestion.fromJson(Map<String, dynamic> json, String worldId) {
    final quiz = json['quiz'] as Map<String, dynamic>;
    return QuizQuestion(
      id: json['id'] as String,
      worldId: worldId,
      prompt: quiz['prompt'] as String,
      correct: quiz['correct'] as String,
      wrong: List<String>.from(quiz['wrong'] as List),
      title: json['question'] as String,
      explanation: json['answer'] as String,
    );
  }
}

class ShuffledQuestion {
  const ShuffledQuestion(this.question, this.options, this.correctIndex);
  final QuizQuestion question;
  final List<String> options;
  final int correctIndex;
}

enum LevelKind { normal, boss }

/// A playable stage on a world map.
class GameLevel {
  const GameLevel({
    required this.id,
    required this.worldId,
    required this.index,
    required this.kind,
    required this.questions,
    required this.secondsPerQuestion,
  });

  final String id;
  final String worldId;

  /// Zero-based position inside its world.
  final int index;
  final LevelKind kind;
  final List<QuizQuestion> questions;
  final int secondsPerQuestion;

  bool get isBoss => kind == LevelKind.boss;
  int get number => index + 1;
}

/// A category of the encyclopedia presented as a game world.
class GameWorld {
  const GameWorld({
    required this.id,
    required this.index,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.levels,
    required this.questions,
  });

  final String id;
  final int index;
  final String title;
  final String description;
  final String icon;
  final Color color;
  final List<GameLevel> levels;
  final List<QuizQuestion> questions;

  int get maxStars => levels.length * 3;
}

/// Game balancing constants. Kept in one place so tests and UI agree.
abstract final class GameRules {
  static const questionsPerLevel = 5;
  static const bossQuestions = 8;
  static const normalSeconds = 20;
  static const bossSeconds = 15;
  static const hearts = 3;

  /// Stars needed in total to open world N (0-based): N * starsPerWorldGate.
  static const starsPerWorldGate = 4;
}

/// Builds worlds and levels from the bundled JSON content.
class GameContent {
  const GameContent(this.worlds);
  final List<GameWorld> worlds;

  int get questionCount => worlds.fold(0, (sum, w) => sum + w.questions.length);
  int get levelCount => worlds.fold(0, (sum, w) => sum + w.levels.length);

  GameWorld world(String id) => worlds.firstWhere((w) => w.id == id);

  GameLevel? level(String id) {
    for (final world in worlds) {
      for (final level in world.levels) {
        if (level.id == id) return level;
      }
    }
    return null;
  }

  static Future<GameContent> load() async {
    final raw = await rootBundle.loadString('assets/content/encyclopedia_fa.json');
    return parse(raw);
  }

  static GameContent parse(String raw) {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final categories = data['categories'] as List;
    final worlds = <GameWorld>[];
    for (var w = 0; w < categories.length; w++) {
      final json = categories[w] as Map<String, dynamic>;
      final id = json['id'] as String;
      final questions = (json['questions'] as List)
          .map((q) => q as Map<String, dynamic>)
          .where((q) => q['quiz'] != null)
          .map((q) => QuizQuestion.fromJson(q, id))
          .toList();
      final levels = <GameLevel>[];
      for (var i = 0; i + GameRules.questionsPerLevel <= questions.length; i += GameRules.questionsPerLevel) {
        final index = levels.length;
        levels.add(GameLevel(
          id: '$id-L${index + 1}',
          worldId: id,
          index: index,
          kind: LevelKind.normal,
          questions: questions.sublist(i, i + GameRules.questionsPerLevel),
          secondsPerQuestion: GameRules.normalSeconds,
        ));
      }
      if (questions.length >= GameRules.bossQuestions) {
        // The boss stage mixes questions from the whole world in a stable
        // pseudo-random order so it is a real final challenge.
        final mixed = [...questions]..shuffle(Random(id.codeUnits.fold<int>(7, (a, c) => (a * 31 + c) & 0x7fffffff)));
        levels.add(GameLevel(
          id: '$id-boss',
          worldId: id,
          index: levels.length,
          kind: LevelKind.boss,
          questions: mixed.take(GameRules.bossQuestions).toList(),
          secondsPerQuestion: GameRules.bossSeconds,
        ));
      }
      worlds.add(GameWorld(
        id: id,
        index: w,
        title: json['title'] as String,
        description: json['description'] as String,
        icon: json['icon'] as String,
        color: Color(int.parse((json['color'] as String).replaceFirst('#', '0xFF'))),
        levels: levels,
        questions: questions,
      ));
    }
    return GameContent(worlds);
  }
}
