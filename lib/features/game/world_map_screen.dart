import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/responsive.dart';
import '../../app/theme/app_theme.dart';
import 'game_models.dart';
import 'game_scope.dart';
import 'game_widgets.dart';
import 'progress.dart';
import 'quiz_screen.dart';

/// A world's level map: a winding path of level nodes from the start flag at
/// the bottom to the boss trophy at the top.
class WorldMapScreen extends StatefulWidget {
  const WorldMapScreen({super.key, required this.worldId, this.openLevelId});
  final String worldId;

  /// When set, the level's start sheet opens right after the map appears.
  final String? openLevelId;

  @override
  State<WorldMapScreen> createState() => _WorldMapScreenState();
}

class _WorldMapScreenState extends State<WorldMapScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
    ..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    final open = widget.openLevelId;
    if (open != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final level = GameScope.contentOf(context).level(open);
        if (level != null) _showLevelSheet(level);
      });
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = GameScope.of(context);
    final world = progress.content.world(widget.worldId);
    final levels = world.levels;
    GameLevel? current;
    for (final l in levels) {
      if (progress.isLevelUnlocked(l) && !progress.isLevelCompleted(l)) {
        current = l;
        break;
      }
    }

    return Scaffold(
      backgroundColor: GamePalette.nightBottom,
      body: GameBackground(
        tint: world.color,
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2, vertical: AppSpacing.x2),
              child: Row(children: [
                IconButton(
                  tooltip: 'بازگشت',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                ),
                Icon(worldIcon(world.icon), color: Colors.white),
                const SizedBox(width: AppSpacing.x2),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(world.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700, height: 1.4)),
                    Text(world.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.white.withValues(alpha: .75), fontSize: 13)),
                  ]),
                ),
                StatChip(
                    icon: Icons.star_rounded, value: '${faNum(progress.worldStars(world))}/${faNum(world.maxStars)}'),
              ]),
            ),
            Expanded(
              child: LayoutBuilder(builder: (context, constraints) {
                const nodeGap = 150.0;
                final height = max(constraints.maxHeight, nodeGap * (levels.length + 1) + 40);
                // The path lives in a centered column no wider than the
                // content width, so wide screens and landscape stay compact.
                final width = min(constraints.maxWidth, Responsive.maxContentWidth);
                final mascotSize = (width * .24).clamp(64.0, 96.0);
                Offset pos(int i) {
                  // Zig-zag columns, bottom to top.
                  final xs = [.5, .25, .72, .38, .65];
                  final x = width * xs[i % xs.length];
                  final spacing = (height - 140) / levels.length;
                  final y = height - 34 - (i + 1) * spacing;
                  return Offset(x, y);
                }

                final points = [Offset(width * .5, height - 34), for (var i = 0; i < levels.length; i++) pos(i)];
                return SingleChildScrollView(
                  reverse: true,
                  child: Center(
                    child: SizedBox(
                      height: height,
                      width: width,
                      child: Stack(clipBehavior: Clip.none, children: [
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _PathPainter(points, completed: levels.where(progress.isLevelCompleted).length),
                          ),
                        ),
                        // Start flag.
                        Positioned(
                          left: points.first.dx - 22,
                          top: points.first.dy - 22,
                          child: const Icon(Icons.flag_rounded, color: GamePalette.gold, size: 44),
                        ),
                        for (var i = 0; i < levels.length; i++)
                          Positioned(
                            left: points[i + 1].dx - 48,
                            top: points[i + 1].dy - 48,
                            width: 96,
                            child: _LevelNode(
                              level: levels[i],
                              progress: progress,
                              pulse: levels[i] == current ? _pulse : null,
                              color: world.color,
                              onTap: () => _onNodeTap(levels[i], progress),
                            ),
                          ),
                        if (current != null)
                          Positioned(
                            left: (points[current.index + 1].dx > width / 2
                                    ? points[current.index + 1].dx - 54 - mascotSize
                                    : points[current.index + 1].dx + 46)
                                .clamp(0.0, max(0.0, width - mascotSize)),
                            top: points[current.index + 1].dy - 70,
                            child: IgnorePointer(child: Mascot(mood: OwlMood.happy, size: mascotSize)),
                          ),
                      ]),
                    ),
                  ),
                );
              }),
            ),
          ]),
        ),
      ),
    );
  }

  void _onNodeTap(GameLevel level, ProgressController progress) {
    final fb = GameScope.feedbackOf(context);
    if (!progress.isLevelUnlocked(level)) {
      fb.wrong();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('اول مرحلهٔ قبلی را دست‌کم با یک ستاره تمام کن! 🔒')));
      return;
    }
    fb.tap();
    _showLevelSheet(level);
  }

  void _showLevelSheet(GameLevel level) {
    final progress = GameScope.read(context);
    if (!progress.isLevelUnlocked(level)) return;
    final world = progress.content.world(level.worldId);
    final navigator = Navigator.of(context);
    // isScrollControlled lets the sheet be as tall as its content needs. With
    // the default (max 9/16 of the screen height) the sheet's column
    // overflowed on short screens (landscape, emulator windows, small
    // phones) and the start button was laid out outside the sheet's bounds,
    // where it was painted but could not receive taps.
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: Responsive.maxContentWidth),
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _LevelSheet(
        level: level,
        world: world,
        stars: progress.starsFor(level.id),
        best: progress.bestScoreFor(level.id),
        onStart: () {
          Navigator.of(sheetContext).pop();
          navigator.push(GameRoute<void>(QuizScreen(levelId: level.id)));
        },
      ),
    );
  }
}

