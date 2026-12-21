import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'game_models.dart';
import 'progress.dart';

/// Hive-backed implementation of [KeyValueStore].
class HiveStore implements KeyValueStore {
  HiveStore(this.box);
  final Box<dynamic> box;
  @override
  Object? read(String key) => box.get(key);
  @override
  Future<void> write(String key, Object value) => box.put(key, value);
  @override
  Iterable<String> get keys => box.keys.map((k) => k.toString());
}

/// Haptic + system sound feedback that respects the player's settings.
class GameFeedback {
  const GameFeedback(this.progress);
  final ProgressController progress;

  void tap() {
    if (progress.hapticsOn) HapticFeedback.selectionClick();
    if (progress.soundOn) SystemSound.play(SystemSoundType.click);
  }

  void correct() {
    if (progress.hapticsOn) HapticFeedback.lightImpact();
    if (progress.soundOn) SystemSound.play(SystemSoundType.click);
  }

  void wrong() {
    if (progress.hapticsOn) HapticFeedback.heavyImpact();
    if (progress.soundOn) SystemSound.play(SystemSoundType.alert);
  }

  void celebrate() {
    if (progress.hapticsOn) HapticFeedback.mediumImpact();
  }
}

/// Makes the game content and the player's progress available to the tree
/// and rebuilds dependants whenever progress changes.
class GameScope extends InheritedNotifier<ProgressController> {
  const GameScope({super.key, required ProgressController progress, required super.child})
      : super(notifier: progress);

  static ProgressController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<GameScope>();
    assert(scope != null, 'GameScope not found');
    return scope!.notifier!;
  }

  static ProgressController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<GameScope>();
    return scope!.notifier!;
  }

  static GameContent contentOf(BuildContext context) => read(context).content;
  static GameFeedback feedbackOf(BuildContext context) => GameFeedback(read(context));
}
