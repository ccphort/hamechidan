import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hamechidan/app/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('loads the Persian categorized encyclopedia', (tester) async {
    final directory = await Directory.systemTemp.createTemp('hamechidan-test');
    Hive.init(directory.path);
    await Hive.openBox<String>('favorites');
    await Hive.openBox<String>('recent');
    await Hive.openBox('settings');
    await tester.pumpWidget(const HamechidanApp());
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('سلام، کنجکاو! 👋'), findsOneWidget);
    expect(find.text('دسته‌بندی‌ها'), findsOneWidget);
    expect(find.text('پرسش امروز'), findsOneWidget);
    await Hive.close();
    await directory.delete(recursive: true);
  });
}
