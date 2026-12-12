import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../home/home_screen.dart';
import 'game_view_data.dart';

/// End of a game: final scores (winner first), actions, and a review of
/// every question. Home and Back both leave for Home, never back into the
/// finished game.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({
    super.key,
    this.players = samplePlayers,
    this.review = sampleReview,
  });

  static const routeName = '/game/results';

  final List<PlayerScore> players;
  final List<ReviewItem> review;

  /// go replaces the stack, so the game and its setup are gone.
  static void _home(BuildContext context) => context.go(HomeScreen.routeName);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final ranked = [...players]..sort((a, b) => b.score.compareTo(a.score));
    final headline = switch (ranked) {
      [_] => 'Game over',
      [final first, final second, ...] when first.score == second.score =>
        "It's a draw!",
      [final first, ...] => '${first.name} wins!',
      [] => 'Game over',
    };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _home(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Results'),
          automaticallyImplyLeading: false,
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Text(headline, style: text.headlineSmall, textAlign: .center),
                  const SizedBox(height: AppSpacing.md),
                  for (final (i, p) in ranked.indexed)
                    Card.filled(
                      color: i == 0 ? colors.primaryContainer : null,
                      child: ListTile(
                        leading: CircleAvatar(
                          child: i == 0
                              ? const Icon(Icons.emoji_events)
                              : Text('${i + 1}'),
                        ),
                        title: Text(p.name, maxLines: 1, overflow: .ellipsis),
                        trailing: Text('${p.score}', style: text.titleLarge),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    alignment: .center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      FilledButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.replay),
                        label: const Text('Rematch'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.share_outlined),
                        label: const Text('Share'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _home(context),
                        icon: const Icon(Icons.home_outlined),
                        label: const Text('Home'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Review', style: text.titleLarge),
                  const SizedBox(height: AppSpacing.sm),
                  for (final r in review) _ReviewCard(item: r),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.item});

  final ReviewItem item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final correct = item.chosen == item.correct;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Text(item.question, style: text.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(
                  correct ? Icons.check_circle : Icons.cancel,
                  size: 18,
                  color: correct ? colors.primary : colors.error,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text('Your answer: ${item.chosen ?? 'Skipped'}'),
                ),
              ],
            ),
            if (!correct) Text('Correct answer: ${item.correct}'),
            Text(
              '${(item.timeTakenMs / 1000).toStringAsFixed(1)} s',
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
