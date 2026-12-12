import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/voice/voice_controller.dart';
import '../../data/models/game_config.dart';
import '../../data/repositories/board_repository.dart';
import '../../viewmodels/game_view_model.dart';
import 'board_screen.dart';
import 'question_screen.dart';
import 'results_screen.dart';

/// Plays one game: loads the board, then shows the board, the open question
/// or the results as the game moves through its phases.
class GameScreen extends StatelessWidget {
  const GameScreen({
    super.key,
    required this.config,
    required this.boards,
    this.voice,
  });

  static const routeName = '/game';

  final GameConfig config;
  final BoardRepository boards;
  final VoiceController? voice;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameViewModel(config: config, boards: boards),
      child: _GameLoader(voice: voice),
    );
  }
}

/// Starts the game once and shows [_PhaseView] after it loads.
class _GameLoader extends StatefulWidget {
  const _GameLoader({required this.voice});

  final VoiceController? voice;

  @override
  State<_GameLoader> createState() => _GameLoaderState();
}

class _GameLoaderState extends State<_GameLoader> {
  Future<void>? _loading;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _loading = context.read<GameViewModel>().start();
    _loading!.ignore();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameViewModel>(
      builder: (context, vm, _) => switch (vm.phase) {
        GameSetup() => _Loading(
          loading: _loading!,
          onRetry: () => setState(_load),
        ),
        Picking(:final player) => GameBoardScreen(
          categories: [
            for (final (column, category) in vm.config.categories.indexed)
              (
                name: category.name,
                tiles: [
                  for (final (row, value) in vm.config.values.indexed)
                    (
                      value: value,
                      played: vm.isPlayed((column: column, row: row)),
                    ),
                ],
              ),
          ],
          players: [
            for (final p in vm.players) (name: p.name, score: p.score),
          ],
          currentPlayer: player,
          onTilePressed: (column, row) =>
              vm.pickTile((column: column, row: row)),
        ),
        Answering() && final a => QuestionScreen(
          key: ValueKey(a.tile),
          category: a.question.category,
          value: a.value,
          secondsLeft: vm.secondsLeft,
          totalSeconds: vm.questionTime.inSeconds,
          score: vm.players[a.player].score,
          question: a.question.text,
          answers: a.question.options,
          hidden: a.hidden,
          voice: widget.voice,
          onAnswer: vm.answer,
          onFiftyFifty: vm.players[a.player].hasFiftyFifty
              ? vm.useFiftyFifty
              : null,
          onSkip: vm.players[a.player].hasSkip ? vm.skip : null,
        ),
        GameFinished() => ResultsScreen(
          players: [
            for (final p in vm.players) (name: p.name, score: p.score),
          ],
          review: [
            for (final a in vm.answers)
              (
                question: a.question,
                chosen: a.chosen,
                correct: a.correct,
                timeTakenMs: a.timeTakenMs,
              ),
          ],
        ),
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.loading, required this.onRetry});

  final Future<void> loading;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Game')),
      body: Center(
        child: FutureBuilder(
          future: loading,
          builder: (context, snapshot) => snapshot.hasError
              ? Column(
                  mainAxisSize: .min,
                  children: [
                    Text(
                      "Couldn't load the questions.",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton(
                      onPressed: onRetry,
                      child: const Text('Try again'),
                    ),
                  ],
                )
              : const CircularProgressIndicator(),
        ),
      ),
    );
  }
}
