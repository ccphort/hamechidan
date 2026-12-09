import 'package:flutter_test/flutter_test.dart';
import 'package:hamechidan/app/app.dart';

void main() {
  testWidgets('shows the initial Persian app identity', (tester) async {
    await tester.pumpWidget(const HamechidanApp());
    expect(find.text('همه‌چی‌دان'), findsOneWidget);
    expect(find.text('دایرةالمعارف نوجوان'), findsOneWidget);
  });
}
