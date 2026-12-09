import 'package:flutter/material.dart';
import 'app_config.dart';
import 'theme/app_theme.dart';
import '../features/encyclopedia/encyclopedia.dart';

class HamechidanApp extends StatelessWidget {
  const HamechidanApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: AppConfig.appNameFa,
    debugShowCheckedModeBanner: false,
    locale: const Locale('fa'),
    supportedLocales: const [Locale('fa')],
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: ThemeMode.system,
    home: const EncyclopediaShell(),
  );
}
