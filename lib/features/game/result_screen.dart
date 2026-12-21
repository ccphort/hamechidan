import 'package:flutter/material.dart';

import '../../app/responsive.dart';
import '../../app/theme/app_theme.dart';
import 'game_scope.dart';
import 'game_widgets.dart';
import 'progress.dart';
import 'quiz_screen.dart';
import 'scoring.dart' show RunState;
import 'world_map_screen.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.levelId, required this.run, required this.outcome});
  final String levelId;
  final RunState run;
  final LevelOutcome outcome;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _stars =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _stars.forward();
      if (widget.outcome.passed) GameScope.feedbackOf(context).celebrate();
    });
  }

  @override
  void dispose() {
    _stars.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = GameScope.of(context);
    final content = progress.content;
    final level = content.level(widget.levelId)!;
    final world = content.world(level.worldId);
    final outcome = widget.outcome;
    final run = widget.run;
    final next = progress.levelAfter(level);
    final canGoNext = outcome.passed && next != null && progress.isLevelUnlocked(next);
    final short = Responsive.isShort(context);
    final mascotSize = Responsive.scaled(context, max: 170, min: 90, factor: .3);

    final title = switch (outcome.stars) {
      3 => 'فوق‌العاده! همه‌چی‌دانی! 🏆',
      2 => 'خیلی خوب بود! 🌟',
      1 => 'مرحله را بردی! 👏',
      _ => run.outOfHearts ? 'جان‌ها تمام شد!' : 'نزدیک بود!',
    };
    final subtitle = outcome.passed
        ? (outcome.stars < 3 ? 'برای ۳ ستاره، همه را درست و سریع جواب بده.' : 'تو یک قهرمان دانستنی‌ها هستی!')
        : 'برای بردن دست‌کم ۶۰٪ پاسخ‌ها باید درست باشد. توضیح‌ها را مرور کن و دوباره تلاش کن!';

    return Scaffold(
      backgroundColor: GamePalette.nightBottom,
      body: GameBackground(
        tint: world.color,
        child: Stack(children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.x4),
              child: MaxWidth(
                child: Column(children: [
                  const SizedBox(height: AppSpacing.x2),
                  Text(level.isBoss ? 'چالش استاد · ${world.title}' : '${world.title} · مرحلهٔ ${faNum(level.number)}',
                      style: TextStyle(color: Colors.white.withValues(alpha: .8), fontWeight: FontWeight.w700)),
                  const SizedBox(height: AppSpacing.x2),
                  _AnimatedStars(controller: _stars, stars: outcome.stars, scale: short ? .7 : 1),
                  Mascot(mood: outcome.passed ? OwlMood.celebrate : OwlMood.encourage, size: mascotSize),
                  Text(title,
                      textAlign: TextAlign.center,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700, height: 1.6)),
                  Text(subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white.withValues(alpha: .8), height: 1.8)),
                  const SizedBox(height: AppSpacing.x4),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.x4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .08),
                      borderRadius: BorderRadius.circular(AppRadii.large),
                      border: Border.all(color: Colors.white.withValues(alpha: .12)),
                    ),
                    child: Column(children: [
                      TweenAnimationBuilder<int>(
                        tween: IntTween(begin: 0, end: outcome.score),
                        duration: const Duration(milliseconds: 1400),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) => ShaderMask(
                          shaderCallback: (r) => GamePalette.goldGradient.createShader(r),
                          child: Text(faNum(v),
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 44, fontWeight: FontWeight.w700, height: 1.3)),
                        ),
                      ),
                      Text('امتیاز', style: TextStyle(color: Colors.white.withValues(alpha: .7))),
                      if (outcome.newRecord && outcome.previousBest > 0)
                        Container(
                          margin: const EdgeInsets.only(top: AppSpacing.x2),
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x3, vertical: 2),
                          decoration: BoxDecoration(
                              gradient: GamePalette.brandGradient, borderRadius: BorderRadius.circular(AppRadii.pill)),
                          child: const Text('رکورد تازه! 🎯',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                      const SizedBox(height: AppSpacing.x3),
                      Row(children: [
                        _Stat(
                            icon: Icons.check_circle_rounded,
                            color: GamePalette.correct,
                            value: '${faNum(run.correct)}/${faNum(level.questions.length)}',
                            label: 'درست'),
                        _Stat(
                            icon: Icons.local_fire_department_rounded,
                            color: GamePalette.wrong,
                            value: faNum(run.bestStreak),
                            label: 'بهترین زنجیره'),
                        _Stat(
                            icon: Icons.timer_rounded,
                            color: GamePalette.teal,
                            value: faNum(run.averageSeconds.toStringAsFixed(1).replaceAll('.', '٫')),
                            label: 'میانگین ثانیه'),
                      ]),
                    ]),
                  ),
                  if (outcome.unlockedWorld != null) ...[
                    const SizedBox(height: AppSpacing.x3),
                    _Banner(icon: Icons.lock_open_rounded, text: 'دنیای تازه باز شد: ${outcome.unlockedWorld!.title}!'),
                  ] else if (outcome.unlockedNextLevel) ...[
                    const SizedBox(height: AppSpacing.x3),
                    _Banner(
                        icon: Icons.lock_open_rounded,
                        text: next!.isBoss ? 'چالش استاد باز شد!' : 'مرحلهٔ ${faNum(next.number)} باز شد!'),
                  ],
                  const SizedBox(height: AppSpacing.x6),
                  if (canGoNext)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.x3),
                      child: GameButton(
                        label: next.worldId == level.worldId ? 'مرحلهٔ بعد' : 'دنیای بعد',
                        icon: Icons.arrow_forward_rounded,
                        onTap: () {
                          GameScope.feedbackOf(context).tap();
                          if (next.worldId == level.worldId) {
                            Navigator.of(context).pushReplacement(GameRoute<void>(QuizScreen(levelId: next.id)));
                          } else {
                            Navigator.of(context)
                                .pushReplacement(GameRoute<void>(WorldMapScreen(worldId: next.worldId)));
                          }
                        },
                      ),
                    ),
                  Row(children: [
                    Expanded(
                      child: GameButton(
                        label: 'دوباره',
                        icon: Icons.replay_rounded,
                        color: canGoNext ? GamePalette.teal : GamePalette.gold,
                        textColor: canGoNext ? Colors.white : GamePalette.cardInk,
                        onTap: () {
                          GameScope.feedbackOf(context).tap();
                          Navigator.of(context).pushReplacement(GameRoute<void>(QuizScreen(levelId: level.id)));
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.x3),
                    Expanded(
                      child: GameButton(
                        label: 'نقشه',
                        icon: Icons.map_rounded,
                        color: GamePalette.violet,
                        textColor: Colors.white,
                        onTap: () {
                          GameScope.feedbackOf(context).tap();
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ]),
                ]),
              ),
            ),
          ),
          if (outcome.passed) const Positioned.fill(child: ConfettiBurst()),
        ]),
      ),
    );
  }
}

