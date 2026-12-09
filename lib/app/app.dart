import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app_config.dart';
import 'theme/app_theme.dart';
import '../features/encyclopedia/encyclopedia.dart';

class HamechidanApp extends StatefulWidget {
  const HamechidanApp({super.key});
  @override State<HamechidanApp> createState() => _HamechidanAppState();
}
class _HamechidanAppState extends State<HamechidanApp> {
  late ThemeMode mode;
  @override void initState() {
    super.initState();
    final saved = Hive.box('settings').get('themeMode', defaultValue: 'system') as String;
    mode = switch (saved) { 'light' => ThemeMode.light, 'dark' => ThemeMode.dark, _ => ThemeMode.system };
  }
  void setMode(ThemeMode value) {
    setState(() => mode = value);
    Hive.box('settings').put('themeMode', switch (value) { ThemeMode.light => 'light', ThemeMode.dark => 'dark', _ => 'system' });
  }
  @override Widget build(BuildContext context) => MaterialApp(
    title: AppConfig.appNameFa, debugShowCheckedModeBanner: false,
    locale: const Locale('fa'), supportedLocales: const [Locale('fa')],
    theme: AppTheme.light(), darkTheme: AppTheme.dark(), themeMode: mode,
    home: EncyclopediaShell(themeMode: mode, onThemeChanged: setMode),
  );
}
