import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamechidan/features/game/game_models.dart';
import 'package:hamechidan/features/game/game_scope.dart';
import 'package:hamechidan/features/game/game_widgets.dart';
import 'package:hamechidan/features/game/progress.dart';
import 'package:hamechidan/features/game/quiz_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late GameContent content;

  // Load outside the fake-async test zone: rootBundle decodes large assets in
  // a background isolate, which never completes inside testWidgets.
  setUpAll(() async {
    content = GameContent.parse(await rootBundle.loadString('assets/content/encyclopedia_fa.json'));
  });

  testWidgets('star row renders three stars', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Center(child: StarRow(stars: 2)))));
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));
  });

  testWidgets('answering a quiz question shows feedback and explanation', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final progress = ProgressController(MemoryStore(), content);
    await progress.setSound(false);
    await progress.setHaptics(false);
    final level = content.worlds.first.levels.first;

    await tester.pumpWidget(GameScope(
      progress: progress,
      child: MaterialApp(
        home: Directionality(textDirection: TextDirection.rtl, child: QuizScreen(levelId: level.id)),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text(level.questions.first.prompt), findsOneWidget);
    await tester.tap(find.text(level.questions.first.correct));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('می‌دانستی؟', findRichText: true), findsOneWidget);
    expect(find.text('پرسش بعدی'), findsOneWidget);

    // Dispose the screen so its animations stop before the test ends.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
