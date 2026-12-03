import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'game_view_data.dart';

/// Answering one tile: timer, score, the question, four answers, lifelines
/// and voice buttons.
class QuestionScreen extends StatelessWidget {
  const QuestionScreen({
    super.key,
    this.category = 'Science',
    this.value = 300,
    this.secondsLeft = 12,
    this.totalSeconds = 20,
    this.score = 1200,
    this.question = sampleQuestion,
    this.answers = sampleAnswers,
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

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(category, maxLines: 1, overflow: .ellipsis),
        actions: [
          IconButton(
            tooltip: 'Read aloud',
            icon: const Icon(Icons.volume_up_outlined),
            onPressed: () {},
          ),
          IconButton(
            tooltip: 'Answer by voice',
            icon: const Icon(Icons.mic_none),
            onPressed: () {},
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
                          label: Text('$value pts'),
                        ),
                        const Spacer(),
                        Text('Score: $score', style: text.titleMedium),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Icon(Icons.timer_outlined, color: colors.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Text('${secondsLeft}s', style: text.titleMedium),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: totalSeconds == 0
                                ? 0
                                : secondsLeft / totalSeconds,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(question, style: text.titleLarge),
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
                        for (final (i, a) in answers.indexed)
                          _AnswerButton(index: i, text: a),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      alignment: .center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.filter_2),
                          label: const Text('50/50'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {},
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
  const _AnswerButton({required this.index, required this.text});

  final int index;
  final String text;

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
      ),
      onPressed: () {},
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
        ],
      ),
    );
  }
}
