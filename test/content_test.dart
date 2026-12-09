import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamechidan/features/encyclopedia/encyclopedia.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Persian search normalization handles Arabic letters and digits', () {
    expect(normalizePersian('كِتاب ١٢'), 'کتاب ۱۲');
    expect(normalizePersian('می‌روم'), 'می روم');
  });

  test('offline content contains eight categories and forty unique questions', () async {
    final raw = await rootBundle.loadString('assets/content/encyclopedia_fa.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final categories = json['categories'] as List;
    expect(categories.length, 8);
    final ids = <String>{};
    var count = 0;
    for (final category in categories) {
      final questions = (category as Map<String, dynamic>)['questions'] as List;
      expect(questions.length, 5);
      for (final question in questions) {
        final item = question as Map<String, dynamic>;
        expect(ids.add(item['id'] as String), isTrue);
        expect((item['question'] as String).trim(), isNotEmpty);
        expect((item['answer'] as String).trim(), isNotEmpty);
        count++;
      }
    }
    expect(count, 40);
  });
}
