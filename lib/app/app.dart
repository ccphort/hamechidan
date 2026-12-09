import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'app_config.dart';
import 'theme/app_theme.dart';

class HamechidanApp extends StatelessWidget {
  const HamechidanApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: AppConfig.appNameFa,
    debugShowCheckedModeBanner: false,
    locale: const Locale('fa'),
    supportedLocales: const [Locale('fa')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: ThemeMode.system,
    home: const _FoundationHomePage(),
  );
}

class _FoundationHomePage extends StatelessWidget {
  const _FoundationHomePage();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome_rounded, size: 52, color: colors.primary),
                  const SizedBox(height: 20),
                  Text(AppConfig.appNameFa, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(AppConfig.tagline, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 20),
                  Text(
                    'زیرساخت برنامه آماده می‌شود؛ به‌زودی کلی سؤال جذاب اینجا خواهی دید.',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
