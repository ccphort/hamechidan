import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/responsive.dart';
import '../../app/theme/app_theme.dart';
import 'game_models.dart';
import 'game_scope.dart';
import 'game_widgets.dart';
import 'result_screen.dart';
import 'scoring.dart';

enum _Phase { answering, revealed }

const _letters = ['الف', 'ب', 'ج', 'د'];

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.levelId});
  final String levelId;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  late GameLevel level;
  late List<ShuffledQuestion> questions;
  late RunState run;
  final _random = Random();

  late final AnimationController _timer = AnimationController(vsync: this);
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  late final AnimationController _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  _Phase phase = _Phase.answering;
  int? selected;
  bool timedOut = false;
  int lastPoints = 0;
  bool fiftyUsed = false;
  Set<int> hidden = {};
  bool _started = false;
  bool _finishing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    level = GameScope.contentOf(context).level(widget.levelId)!;
    questions = level.questions.map((q) => q.shuffled(_random)).toList();
    run = RunState(total: questions.length, hearts: GameRules.hearts);
    _timer.duration = Duration(seconds: level.secondsPerQuestion);
    _timer.addStatusListener((status) {
      if (status == AnimationStatus.completed && phase == _Phase.answering) _onTimeout();
    });
    _timer.forward(from: 0);
  }

  int get _secondsLeft => ((1 - _timer.value) * level.secondsPerQuestion).ceil();

  @override
  void dispose() {
    _timer.dispose();
    _shake.dispose();
    _pop.dispose();
    super.dispose();
  }

  ShuffledQuestion get current => questions[run.index];

  void _answer(int index) {
    if (phase != _Phase.answering || hidden.contains(index)) return;
    _timer.stop();
    final isCorrect = index == current.correctIndex;
    final secondsTaken = _timer.value * level.secondsPerQuestion;
    final points = run.answer(isCorrect: isCorrect, secondsLeft: _secondsLeft, secondsTaken: secondsTaken);
    final fb = GameScope.feedbackOf(context);
    if (isCorrect) {
      fb.correct();
      _pop.forward(from: 0);
    } else {
      fb.wrong();
      _shake.forward(from: 0);
    }
    setState(() {
      selected = index;
      lastPoints = points;
      phase = _Phase.revealed;
    });
  }

  void _onTimeout() {
    run.answer(isCorrect: false, secondsLeft: 0, secondsTaken: level.secondsPerQuestion.toDouble());
    GameScope.feedbackOf(context).wrong();
    _shake.forward(from: 0);
    setState(() {
      timedOut = true;
      selected = null;
      lastPoints = 0;
      phase = _Phase.revealed;
    });
  }

  void _useFifty() {
    if (fiftyUsed || phase != _Phase.answering) return;
    GameScope.feedbackOf(context).tap();
    final wrongIdx = [
      for (var i = 0; i < 4; i++)
        if (i != current.correctIndex) i
    ]..shuffle(_random);
    setState(() {
      fiftyUsed = true;
      hidden = wrongIdx.take(2).toSet();
    });
  }

  Future<void> _next() async {
    GameScope.feedbackOf(context).tap();
    run.next();
    if (run.finished) {
      await _finish();
      return;
    }
    setState(() {
      phase = _Phase.answering;
      selected = null;
      timedOut = false;
      hidden = {};
    });
    _timer.forward(from: 0);
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    final progress = GameScope.read(context);
    final outcome = await progress.recordRun(level, run);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(GameRoute<void>(ResultScreen(levelId: level.id, run: run, outcome: outcome)));
  }

  Future<bool> _confirmExit() async {
    _timer.stop();
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('از مرحله خارج می‌شوی؟'),
        content: const Text('پیشرفت این مرحله ذخیره نمی‌شود.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('ادامه می‌دهم')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('خروج')),
        ],
      ),
    );
    if (leave != true && phase == _Phase.answering && mounted) _timer.forward();
    return leave == true;
  }

  @override
  Widget build(BuildContext context) {
    final world = GameScope.contentOf(context).world(level.worldId);
    final q = current;
    final multiplier = Scoring.comboMultiplier(run.streak);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmExit()) navigator.pop();
      },
      child: Scaffold(
        backgroundColor: GamePalette.nightBottom,
        body: GameBackground(
          tint: world.color,
          child: SafeArea(
            child: MaxWidth(
              child: Column(children: [
                // HUD
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.x2, AppSpacing.x2, AppSpacing.x4, 0),
                  child: Row(children: [
                    IconButton(
                      tooltip: 'خروج',
                      onPressed: () async {
                        final navigator = Navigator.of(context);
                        if (await _confirmExit()) navigator.pop();
                      },
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                    ),
                    HeartsRow(hearts: run.hearts, max: GameRules.hearts),
                    const Spacer(),
                    TweenAnimationBuilder<int>(
                      tween: IntTween(begin: 0, end: run.score),
                      duration: const Duration(milliseconds: 600),
                      builder: (_, v, __) => StatChip(icon: Icons.bolt_rounded, value: faNum(v)),
                    ),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4, vertical: AppSpacing.x2),
                  child:
                      _SegmentedProgress(total: questions.length, index: run.index, revealed: phase == _Phase.revealed),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
                    child: Column(children: [
                      Row(children: [
                        Expanded(
                          child: Wrap(
                            spacing: AppSpacing.x2,
                            runSpacing: AppSpacing.x1,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                level.isBoss
                                    ? 'چالش استاد'
                                    : 'پرسش ${faNum(run.index + 1)} از ${faNum(questions.length)}',
                                style:
                                    TextStyle(color: Colors.white.withValues(alpha: .85), fontWeight: FontWeight.w700),
                              ),
                              AnimatedSwitcher(
                                duration: AppMotion.medium,
                                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                                child: run.streak >= 3
                                    ? Container(
                                        key: ValueKey(multiplier),
                                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x2, vertical: 2),
                                        decoration: BoxDecoration(
                                          gradient: GamePalette.brandGradient,
                                          borderRadius: BorderRadius.circular(AppRadii.pill),
                                        ),
                                        child: Text(
                                            '🔥 زنجیرهٔ ${faNum(run.streak)} · ×${faNum(multiplier.toStringAsFixed(1).replaceAll('.', '٫'))}',
                                            style: const TextStyle(
                                                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        AnimatedBuilder(
                          animation: _timer,
                          builder: (_, __) => TimerRing(progress: 1 - _timer.value, secondsLeft: _secondsLeft),
                        ),
                      ]),
                      const SizedBox(height: AppSpacing.x3),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 380),
                        transitionBuilder: (child, a) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween(begin: const Offset(.25, 0), end: Offset.zero)
                                .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
                            child: child,
                          ),
                        ),
                        child: _QuestionCard(
                          key: ValueKey(run.index),
                          prompt: q.question.prompt,
                          shake: _shake,
                          mood: phase == _Phase.answering
                              ? OwlMood.thinking
                              : (selected == q.correctIndex ? OwlMood.celebrate : OwlMood.encourage),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x4),
                      for (var i = 0; i < 4; i++)
                        _OptionTile(
                          key: ValueKey('${run.index}-$i'),
                          index: i,
                          text: q.options[i],
                          state: _optionState(i),
                          delay: i,
                          onTap: () => _answer(i),
                        ),
                      if (phase == _Phase.answering)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.x2),
                          child: TextButton.icon(
                            onPressed: fiftyUsed ? null : _useFifty,
                            icon:
                                Icon(Icons.auto_fix_high_rounded, color: fiftyUsed ? Colors.white30 : GamePalette.gold),
                            label: Text(
                              fiftyUsed ? 'کمک ۵۰:۵۰ استفاده شد' : 'کمک ۵۰:۵۰ (یک بار در هر مرحله)',
                              style: TextStyle(
                                  color: fiftyUsed ? Colors.white30 : GamePalette.gold, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.x6),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ),
        bottomNavigationBar: AnimatedSwitcher(
          duration: AppMotion.long,
          transitionBuilder: (child, a) => SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                .animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
            child: child,
          ),
          child: phase == _Phase.revealed
              ? MaxWidth(
                  key: ValueKey('fbw${run.index}'),
                  alignment: Alignment.bottomCenter,
                  child: _FeedbackPanel(
                    key: ValueKey('fb${run.index}'),
                    correct: selected == q.correctIndex,
                    timedOut: timedOut,
                    points: lastPoints,
                    correctAnswer: q.options[q.correctIndex],
                    explanation: q.question.shortExplanation,
                    lastStep: run.index + 1 >= questions.length || run.outOfHearts,
                    outOfHearts: run.outOfHearts,
                    onNext: _next,
                    pop: _pop,
                  ),
                )
              : const SizedBox.shrink(key: ValueKey('none')),
        ),
      ),
    );
  }

  _OptionState _optionState(int i) {
    if (hidden.contains(i)) return _OptionState.hidden;
    if (phase == _Phase.answering) return _OptionState.idle;
    if (i == current.correctIndex) return _OptionState.correct;
    if (i == selected) return _OptionState.wrong;
    return _OptionState.dimmed;
  }
}

class _SegmentedProgress extends StatelessWidget {
  const _SegmentedProgress({required this.total, required this.index, required this.revealed});
  final int total;
  final int index;
  final bool revealed;

  @override
  Widget build(BuildContext context) => Row(
        children: List.generate(total, (i) {
          final filled = i < index || (i == index && revealed);
          final active = i == index;
          return Expanded(
            child: AnimatedContainer(
              duration: AppMotion.long,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.pill),
                color: filled
                    ? GamePalette.gold
                    : active
                        ? Colors.white.withValues(alpha: .55)
                        : Colors.white.withValues(alpha: .18),
              ),
            ),
          );
        }),
      );
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({super.key, required this.prompt, required this.shake, required this.mood});
  final String prompt;
  final Animation<double> shake;
  final OwlMood mood;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: shake,
        builder: (_, child) {
          final t = shake.value;
          final dx = sin(t * pi * 6) * 12 * (1 - t);
          return Transform.translate(offset: Offset(dx, 0), child: child);
        },
        child: LayoutBuilder(builder: (context, constraints) {
          final mascot = (constraints.maxWidth * .22).clamp(64.0, 92.0);
          return Stack(clipBehavior: Clip.none, children: [
            Container(
              width: double.infinity,
              margin: EdgeInsets.only(top: mascot * .3),
              padding: const EdgeInsets.fromLTRB(AppSpacing.x4, AppSpacing.x6, AppSpacing.x4, AppSpacing.x6),
              decoration: BoxDecoration(
                color: GamePalette.card,
                borderRadius: BorderRadius.circular(AppRadii.xl),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: .3), blurRadius: 20, offset: const Offset(0, 10)),
                ],
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.only(end: mascot * .76),
                child: Text(
                  prompt,
                  style: const TextStyle(
                      color: GamePalette.cardInk, fontSize: 20, fontWeight: FontWeight.w700, height: 1.7),
                ),
              ),
            ),
            PositionedDirectional(
              end: -8,
              top: -6,
              child: Mascot(mood: mood, size: mascot, bob: mood == OwlMood.thinking),
            ),
          ]);
        }),
      );
}