class _AnimatedStars extends StatelessWidget {
  const _AnimatedStars({required this.controller, required this.stars, this.scale = 1});
  final AnimationController controller;
  final int stars;
  final double scale;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '${faNum(stars)} ستاره',
        child: SizedBox(
          height: 110 * scale,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(3, (i) {
              final earned = i < stars;
              final start = i * .25;
              final anim = CurvedAnimation(
                  parent: controller, curve: Interval(start, (start + .45).clamp(0, 1), curve: Curves.elasticOut));
              final big = i == 1;
              return Padding(
                padding: EdgeInsets.only(bottom: big ? 24 * scale : 0, left: 4, right: 4),
                child: Stack(alignment: Alignment.center, children: [
                  Icon(Icons.star_rounded, size: (big ? 92 : 72) * scale, color: Colors.white.withValues(alpha: .15)),
                  if (earned)
                    AnimatedBuilder(
                      animation: anim,
                      builder: (_, child) => Transform.rotate(
                        angle: (1 - anim.value) * -1.2,
                        child: Transform.scale(scale: anim.value, child: child),
                      ),
                      child: Icon(
                        Icons.star_rounded,
                        size: (big ? 92 : 72) * scale,
                        color: GamePalette.gold,
                        shadows: const [Shadow(color: Color(0xAAF59E0B), blurRadius: 18)],
                      ),
                    ),
                ]),
              );
            }),
          ),
        ),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.color, required this.value, required this.label});
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          Icon(icon, color: color),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
          ),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: .7), fontSize: 12)),
        ]),
      );
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: .6, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.elasticOut,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4, vertical: AppSpacing.x3),
          decoration:
              BoxDecoration(gradient: GamePalette.goldGradient, borderRadius: BorderRadius.circular(AppRadii.large)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: GamePalette.cardInk),
            const SizedBox(width: AppSpacing.x2),
            Flexible(
                child: Text(text, style: const TextStyle(color: GamePalette.cardInk, fontWeight: FontWeight.w700))),
          ]),
        ),
      );
}
