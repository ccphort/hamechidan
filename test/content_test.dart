import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamechidan/features/encyclopedia/encyclopedia.dart';
import 'package:hamechidan/features/game/game_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Persian search normalization handles Arabic letters and digits', () {
    expect(normalizePersian('كِتاب ١٢'), 'کتاب ۱۲');
    expect(normalizePersian('می‌روم'), 'می روم');
  });

  test('offline content has 8 categories with 15 unique questions each', () async {
    final raw = await rootBundle.loadString('assets/content/encyclopedia_fa.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final categories = json['categories'] as List;
    expect(categories.length, 8);
    final ids = <String>{};
    for (final category in categories) {
      final questions = (category as Map<String, dynamic>)['questions'] as List;
      expect(questions.length, 15);
      for (final question in questions) {
        final item = question as Map<String, dynamic>;
        expect(ids.add(item['id'] as String), isTrue);
        expect((item['question'] as String).trim(), isNotEmpty);
        expect((item['answer'] as String).trim(), isNotEmpty);
        final quiz = item['quiz'] as Map<String, dynamic>;
        final options = [quiz['correct'] as String, ...List<String>.from(quiz['wrong'] as List)];
        expect(options.length, 4, reason: item['id'] as String);
        expect(options.toSet().length, 4, reason: item['id'] as String);
      }
    }
    expect(ids.length, 120);
  });

  test('game content builds 4 levels per world (3 stages + boss)', () async {
    final content = GameContent.parse(await rootBundle.loadString('assets/content/encyclopedia_fa.json'));
    expect(content.worlds.length, 8);
    expect(content.questionCount, 120);
    expect(content.levelCount, 32);
    for (final world in content.worlds) {
      expect(world.levels.length, 4);
      expect(world.levels.last.isBoss, isTrue);
      expect(world.levels.last.questions.length, GameRules.bossQuestions);
      for (final level in world.levels.take(3)) {
        expect(level.questions.length, GameRules.questionsPerLevel);
      }
    }
  });
}
