import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../features/game/game_scope.dart';
import '../features/game/progress.dart';
import '../features/game/splash_screen.dart';
import 'app_config.dart';
import 'theme/app_theme.dart';
import 'theme_mode.dart';

class HamechidanApp extends StatelessWidget {
  const HamechidanApp({super.key, required this.progress, this.home});
  final ProgressController progress;

  /// First screen; defaults to the animated splash. Tests pass another one.
  final Widget? home;

  @override
  Widget build(BuildContext context) => GameScope(
        progress: progress,
        child: ValueListenableBuilder<ThemeMode>(
          valueListenable: themeModeNotifier,
          builder: (context, mode, _) => MaterialApp(
            title: AppConfig.appNameFa,
            debugShowCheckedModeBanner: false,
            locale: const Locale('fa'),
            supportedLocales: const [Locale('fa')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: mode,
            home: home ?? const SplashScreen(),
          ),
        ),
      );
}
