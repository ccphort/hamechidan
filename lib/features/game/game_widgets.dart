import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// Mascot expressions bundled as assets.
enum OwlMood { happy, thinking, encourage, celebrate }

String owlAsset(OwlMood mood) => switch (mood) {
      OwlMood.happy => 'assets/images/owl_happy.png',
      OwlMood.thinking => 'assets/images/owl_thinking.png',
      OwlMood.encourage => 'assets/images/owl_encourage.png',
      OwlMood.celebrate => 'assets/images/owl_celebrate.png',
    };

IconData worldIcon(String key) => switch (key) {
      'science' => Icons.science_rounded,
      'body' => Icons.favorite_rounded,
      'space' => Icons.rocket_launch_rounded,
      'nature' => Icons.eco_rounded,
      'history' => Icons.account_balance_rounded,
      'technology' => Icons.memory_rounded,
      'health' => Icons.health_and_safety_rounded,
      _ => Icons.diversity_3_rounded,
    };

/// Persian digits for numbers shown in the UI.
String faNum(Object value) {
  const digits = '۰۱۲۳۴۵۶۷۸۹';
  return value.toString().replaceAllMapped(RegExp(r'[0-9]'), (m) => digits[int.parse(m[0]!)]);
}

/// Night-violet gradient background with softly twinkling stars.
class GameBackground extends StatefulWidget {
  const GameBackground({super.key, required this.child, this.tint});
  final Widget child;
  final Color? tint;

  @override
  State<GameBackground> createState() => _GameBackgroundState();
}

class _GameBackgroundState extends State<GameBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _twinkle =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

  @override
  void dispose() {
    _twinkle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tint = widget.tint;
    final gradient = tint == null
        ? GamePalette.background
        : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(tint, GamePalette.nightTop, .45)!, GamePalette.nightBottom],
          );
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: gradient),
      child: Stack(fit: StackFit.expand, children: [
        IgnorePointer(
          child: reduceMotion
              ? CustomPaint(painter: _StarfieldPainter(0))
              : AnimatedBuilder(
                  animation: _twinkle,
                  builder: (_, __) => CustomPaint(painter: _StarfieldPainter(_twinkle.value)),
                ),
        ),
        widget.child,
      ]),
    );
  }
}

class _StarfieldPainter extends CustomPainter {
  _StarfieldPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(42);
    final paint = Paint();
    for (var i = 0; i < 46; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final r = random.nextDouble() * 1.6 + .4;
      final phase = random.nextDouble();
      final alpha = (.25 + .55 * (0.5 + 0.5 * sin((t + phase) * 2 * pi))).clamp(0.0, 1.0);
      paint.color = Colors.white.withValues(alpha: alpha * .7);
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(_StarfieldPainter old) => old.t != t;
}

/// Scales down while pressed and springs back: the core "juicy" button feel.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.semanticLabel});
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: enabled ? () => setState(() => _down = false) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? .94 : 1,
          duration: AppMotion.short,
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Chunky 3D game button with a darker "lip" underneath.
class GameButton extends StatelessWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = GamePalette.gold,
    this.textColor = GamePalette.cardInk,
    this.expand = true,
    this.height = 58,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color color;
  final Color textColor;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final lip = Color.lerp(color, Colors.black, .28)!;
    final face = Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.medium),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color.lerp(color, Colors.white, .25)!, color],
        ),
        boxShadow: [BoxShadow(color: lip, offset: const Offset(0, 5))],
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, color: textColor), const SizedBox(width: AppSpacing.x2)],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    return Opacity(
      opacity: onTap == null ? .5 : 1,
      child: Pressable(onTap: onTap, semanticLabel: label, child: face),
    );
  }
}

/// Row of 0-3 stars; filled ones are gold.
class StarRow extends StatelessWidget {
  const StarRow({super.key, required this.stars, this.size = 18, this.max = 3});
  final int stars;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '${faNum(stars)} ستاره از ${faNum(max)}',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            max,
            (i) => Padding(
              padding: EdgeInsets.only(top: i == 1 ? 0 : size * .25),
              child: Icon(
                Icons.star_rounded,
                size: size,
                color: i < stars ? GamePalette.gold : Colors.white.withValues(alpha: .22),
                shadows: i < stars ? const [Shadow(color: Color(0x66F59E0B), blurRadius: 6)] : null,
              ),
            ),
          ),
        ),
      );
}

/// Pill-shaped HUD chip (stars, score, hearts).
class StatChip extends StatelessWidget {
  const StatChip({super.key, required this.icon, required this.value, this.color = GamePalette.gold});
  final IconData icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(AppSpacing.x3, AppSpacing.x1, AppSpacing.x3, AppSpacing.x1),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: .25),
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(color: Colors.white.withValues(alpha: .12)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: AppSpacing.x1),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
        ]),
      );
}

