import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Layout helpers shared by every screen so the game adapts to small phones,
/// tall phones, tablets, emulator windows and landscape.
abstract final class Responsive {
  /// Widest the main content column ever gets; wider screens center it.
  static const double maxContentWidth = 600;

  /// Below this logical height the layout is treated as "short" (landscape
  /// phones, emulator windows) and decorative elements shrink.
  static const double shortHeight = 560;

  static Size sizeOf(BuildContext context) => MediaQuery.sizeOf(context);

  static bool isShort(BuildContext context) => sizeOf(context).height < shortHeight;

  static bool isLandscape(BuildContext context) {
    final s = sizeOf(context);
    return s.width > s.height;
  }

  /// Horizontal padding that keeps content inside [maxWidth] and centered,
  /// never less than [min].
  static double sidePadding(double width, {double min = 16, double maxWidth = maxContentWidth}) =>
      math.max(min, (width - maxWidth) / 2);

  /// Scales a decorative size (mascot, logo) with the shortest side of the
  /// screen, clamped between [min] and [max].
  static double scaled(BuildContext context, {required double max, required double min, double factor = .3}) {
    final s = sizeOf(context);
    return (math.min(s.width, s.height) * factor).clamp(min, max).toDouble();
  }
}

/// Centers [child] horizontally and limits its width to [maxWidth].
class MaxWidth extends StatelessWidget {
  const MaxWidth({
    super.key,
    required this.child,
    this.maxWidth = Responsive.maxContentWidth,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final double maxWidth;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => Align(
        alignment: alignment,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}
