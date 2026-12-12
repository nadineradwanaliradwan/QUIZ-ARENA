import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/data/fake/fake_board_repository.dart';
import 'package:quiz_arena/data/fake/fake_categories.dart';
import 'package:quiz_arena/data/models/game_config.dart';
import 'package:quiz_arena/views/game/game_screen.dart';
import 'package:quiz_arena/views/game/question_screen.dart';
import 'package:quiz_arena/views/setup/game_setup_screen.dart';

/// Rotating between phone portrait and landscape keeps the game and the
/// setup choices.
void main() {
  const portrait = Size(360, 640);

  void setSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
  }

  Future<void> pumpApp(WidgetTester tester, Widget home) async {
    setSize(tester, portrait);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.light, home: home));
    await tester.pump();
  }

  Future<void> tapTile(WidgetTester tester, int value, int column) async {
    await tester.tap(find.widgetWithText(InkWell, '$value').at(column));
    await tester.pump();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pump();
  }

  bool enabled(WidgetTester tester, String label) => tester
      .widget<ButtonStyleButton>(
        find.ancestor(
          of: find.text(label),
          matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
        ),
      )
      .enabled;

  testWidgets('rotating mid-question keeps the question, options, score '
      'and timer', (tester) async {
    await pumpApp(
      tester,
      GameScreen(
        config: GameConfig(
          categories: fakeCategories.take(2).toList(),
          rows: 3,
          playerNames: const ['Ann', 'Bob'],
        ),
        boards: FakeBoardRepository(),
      ),
    );

    await tapTile(tester, 100, 0); // Ann
    await tapText(tester, 'Right answer 1.1'); // 100 + 40
    await tapTile(tester, 100, 1); // Bob
    await tapText(tester, 'Wrong answer A 2.1'); // -100
    await tapTile(tester, 200, 0); // Ann
    await tapText(tester, '50/50');
    await tester.pump(const Duration(seconds: 5));

    const right = 'Right answer 1.2';
    const wrongs = ['Wrong answer A 1.2', 'Wrong answer B 1.2', 'Wrong answer C 1.2'];
    final shownWrong = wrongs.where((w) => find.text(w).evaluate().isNotEmpty);
    expect(shownWrong, hasLength(1));
    final kept = shownWrong.single;
    expect(find.text('15s'), findsOneWidget);
    expect(tester.getTopLeft(find.text(right)).dx, lessThan(180));

    setSize(tester, const Size(640, 360));
    await tester.pump();

    expect(tester.getTopLeft(find.text(right)).dx, greaterThan(320));
    expect(
      find.text('Placeholder question 1.2 about General Knowledge'),
      findsOneWidget,
    );
    expect(find.text(right), findsOneWidget);
    for (final w in wrongs) {
      expect(find.text(w), w == kept ? findsOneWidget : findsNothing);
    }
    expect(find.text('15s'), findsOneWidget);
    expect(find.text('Score: 140'), findsOneWidget);
    expect(enabled(tester, '50/50'), isFalse);
    expect(enabled(tester, 'Skip'), isTrue);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('12s'), findsOneWidget);

    await tapText(tester, right); // 200 + 48 + 50 streak
    setSize(tester, portrait);
    await tester.pump();

    expect(find.text('Your turn: Bob'), findsOneWidget);
    expect(find.text('438'), findsOneWidget);
    expect(find.text('-100'), findsOneWidget);
    await tapTile(tester, 200, 0);
    expect(find.byType(QuestionScreen), findsNothing);
  });

  testWidgets('rotating Game Setup keeps the picks, rows and names', (
    tester,
  ) async {
    await pumpApp(tester, const GameSetupScreen());

    await tester.tap(find.widgetWithText(FilterChip, 'General Knowledge'));
    await tester.tap(find.widgetWithText(FilterChip, 'Film'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('3 rows'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('3 rows'));
    final player1 = find.widgetWithText(TextField, 'Player 1');
    await tester.scrollUntilVisible(
      player1,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(player1, 'Ann');
    await tester.enterText(find.widgetWithText(TextField, 'Player 2'), 'Bob');
    await tester.pump();
    expect(find.byType(VerticalDivider), findsNothing);

    setSize(tester, const Size(800, 360));
    await tester.pump();

    expect(find.byType(VerticalDivider), findsOneWidget);
    expect(find.text('2 / 5 picked'), findsOneWidget);
    for (final name in ['General Knowledge', 'Film']) {
      expect(
        tester.widget<FilterChip>(find.widgetWithText(FilterChip, name)).selected,
        isTrue,
      );
    }
    await tester.scrollUntilVisible(
      find.text('6 questions'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('6 questions'), findsOneWidget);
    final ann = find.widgetWithText(TextField, 'Ann');
    await tester.scrollUntilVisible(
      ann,
      100,
      scrollable: find.byType(Scrollable).last,
    );
    expect(ann, findsOneWidget);
    expect(find.widgetWithText(TextField, 'Bob'), findsOneWidget);
  });
}
