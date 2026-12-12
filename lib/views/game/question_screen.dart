import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/voice/spoken_option_matcher.dart';
import '../../core/voice/voice_controller.dart';
import 'game_view_data.dart';

/// Answering one tile: timer, score, the question, four answers, lifelines
/// and voice buttons. With [voice], the question is read aloud and answered
/// by speaking.
class QuestionScreen extends StatefulWidget {
  const QuestionScreen({
    super.key,
    this.category = 'Science',
    this.value = 300,
    this.secondsLeft = 12,
    this.totalSeconds = 20,
    this.score = 1200,
    this.question = sampleQuestion,
    this.answers = sampleAnswers,
    this.hidden = const {},
    this.voice,
    this.onAnswer,
    this.onFiftyFifty,
    this.onSkip,
  });

  static const routeName = '/game/question';

  final String category;

  /// The tile's points value.
  final int value;
  final int secondsLeft;
  final int totalSeconds;
  final int score;
  final String question;

  /// Options A–D, in display order.
  final List<String> answers;

  /// Indices of options removed by 50/50; their slots stay empty.
  final Set<int> hidden;

  /// Reads the question aloud and listens for the answer; null disables voice.
  final VoiceController? voice;

  /// Called with the picked option's index, by tap or by voice.
  final ValueChanged<int>? onAnswer;

  /// Called by the 50/50 button; null disables it.
  final VoidCallback? onFiftyFifty;

  /// Called by the Skip button; null disables it.
  final VoidCallback? onSkip;

  @override
  State<QuestionScreen> createState() => _QuestionScreenState();
}

class _QuestionScreenState extends State<QuestionScreen> {
  static const _retryPrompt =
      "Didn't catch that. Say A, B, C or D, or the answer.";

  int? _picked;

  /// Bumped to abandon an in-flight read-and-listen run.
  var _run = 0;

  @override
  void initState() {
    super.initState();
    if (widget.voice != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _readAndListen());
    }
  }

  @override
  void didUpdateWidget(QuestionScreen old) {
    super.didUpdateWidget(old);
    if (old.question != widget.question ||
        !listEquals(old.answers, widget.answers)) {
      _picked = null;
      if (widget.voice != null) _readAndListen();
    }
  }

  @override
  void dispose() {
    _run++;
    final voice = widget.voice;
    if (voice != null && voice.activity == _lastActivity) voice.stop();
    super.dispose();
  }

  /// [VoiceController.activity] right after this screen last used the voice.
  var _lastActivity = -1;

  /// Calls [use] on the voice and records it as this screen's latest use.
  Future<T> _useVoice<T>(Future<T> Function(VoiceController voice) use) {
    final result = use(widget.voice!);
    _lastActivity = widget.voice!.activity;
    return result;
  }

  bool _current(int run) => mounted && run == _run && _picked == null;

  Future<void> _readAndListen() async {
    final run = ++_run;
    try {
      await _useVoice(
        (v) => v.speak(questionSpeech(widget.question, widget.answers)),
      );
      if (_current(run)) await _listen(run, retry: true);
    } on VoiceException catch (e) {
      _fail(run, e);
    }
  }

  Future<void> _listenOnce() async {
    final run = ++_run;
    try {
      await _listen(run);
    } on VoiceException catch (e) {
      _fail(run, e);
    }
  }

  Future<void> _listen(int run, {bool retry = false}) async {
    final heard = await _useVoice((v) => v.hear());
    if (!_current(run)) return;
    final index = matchSpokenOption(heard, widget.answers);
    if (index != null && !widget.hidden.contains(index)) return _pick(index);
    if (retry) {
      await _useVoice((v) => v.speak(_retryPrompt));
      if (_current(run)) await _listen(run);
    } else {
      _showMessage(_retryPrompt);
    }
  }

  void _pick(int index) {
    if (_picked != null || widget.hidden.contains(index)) return;
    _run++;
    setState(() => _picked = index);
    widget.onAnswer?.call(index);
    if (widget.voice != null) {
      _useVoice((v) => v.speak('${'ABCD'[index]}, ${widget.answers[index]}'))
          .ignore();
    }
  }

  void _fail(int run, VoiceException error) {
    if (!mounted || run != _run) return;
    _showMessage(error.message);
    _useVoice((v) => v.speak(error.message)).ignore();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final voice = widget.voice;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category, maxLines: 1, overflow: .ellipsis),
        actions: [
          ListenableBuilder(
            listenable: voice ?? const AlwaysStoppedAnimation(0),
            builder: (context, _) => Row(
              children: [
                IconButton(
                  tooltip: 'Read aloud',
                  icon: Icon(
                    voice?.status == VoiceStatus.speaking
                        ? Icons.volume_up
                        : Icons.volume_up_outlined,
                  ),
                  onPressed: voice == null ? null : _readAndListen,
                ),
                IconButton(
                  tooltip: 'Answer by voice',
                  icon: Icon(
                    voice?.status == VoiceStatus.listening
                        ? Icons.mic
                        : Icons.mic_none,
                  ),
                  onPressed: voice == null || _picked != null
                      ? null
                      : _listenOnce,
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  crossAxisAlignment: .stretch,
                  children: [
                    Row(
                      children: [
                        Chip(
                          avatar: const Icon(Icons.star_outline),
                          label: Text('${widget.value} pts'),
                        ),
                        const Spacer(),
                        Text('Score: ${widget.score}', style: text.titleMedium),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Icon(Icons.timer_outlined, color: colors.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Text('${widget.secondsLeft}s', style: text.titleMedium),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: widget.totalSeconds == 0
                                ? 0
                                : widget.secondsLeft / widget.totalSeconds,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(widget.question, style: text.titleLarge),
                    const SizedBox(height: AppSpacing.lg),
                    GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: box.maxWidth < 600 ? 1 : 2,
                        mainAxisSpacing: AppSpacing.sm,
                        crossAxisSpacing: AppSpacing.sm,
                        mainAxisExtent: 72,
                      ),
                      children: [
                        for (final (i, a) in widget.answers.indexed)
                          if (widget.hidden.contains(i))
                            const SizedBox.shrink()
                          else
                            _AnswerButton(
                              index: i,
                              text: a,
                              selected: _picked == i,
                              onPressed: () => _pick(i),
                            ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      alignment: .center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        OutlinedButton.icon(
                          onPressed: widget.onFiftyFifty,
                          icon: const Icon(Icons.filter_2),
                          label: const Text('50/50'),
                        ),
                        OutlinedButton.icon(
                          onPressed: widget.onSkip,
                          icon: const Icon(Icons.skip_next),
                          label: const Text('Skip'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.index,
    required this.text,
    required this.selected,
    required this.onPressed,
  });

  final int index;
  final String text;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final quiz = context.quizColors;
    final background = quiz.answers[index];
    final foreground = quiz.onAnswers[index];
    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        alignment: .centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.md),
        ),
        side: selected
            ? BorderSide(
                color: Theme.of(context).colorScheme.onSurface,
                width: 3,
              )
            : null,
      ),
      onPressed: onPressed,
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: foreground,
            foregroundColor: background,
            child: Text('ABCD'[index]),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: foreground),
              maxLines: 2,
              overflow: .ellipsis,
            ),
          ),
          if (selected) Icon(Icons.check_circle, color: foreground),
        ],
      ),
    );
  }
}