enum _OptionState { idle, correct, wrong, dimmed, hidden }

class _OptionTile extends StatelessWidget {
  const _OptionTile(
      {super.key,
      required this.index,
      required this.text,
      required this.state,
      required this.delay,
      required this.onTap});
  final int index;
  final String text;
  final _OptionState state;
  final int delay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color badge, IconData? icon) = switch (state) {
      _OptionState.correct => (GamePalette.correct, Colors.white, GamePalette.correctDeep, Icons.check_rounded),
      _OptionState.wrong => (GamePalette.wrong, Colors.white, GamePalette.wrongDeep, Icons.close_rounded),
      _OptionState.dimmed => (Colors.white.withValues(alpha: .35), GamePalette.cardInk, GamePalette.locked, null),
      _OptionState.hidden => (Colors.white.withValues(alpha: .08), Colors.white24, Colors.white12, null),
      _OptionState.idle => (Colors.white, GamePalette.cardInk, GamePalette.violet, null),
    };
    final lip = state == _OptionState.idle ? const Color(0xFFCFC4EA) : Color.lerp(bg, Colors.black, .3)!;
    final tile = AnimatedContainer(
      duration: AppMotion.medium,
      margin: const EdgeInsets.only(bottom: AppSpacing.x3),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x3, vertical: AppSpacing.x3),
      constraints: const BoxConstraints(minHeight: 60),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.medium),
        boxShadow: state == _OptionState.hidden ? null : [BoxShadow(color: lip, offset: const Offset(0, 4))],
      ),
      child: Row(children: [
        AnimatedContainer(
          duration: AppMotion.medium,
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
          child: icon != null
              ? Icon(icon, color: Colors.white, size: 22)
              : Text(_letters[index],
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
        ),
        const SizedBox(width: AppSpacing.x3),
        Expanded(
          child: Text(
            state == _OptionState.hidden ? '—' : text,
            style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700, height: 1.6),
          ),
        ),
      ]),
    );
    final scaled = AnimatedScale(
      scale: state == _OptionState.correct ? 1.03 : 1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.elasticOut,
      child: tile,
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 260 + delay * 90),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 18 * (1 - v)), child: child),
      ),
      child: Pressable(
        onTap: state == _OptionState.idle ? onTap : null,
        semanticLabel: 'گزینهٔ ${_letters[index]}: $text',
        child: scaled,
      ),
    );
  }
}

