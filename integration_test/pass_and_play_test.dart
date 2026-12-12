import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:quiz_arena/core/theme/theme_controller.dart';
import 'package:quiz_arena/core/voice/voice_controller.dart';
import 'package:quiz_arena/data/fake/fake_board_repository.dart';
import 'package:quiz_arena/main.dart';
import 'package:quiz_arena/viewmodels/game_view_model.dart';
import 'package:quiz_arena/views/game/question_screen.dart';
import 'package:quiz_arena/views/setup/game_setup_screen.dart';

/// Plays a 2 × 3 pass-and-play game from Game Setup to Results through the
/// real app. Ann always answers right, Bob always wrong. Prints each turn and
/// a final `E2E report:` JSON line.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a pass-and-play game runs from setup to results', (
    tester,
  ) async {
    await tester.pumpWidget(
      MyApp(
        themeController: await ThemeController.load(),
        voice: VoiceController(),
        boards: FakeBoardRepository(),
      ),
    );
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed(GameSetupScreen.routeName);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'General Knowledge'));
    await tester.tap(find.widgetWithText(FilterChip, 'Film'));
    await tester.tap(find.text('3 rows'));
    await tester.enterText(find.widgetWithText(TextField, 'Player 1'), 'Ann');
    await tester.enterText(find.widgetWithText(TextField, 'Player 2'), 'Bob');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Start game'));
    await tester.tap(find.text('Start game'));
    await tester.pumpAndSettle();

    final turns = <Map<String, Object?>>[];
    final names = ['Ann', 'Bob'];
    for (var column = 0; column < 2; column++) {
      for (var row = 0; row < 3; row++) {
        final player = names[turns.length % 2];
        expect(find.text('Your turn: $player'), findsOneWidget);

        await tester.tap(
          find.widgetWithText(InkWell, '${(row + 1) * 100}').at(column),
        );
        await tester.pumpAndSettle();
        expect(find.byType(QuestionScreen), findsOneWidget);

        final vm = Provider.of<GameViewModel>(
          tester.element(find.byType(QuestionScreen)),
          listen: false,
        );
        final question = (vm.phase as Answering).question;
        final choice = player == 'Ann'
            ? question.correctAnswer
            : question.incorrectAnswers.first;
        await tester.tap(find.text(choice));
        await tester.pumpAndSettle();

        turns.add({
          'player': player,
          'tile': {'column': column, 'row': row},
          'question': question.text,
          'chosen': choice,
          'points': vm.answers.last.points,
          'scores': [for (final p in vm.players) p.score],
        });
        debugPrint('E2E turn ${turns.length}: ${jsonEncode(turns.last)}');
      }
    }

    expect(find.text('Ann wins!'), findsOneWidget);
    final scores = turns.last['scores']! as List<int>;
    expect(scores[0], greaterThan(0));
    expect(scores[1], -600);
    for (final s in scores) {
      expect(find.text('$s'), findsWidgets);
    }

    debugPrint(
      'E2E report: ${jsonEncode({
        'turns': turns,
        'finalScores': {'Ann': scores[0], 'Bob': scores[1]},
      })}',
    );
  });
}
