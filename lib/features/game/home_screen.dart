import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/app_config.dart';
import '../../app/app_version.dart';
import '../../app/responsive.dart';
import '../../app/theme/app_theme.dart';
import '../encyclopedia/encyclopedia.dart';
import 'game_models.dart';
import 'game_scope.dart';
import 'game_widgets.dart';
import 'progress.dart';
import 'world_map_screen.dart';

const _greetings = [
  'سلام کنجکاو! آماده‌ای امروز چیزهای تازه کشف کنیم؟',
  'هر پاسخ درست، یک ستاره به آسمانت اضافه می‌کند!',
  'سریع‌تر جواب بدهی، امتیاز بیشتری می‌گیری. ⏱️',
  'سه جواب درست پشت سر هم = امتیاز ×۱٫۵! 🔥',
  'اشتباه کردی؟ عیبی ندارد؛ توضیح را بخوان و دوباره امتحان کن.',
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = GameScope.of(context);
    final content = progress.content;
    final next = progress.nextLevel;
    final nextWorld = next == null ? null : content.world(next.worldId);
    final greeting = _greetings[Random(DateTime.now().day).nextInt(_greetings.length)];

    return Scaffold(
      backgroundColor: GamePalette.nightBottom,
      body: GameBackground(
        child: SafeArea(
          child: LayoutBuilder(builder: (context, constraints) {
            // Content is a centered column of at most Responsive.maxContentWidth;
            // the mascot follows the available space.
            final side = Responsive.sidePadding(constraints.maxWidth);
            final mascotSize = min(constraints.maxWidth * .36, constraints.maxHeight * .26).clamp(80.0, 150.0);
            return CustomScrollView(slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, AppSpacing.x3, side, 0),
                sliver: SliverToBoxAdapter(
                  child: Row(children: [
                    Image.asset('assets/images/app_icon.png', width: 40, height: 40),
                    const SizedBox(width: AppSpacing.x2),
                    const Expanded(
                      child: Text(AppConfig.appNameFa,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                    ),
                    StatChip(
                        icon: Icons.star_rounded, value: '${faNum(progress.totalStars)}/${faNum(progress.maxStars)}'),
                    const SizedBox(width: AppSpacing.x2),
                    IconButton(
                      tooltip: 'تنظیمات',
                      onPressed: () => _openSettings(context),
                      icon: const Icon(Icons.settings_rounded, color: Colors.white),
                    ),
                  ]),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: side),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Mascot(mood: OwlMood.happy, size: mascotSize),
                    const SizedBox(width: AppSpacing.x2),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: mascotSize * .4),
                        child: SpeechBubble(text: greeting),
                      ),
                    ),
                  ]),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: side),
                sliver: SliverToBoxAdapter(
                  child: Column(children: [
                    _ProfileStrip(progress: progress),
                    const SizedBox(height: AppSpacing.x4),
                    if (next != null && nextWorld != null)
                      GameButton(
                        icon: Icons.play_arrow_rounded,
                        label: progress.gamesPlayed == 0
                            ? 'شروع ماجرا!'
                            : 'ادامه: ${nextWorld.title} · ${next.isBoss ? 'چالش استاد' : 'مرحلهٔ ${faNum(next.number)}'}',
                        onTap: () {
                          GameScope.feedbackOf(context).tap();
                          Navigator.of(context)
                              .push(GameRoute<void>(WorldMapScreen(worldId: nextWorld.id, openLevelId: next.id)));
                        },
                      ),
                    const SizedBox(height: AppSpacing.x6),
                    const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text('دنیاها',
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                  ]),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: side),
                sliver: SliverGrid(
                  // A fixed card height (instead of an aspect ratio) keeps the
                  // card content from overflowing on narrow or wide columns.
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: AppSpacing.x3,
                    crossAxisSpacing: AppSpacing.x3,
                    mainAxisExtent: 184,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _WorldCard(world: content.worlds[i], progress: progress, delay: i),
                    childCount: content.worlds.length,
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(side, AppSpacing.x4, side, AppSpacing.x4),
                sliver: SliverToBoxAdapter(
                  child: Column(children: [
                    const SizedBox(height: AppSpacing.x2),
                    GameButton(
                      icon: Icons.menu_book_rounded,
                      label: 'کتابخانهٔ دانش',
                      color: GamePalette.teal,
                      textColor: Colors.white,
                      onTap: () {
                        GameScope.feedbackOf(context).tap();
                        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LibraryScreen()));
                      },
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    Text(
                      textAlign: TextAlign.center,
                      '${faNum(content.questionCount)} پرسش · ${faNum(content.worlds.length)} دنیا · ${faNum(content.levelCount)} مرحله',
                      style: TextStyle(color: Colors.white.withValues(alpha: .7)),
                    ),
                    const SizedBox(height: AppSpacing.x4),
                  ]),
                ),
              ),
            ]);
          }),
        ),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: Responsive.maxContentWidth),
      showDragHandle: true,
      backgroundColor: const Color(0xFF241447),
      builder: (_) => const _SettingsSheet(),
    );
  }
}