/// The owl mascot, gently bobbing up and down.
class Mascot extends StatefulWidget {
  const Mascot({super.key, required this.mood, this.size = 140, this.bob = true});
  final OwlMood mood;
  final double size;
  final bool bob;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = AnimatedSwitcher(
      duration: AppMotion.long,
      transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
      child: Image.asset(
        owlAsset(widget.mood),
        key: ValueKey(widget.mood),
        height: widget.size,
        fit: BoxFit.contain,
        semanticLabel: 'جغد همه‌چی‌دان',
        errorBuilder: (_, __, ___) => Icon(Icons.emoji_nature, size: widget.size * .6, color: Colors.white),
      ),
    );
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!widget.bob || reduceMotion) return image;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -6 * Curves.easeInOut.transform(_c.value)),
        child: child,
      ),
      child: image,
    );
  }
}

/// White speech bubble used next to the mascot.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4, vertical: AppSpacing.x3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppRadii.large),
            topRight: Radius.circular(AppRadii.large),
            bottomLeft: Radius.circular(AppRadii.large),
            bottomRight: Radius.circular(4),
          ),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .2), blurRadius: 16, offset: const Offset(0, 6))],
        ),
        child: Text(text, style: const TextStyle(color: GamePalette.cardInk, fontWeight: FontWeight.w700, height: 1.7)),
      );
}

/// Hearts (lives) indicator; lost hearts shrink and fade.
class HeartsRow extends StatelessWidget {
  const HeartsRow({super.key, required this.hearts, required this.max});
  final int hearts;
  final int max;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '${faNum(hearts)} جان باقی مانده',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(max, (i) {
            final alive = i < hearts;
            return AnimatedScale(
              scale: alive ? 1 : .7,
              duration: AppMotion.long,
              curve: Curves.elasticOut,
              child: Icon(
                alive ? Icons.favorite_rounded : Icons.heart_broken_rounded,
                color: alive ? GamePalette.wrong : Colors.white.withValues(alpha: .25),
                size: 24,
              ),
            );
          }),
        ),
      );
}

/// Circular countdown ring; turns red in the last seconds.
class TimerRing extends StatelessWidget {
  const TimerRing({super.key, required this.progress, required this.secondsLeft, this.size = 54});
  final double progress;
  final int secondsLeft;
  final double size;

  @override
  Widget build(BuildContext context) {
    final danger = secondsLeft <= 5;
    final color = danger ? GamePalette.wrong : GamePalette.teal;
    return Semantics(
      label: '${faNum(secondsLeft)} ثانیه مانده',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(alignment: Alignment.center, children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              strokeWidth: 5,
              strokeCap: StrokeCap.round,
              color: color,
              backgroundColor: Colors.white.withValues(alpha: .15),
            ),
          ),
          AnimatedDefaultTextStyle(
            duration: AppMotion.short,
            style: TextStyle(
              color: danger ? GamePalette.wrong : Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: danger ? 20 : 18,
              fontFamily: 'Vazirmatn',
            ),
            child: Text(faNum(secondsLeft)),
          ),
        ]),
      ),
    );
  }
}

/// Burst of colourful confetti that plays once.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key, this.count = 70});
  final int count;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))..forward();
  late final List<_Particle> _particles = List.generate(widget.count, (i) => _Particle(Random(i * 97 + 13)));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, __) => CustomPaint(painter: _ConfettiPainter(_particles, _c.value), size: Size.infinite),
        ),
      );
}

class _Particle {
  _Particle(Random r)
      : angle = -pi / 2 + (r.nextDouble() - .5) * pi * 1.1,
        speed = .55 + r.nextDouble() * .7,
        spin = (r.nextDouble() - .5) * 14,
        size = 6 + r.nextDouble() * 7,
        color = const [
          GamePalette.gold,
          GamePalette.teal,
          GamePalette.magenta,
          Color(0xFF60A5FA),
          GamePalette.wrong,
          Colors.white,
        ][r.nextInt(6)];
  final double angle, speed, spin, size;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.particles, this.t);
  final List<_Particle> particles;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height * .38);
    final paint = Paint();
    for (final p in particles) {
      final dist = p.speed * size.height * .55 * Curves.easeOut.transform(t);
      final gravity = 260 * t * t;
      final pos = origin + Offset(cos(p.angle) * dist, sin(p.angle) * dist + gravity);
      paint.color = p.color.withValues(alpha: (1 - t).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.spin * t);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * .55), const Radius.circular(2)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}

/// Page route with a scale + fade "zoom into the game" transition.
class GameRoute<T> extends PageRouteBuilder<T> {
  GameRoute(Widget page)
      : super(
          transitionDuration: const Duration(milliseconds: 420),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (_, __, ___) => page,
          transitionsBuilder: (_, animation, __, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(scale: Tween(begin: .94, end: 1.0).animate(curved), child: child),
            );
          },
        );
}
