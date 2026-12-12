import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:quiz_arena/core/theme/theme_controller.dart';
import 'package:quiz_arena/core/voice/voice_controller.dart';
import 'package:quiz_arena/data/fake/fake_board_repository.dart';
import 'package:quiz_arena/main.dart';
import 'package:quiz_arena/views/setup/game_setup_screen.dart';

/// Rotates the device on Game Setup, mid-question and on the board, and
/// checks nothing resets. Prints an `E2E report:` JSON line with the screen
/// before and after each rotation.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('rotating the device keeps setup and the running game', (
    tester,
  ) async {
    addTearDown(() => SystemChrome.setPreferredOrientations([]));
    final rotations = <Map<String, Object?>>[];

    Future<void> waitFor(bool Function() done, String what) async {
      for (var i = 0; i < 100 && !done(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await tester.pump();
      }
      expect(done(), isTrue, reason: 'timed out waiting for $what');
    }

    Size viewSize() => tester.view.physicalSize / tester.view.devicePixelRatio;

    Future<void> rotate(DeviceOrientation to) async {
      final landscape = to == DeviceOrientation.landscapeLeft;
      await SystemChrome.setPreferredOrientations([to]);
      await waitFor(
        () => (viewSize().width > viewSize().height) == landscape,
        to.name,
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await tester.pump();
    }

    Future<void> tapText(String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pump();
      await tester.tap(find.text(text));
      await tester.pump();
    }

    int seconds() {
      final shown = tester.widget<Text>(
        find.textContaining(RegExp(r'^\d+s$')),
      );
      return int.parse(shown.data!.replaceAll('s', ''));
    }

    const options = [
      'Right answer 1.2',
      'Wrong answer A 1.2',
      'Wrong answer B 1.2',
      'Wrong answer C 1.2',
    ];
    Map<String, Object?> questionState() => {
      'viewSize': '${viewSize().width.round()}x${viewSize().height.round()}',
      'question': find
          .text('Placeholder question 1.2 about General Knowledge')
          .evaluate()
          .isNotEmpty,
      'options': [
        for (final o in options)
          if (find.text(o).evaluate().isNotEmpty) o,
      ],
      'score': find.text('Score: 140').evaluate().isNotEmpty ? 140 : null,
      'secondsLeft': seconds(),
    };

    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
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

    // Game Setup
    await tester.tap(find.widgetWithText(FilterChip, 'General Knowledge'));
    await tester.tap(find.widgetWithText(FilterChip, 'Film'));
    await tapText('3 rows');
    final player1 = find.widgetWithText(TextField, 'Player 1');
    await tester.ensureVisible(player1);
    await tester.enterText(player1, 'Ann');
    await tester.enterText(find.widgetWithText(TextField, 'Player 2'), 'Bob');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    await rotate(DeviceOrientation.landscapeLeft);
    final ann = find.widgetWithText(TextField, 'Ann');
    await tester.scrollUntilVisible(
      ann,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('2 / 5 picked'), findsOneWidget);
    expect(ann, findsOneWidget);
    expect(find.widgetWithText(TextField, 'Bob'), findsOneWidget);
    rotations.add({
      'screen': 'setup',
      'viewSize': '${viewSize().width.round()}x${viewSize().height.round()}',
      'picked': '2 / 5 picked',
      'names': ['Ann', 'Bob'],
    });

    await rotate(DeviceOrientation.portraitUp);
    await tapText('Start game');
    await tester.pumpAndSettle();

    // Mid-question
    await tester.tap(find.widgetWithText(InkWell, '100').at(0)); // Ann
    await tester.pump();
    await tapText('Right answer 1.1');
    await tester.tap(find.widgetWithText(InkWell, '100').at(1)); // Bob
    await tester.pump();
    await tapText('Wrong answer A 2.1');
    await tester.tap(find.widgetWithText(InkWell, '200').at(0)); // Ann
    await tester.pump();
    await tapText('50/50');
    await Future<void>.delayed(const Duration(seconds: 2));
    await tester.pump();

    final before = questionState();
    await rotate(DeviceOrientation.landscapeLeft);
    final after = questionState();
    rotations.add({'screen': 'question', 'before': before, 'after': after});
    debugPrint('E2E question rotation: ${jsonEncode(rotations.last)}');

    expect(after['question'], isTrue);
    expect(after['options'], before['options']);
    expect(after['options'], hasLength(2));
    expect(after['score'], 140);
    final secondsBefore = before['secondsLeft']! as int;
    final secondsAfter = after['secondsLeft']! as int;
    expect(secondsBefore, lessThan(20));
    expect(secondsAfter, lessThanOrEqualTo(secondsBefore));
    expect(secondsAfter, greaterThan(secondsBefore - 5));

    // Board
    await tapText('Right answer 1.2');
    await rotate(DeviceOrientation.portraitUp);
    expect(find.text('Your turn: Bob'), findsOneWidget);
    expect(find.text('-100'), findsOneWidget);
    rotations.add({
      'screen': 'board',
      'viewSize': '${viewSize().width.round()}x${viewSize().height.round()}',
      'turn': 'Bob',
    });

    debugPrint('E2E report: ${jsonEncode({'rotations': rotations})}');
  });
}