class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({
    super.key,
    required this.correct,
    required this.timedOut,
    required this.points,
    required this.correctAnswer,
    required this.explanation,
    required this.lastStep,
    required this.outOfHearts,
    required this.onNext,
    required this.pop,
  });

  final bool correct;
  final bool timedOut;
  final int points;
  final String correctAnswer;
  final String explanation;
  final bool lastStep;
  final bool outOfHearts;
  final VoidCallback onNext;
  final Animation<double> pop;

  @override
  Widget build(BuildContext context) {
    final color = correct ? GamePalette.correct : GamePalette.wrong;
    final title = correct
        ? const ['آفرین! درست بود 🎉', 'عالی بود! 🌟', 'دقیقاً همین! 💡'][points % 3]
        : timedOut
            ? 'وقت تمام شد! ⏰'
            : 'اشتباه شد، اشکالی ندارد!';
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1140),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
          border: Border(top: BorderSide(color: color, width: 4)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .4), blurRadius: 24)],
        ),
        padding: const EdgeInsets.fromLTRB(AppSpacing.x4, AppSpacing.x4, AppSpacing.x4, AppSpacing.x3),
        child: SafeArea(
          top: false,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Icon(correct ? Icons.check_circle_rounded : Icons.cancel_rounded, color: color, size: 30),
              const SizedBox(width: AppSpacing.x2),
              Expanded(
                child: Text(title, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w700)),
              ),
              if (correct)
                ScaleTransition(
                  scale: CurvedAnimation(parent: pop, curve: Curves.elasticOut),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x3, vertical: 2),
                    decoration: BoxDecoration(
                        gradient: GamePalette.goldGradient, borderRadius: BorderRadius.circular(AppRadii.pill)),
                    child: Text('+${faNum(points)}',
                        style: const TextStyle(color: GamePalette.cardInk, fontWeight: FontWeight.w700, fontSize: 18)),
                  ),
                ),
            ]),
            if (!correct)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.x1),
                child: Text('پاسخ درست: $correctAnswer',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, height: 1.7)),
              ),
            const SizedBox(height: AppSpacing.x2),
            ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * (Responsive.isShort(context) ? .16 : .22)),
              child: SingleChildScrollView(
                child: Text.rich(
                  TextSpan(children: [
                    const TextSpan(
                        text: 'می‌دانستی؟ ', style: TextStyle(color: GamePalette.gold, fontWeight: FontWeight.w700)),
                    TextSpan(text: explanation),
                  ]),
                  style: TextStyle(color: Colors.white.withValues(alpha: .88), height: 1.9, fontSize: 14),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.x3),
            GameButton(
              label: outOfHearts ? 'جان‌ها تمام شد · نتیجه' : (lastStep ? 'دیدن نتیجه' : 'پرسش بعدی'),
              icon: lastStep || outOfHearts ? Icons.emoji_events_rounded : Icons.arrow_forward_rounded,
              color: correct ? GamePalette.correct : GamePalette.gold,
              textColor: correct ? Colors.white : GamePalette.cardInk,
              onTap: onNext,
            ),
          ]),
        ),
      ),
    );
  }
}
