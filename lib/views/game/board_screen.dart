import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'game_view_data.dart';

/// The board players pick tiles from: one column per category, one row per
/// tile value, with the scoreboard and whose turn it is.
class GameBoardScreen extends StatelessWidget {
  const GameBoardScreen({
    super.key,
    this.categories = sampleBoard,
    this.players = samplePlayers,
    this.currentPlayer = 0,
    this.onTilePressed,
  });

  static const routeName = '/game/board';

  /// Board columns; every category has the same number of tiles.
  final List<BoardCategory> categories;
  final List<PlayerScore> players;

  /// Index into [players] of who picks next.
  final int currentPlayer;
  final void Function(int column, int row)? onTilePressed;

  @override
  Widget build(BuildContext context) {
    final grid = _BoardGrid(
      categories: categories,
      onTilePressed: onTilePressed,
    );
    final turn = _TurnBanner(name: players[currentPlayer].name);
    return Scaffold(
      appBar: AppBar(title: const Text('Game board')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: LayoutBuilder(
            builder: (context, box) => box.maxWidth < 600
                ? Column(
                    children: [
                      turn,
                      const SizedBox(height: AppSpacing.sm),
                      _Scoreboard(players: players, current: currentPlayer),
                      const SizedBox(height: AppSpacing.md),
                      Expanded(child: grid),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: grid),
                      const SizedBox(width: AppSpacing.md),
                      SizedBox(
                        width: 220,
                        child: Column(
                          children: [
                            turn,
                            const SizedBox(height: AppSpacing.sm),
                            Expanded(
                              child: _Scoreboard(
                                players: players,
                                current: currentPlayer,
                                vertical: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _BoardGrid extends StatelessWidget {
  const _BoardGrid({required this.categories, required this.onTilePressed});

  final List<BoardCategory> categories;
  final void Function(int column, int row)? onTilePressed;

  static const _maxColumnWidth = 160.0;
  static const _headerHeight = 48.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final rows = categories.first.tiles.length;
    return LayoutBuilder(
      builder: (context, box) => Center(
        child: SizedBox(
          width: min(box.maxWidth, categories.length * _maxColumnWidth),
          child: Column(
            children: [
              SizedBox(
                height: _headerHeight,
                child: Row(
                  children: [
                    for (final c in categories)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xs),
                          child: Center(
                            child: Text(
                              c.name,
                              style: text.labelMedium,
                              textAlign: .center,
                              maxLines: 2,
                              overflow: .ellipsis,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              for (var row = 0; row < rows; row++)
                Expanded(
                  child: Row(
                    children: [
                      for (final (column, c) in categories.indexed)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.xs),
                            child: _Tile(
                              tile: c.tiles[row],
                              onPressed: () => onTilePressed?.call(column, row),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.tile, required this.onPressed});

  final BoardTile tile;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final quiz = context.quizColors;
    return Material(
      color: tile.played ? quiz.tilePlayed : quiz.tile,
      borderRadius: BorderRadius.circular(AppSpacing.sm),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: tile.played ? null : onPressed,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xs),
            child: FittedBox(
              fit: .scaleDown,
              child: Text(
                '${tile.value}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: tile.played ? quiz.onTilePlayed : quiz.onTile,
                  fontWeight: .bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TurnBanner extends StatelessWidget {
  const _TurnBanner({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card.filled(
      margin: EdgeInsets.zero,
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(Icons.play_arrow, color: colors.onPrimaryContainer),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Your turn: $name',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: colors.onPrimaryContainer),
                maxLines: 1,
                overflow: .ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Scoreboard extends StatelessWidget {
  const _Scoreboard({
    required this.players,
    required this.current,
    this.vertical = false,
  });

  final List<PlayerScore> players;
  final int current;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final cards = [
      for (final (i, p) in players.indexed)
        _ScoreCard(player: p, isCurrent: i == current),
    ];
    if (vertical) return ListView(children: cards);
    return Row(children: [for (final c in cards) Expanded(child: c)]);
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.player, required this.isCurrent});

  final PlayerScore player;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Card.filled(
      color: isCurrent ? colors.secondaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Column(
          children: [
            Text(
              player.name,
              style: text.bodySmall,
              maxLines: 1,
              overflow: .ellipsis,
            ),
            Text('${player.score}', style: text.titleMedium),
          ],
        ),
      ),
    );
  }
}