class _LevelNode extends StatelessWidget {
  const _LevelNode(
      {required this.level, required this.progress, required this.pulse, required this.color, required this.onTap});
  final GameLevel level;
  final ProgressController progress;
  final Animation<double>? pulse;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unlocked = progress.isLevelUnlocked(level);
    final stars = progress.starsFor(level.id);
    final size = level.isBoss ? 84.0 : 74.0;
    final faceColors = !unlocked
        ? [const Color(0xFF8E87A8), GamePalette.locked]
        : level.isBoss
            ? [const Color(0xFFFFE08A), GamePalette.goldDeep]
            : [Color.lerp(color, Colors.white, .3)!, color];
    Widget node = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: faceColors),
        border: Border.all(color: Colors.white.withValues(alpha: unlocked ? .9 : .3), width: 4),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .35), offset: const Offset(0, 6), blurRadius: 8),
        ],
      ),
      alignment: Alignment.center,
      child: !unlocked
          ? const Icon(Icons.lock_rounded, color: Colors.white70, size: 30)
          : level.isBoss
              ? const Icon(Icons.emoji_events_rounded, color: Colors.white, size: 40)
              : Text(faNum(level.number),
                  style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700, height: 1.2)),
    );
    final p = pulse;
    if (p != null) {
      node = AnimatedBuilder(
        animation: p,
        builder: (_, child) => Transform.scale(scale: 1 + .08 * p.value, child: child),
        child: node,
      );
    }
    return Pressable(
      onTap: onTap,
      semanticLabel: level.isBoss ? 'چالش استاد' : 'مرحلهٔ ${faNum(level.number)}',
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        node,
        const SizedBox(height: 4),
        if (unlocked) StarRow(stars: stars, size: 20),
        if (level.isBoss)
          const Text('چالش استاد',
              style: TextStyle(color: GamePalette.gold, fontWeight: FontWeight.w700, fontSize: 12)),
      ]),
    );
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter(this.points, {required this.completed});
  final List<Offset> points;
  final int completed;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < points.length - 1; i++) {
      final a = points[i], b = points[i + 1];
      final mid = Offset((a.dx + b.dx) / 2 + (i.isEven ? 40 : -40), (a.dy + b.dy) / 2);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(mid.dx, mid.dy, b.dx, b.dy);
      final done = i < completed + 1;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..color = (done ? GamePalette.gold : Colors.white).withValues(alpha: done ? .85 : .22);
      // Dashed stroke.
      for (final metric in path.computeMetrics()) {
        var d = 0.0;
        while (d < metric.length) {
          canvas.drawPath(metric.extractPath(d, min(d + 14, metric.length)), paint);
          d += 26;
        }
      }
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) => old.completed != completed || old.points != points;
}

class _LevelSheet extends StatelessWidget {
  const _LevelSheet(
      {required this.level, required this.world, required this.stars, required this.best, required this.onStart});
  final GameLevel level;
  final GameWorld world;
  final int stars;
  final int best;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final title = level.isBoss ? 'چالش استاد ${world.title}' : 'مرحلهٔ ${faNum(level.number)}';
    final short = Responsive.isShort(context);
    final maxHeight = MediaQuery.sizeOf(context).height * .92;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.x3),
        padding: EdgeInsets.all(short ? AppSpacing.x4 : AppSpacing.x6),
        decoration: BoxDecoration(
          color: const Color(0xFF241447),
          borderRadius: BorderRadius.circular(AppRadii.xl),
          border: Border.all(color: Colors.white.withValues(alpha: .12)),
        ),
        child: SafeArea(
          top: false,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            // Details scroll when space is tight; the start button below them
            // always stays visible and tappable.
            Flexible(
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    Mascot(mood: OwlMood.thinking, size: short ? 64 : 90, bob: false),
                    const SizedBox(width: AppSpacing.x3),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                        StarRow(stars: stars, size: 26),
                        if (best > 0)
                          Text('بهترین امتیاز: ${faNum(best)}',
                              style: TextStyle(color: Colors.white.withValues(alpha: .75))),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: AppSpacing.x4),
                  Wrap(spacing: AppSpacing.x2, runSpacing: AppSpacing.x2, alignment: WrapAlignment.center, children: [
                    StatChip(
                        icon: Icons.quiz_rounded,
                        value: '${faNum(level.questions.length)} پرسش',
                        color: GamePalette.teal),
                    StatChip(
                        icon: Icons.timer_rounded,
                        value: '${faNum(level.secondsPerQuestion)} ثانیه',
                        color: Colors.white),
                    StatChip(
                        icon: Icons.favorite_rounded,
                        value: '${faNum(GameRules.hearts)} جان',
                        color: GamePalette.wrong),
                  ]),
                  const SizedBox(height: AppSpacing.x3),
                  Text(
                    level.isBoss
                        ? 'پرسش‌هایی از سراسر این دنیا، با زمان کمتر. آماده‌ای؟'
                        : '۳ ستاره: همه درست و سریع · ۲ ستاره: ۸۰٪ درست · ۱ ستاره: ۶۰٪ درست',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white.withValues(alpha: .8), height: 1.8),
                  ),
                ]),
              ),
            ),
            SizedBox(height: short ? AppSpacing.x3 : AppSpacing.x4),
            GameButton(
              key: const ValueKey('level-start'),
              label: stars > 0 ? 'دوباره بازی کن' : 'بزن بریم!',
              icon: Icons.play_arrow_rounded,
              onTap: onStart,
            ),
          ]),
        ),
      ),
    );
  }
}
