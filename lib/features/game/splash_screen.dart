import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/app_config.dart';
import '../../app/theme/app_theme.dart';
import 'game_widgets.dart';
import 'home_screen.dart';

/// Animated brand splash: the emblem pops in, the title rises, then the hub
/// opens. Tapping skips ahead.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1700))..forward();
  Timer? _timer;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2500), _go);
  }

  void _go() {
    if (_left || !mounted) return;
    _left = true;
    Navigator.of(context).pushReplacement(GameRoute<void>(const HomeScreen()));
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logo = CurvedAnimation(parent: _c, curve: const Interval(0, .6, curve: Curves.elasticOut));
    final title = CurvedAnimation(parent: _c, curve: const Interval(.35, .8, curve: Curves.easeOutCubic));
    final tag = CurvedAnimation(parent: _c, curve: const Interval(.55, 1, curve: Curves.easeOut));
    return Scaffold(
      backgroundColor: GamePalette.nightBottom,
      body: GestureDetector(
        onTap: _go,
        child: GameBackground(
          child: SafeArea(
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ScaleTransition(
                  scale: logo,
                  child: Image.asset('assets/images/logo.png', width: 260, semanticLabel: 'نشان همه‌چی‌دان'),
                ),
                const SizedBox(height: AppSpacing.x4),
                FadeTransition(
                  opacity: title,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, .4), end: Offset.zero).animate(title),
                    child: ShaderMask(
                      shaderCallback: (r) => GamePalette.goldGradient.createShader(r),
                      child: const Text(
                        AppConfig.appNameFa,
                        style: TextStyle(fontSize: 44, fontWeight: FontWeight.w700, color: Colors.white, height: 1.4),
                      ),
                    ),
                  ),
                ),
                FadeTransition(
                  opacity: tag,
                  child: Text(
                    '${AppConfig.tagline} · بازی دانستنی‌ها',
                    style: TextStyle(color: Colors.white.withValues(alpha: .85), fontSize: 16),
                  ),
                ),
                const SizedBox(height: AppSpacing.x8),
                FadeTransition(
                  opacity: tag,
                  child: const SizedBox(
                    width: 120,
                    child: LinearProgressIndicator(
                      minHeight: 6,
                      borderRadius: BorderRadius.all(Radius.circular(AppRadii.pill)),
                      color: GamePalette.gold,
                      backgroundColor: Color(0x33FFFFFF),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