class _ProfileStrip extends StatelessWidget {
  const _ProfileStrip({required this.progress});
  final ProgressController progress;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.x3, horizontal: AppSpacing.x2),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(AppRadii.large),
          border: Border.all(color: Colors.white.withValues(alpha: .1)),
        ),
        child: Row(children: [
          _stat(Icons.bolt_rounded, GamePalette.gold, faNum(progress.totalScore), 'امتیاز'),
          _stat(Icons.check_circle_rounded, GamePalette.correct, faNum(progress.correctAnswers), 'پاسخ درست'),
          _stat(Icons.local_fire_department_rounded, GamePalette.wrong, faNum(progress.bestStreak), 'بهترین زنجیره'),
        ]),
      );

  Widget _stat(IconData icon, Color color, String value, String label) => Expanded(
        child: Column(children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 4),
              Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
            ]),
          ),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: .7), fontSize: 12)),
        ]),
      );
}

class _WorldCard extends StatelessWidget {
  const _WorldCard({required this.world, required this.progress, required this.delay});
  final GameWorld world;
  final ProgressController progress;
  final int delay;

  @override
  Widget build(BuildContext context) {
    final unlocked = progress.isWorldUnlocked(world);
    final stars = progress.worldStars(world);
    final need = progress.starsNeededFor(world);
    final card = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.large),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: unlocked
              ? [Color.lerp(world.color, Colors.white, .15)!, Color.lerp(world.color, Colors.black, .35)!]
              : [GamePalette.locked, const Color(0xFF3A3350)],
        ),
        boxShadow: [
          BoxShadow(
              color: (unlocked ? world.color : Colors.black).withValues(alpha: .45),
              blurRadius: 14,
              offset: const Offset(0, 6)),
        ],
      ),
      padding: const EdgeInsets.all(AppSpacing.x3),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), shape: BoxShape.circle),
            child: Icon(unlocked ? worldIcon(world.icon) : Icons.lock_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: AppSpacing.x1),
          Expanded(
            child: Text('دنیای ${faNum(world.index + 1)}',
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white.withValues(alpha: .8), fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ]),
        const Spacer(),
        Text(world.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700, height: 1.5)),
        const SizedBox(height: AppSpacing.x1),
        if (unlocked) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: LinearProgressIndicator(
              value: stars / world.maxStars,
              minHeight: 8,
              color: GamePalette.gold,
              backgroundColor: Colors.black.withValues(alpha: .25),
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          Row(children: [
            const Icon(Icons.star_rounded, color: GamePalette.gold, size: 18),
            const SizedBox(width: 2),
            Text('${faNum(stars)}/${faNum(world.maxStars)}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ]),
        ] else
          Text('برای باز شدن: ${faNum(need)} ⭐',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white.withValues(alpha: .85), fontWeight: FontWeight.w700)),
      ]),
    );

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + delay * 70),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: child),
      ),
      child: Pressable(
        semanticLabel: world.title,
        onTap: () {
          final fb = GameScope.feedbackOf(context);
          if (!unlocked) {
            fb.wrong();
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text(
                    'برای باز کردن «${world.title}» به ${faNum(need)} ستاره نیاز داری. الان ${faNum(progress.totalStars)} ستاره داری.'),
              ));
            return;
          }
          fb.tap();
          Navigator.of(context).push(GameRoute<void>(WorldMapScreen(worldId: world.id)));
        },
        child: card,
      ),
    );
  }
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final progress = GameScope.of(context);
    const white = TextStyle(color: Colors.white, fontWeight: FontWeight.w700);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.x4, 0, AppSpacing.x4, AppSpacing.x4),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('تنظیمات بازی', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
          SwitchListTile(
            value: progress.soundOn,
            onChanged: progress.setSound,
            activeThumbColor: GamePalette.gold,
            title: const Text('صدای دکمه‌ها', style: white),
            secondary: const Icon(Icons.volume_up_rounded, color: Colors.white),
          ),
          SwitchListTile(
            value: progress.hapticsOn,
            onChanged: progress.setHaptics,
            activeThumbColor: GamePalette.gold,
            title: const Text('لرزش (بازخورد لمسی)', style: white),
            secondary: const Icon(Icons.vibration_rounded, color: Colors.white),
          ),
          ListTile(
            leading: const Icon(Icons.restart_alt_rounded, color: GamePalette.wrong),
            title: const Text('شروع دوباره از صفر', style: white),
            subtitle: Text('همهٔ ستاره‌ها و امتیازها پاک می‌شوند.',
                style: TextStyle(color: Colors.white.withValues(alpha: .7))),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('پیشرفت پاک شود؟'),
                  content: const Text('همهٔ ستاره‌ها، امتیازها و آمار بازی پاک می‌شوند و قابل برگشت نیستند.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('انصراف')),
                    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('پاک کن')),
                  ],
                ),
              );
              if (ok == true) await progress.resetAll();
            },
          ),
          const Divider(color: Colors.white24),
          Text(
            '${AppConfig.appNameFa} · نسخهٔ $appVersionFa\nمحتوا برای یادگیری و آشنایی عمومی تهیه شده و جایگزین نظر متخصصان نیست.',
            style: TextStyle(color: Colors.white.withValues(alpha: .7), height: 1.8),
          ),
        ]),
      ),
    );
  }
}
