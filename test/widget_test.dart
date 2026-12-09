import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Flutter test harness renders a basic widget', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Text('Hamechidan test'),
      ),
    );
    expect(find.text('Hamechidan test'), findsOneWidget);
  });
}
