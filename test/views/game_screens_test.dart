import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/views/game/board_screen.dart';
import 'package:quiz_arena/views/game/game_view_data.dart';
import 'package:quiz_arena/views/game/question_screen.dart';
import 'package:quiz_arena/views/game/results_screen.dart';

/// Renders the game screens across sizes and themes with real fonts, fails on
/// any overflow, and writes a PNG of each case to build/verification/screens.
void main() {
  final out = Directory('build/verification/screens');
  const shot = Key('shot');

  setUpAll(() async {
    out.createSync(recursive: true);
    File('${out.path}/COMMAND.txt').writeAsStringSync(
      'flutter test test/views/game_screens_test.dart '
      '--file-reporter json:build/verification/game_screens_tests.json\n',
    );
    await _loadSdkFonts();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    required Size size,
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: shot,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme ?? AppTheme.light,
          home: screen,
        ),
      ),
    );
  }

  Future<void> capture(WidgetTester tester, String name) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(shot),
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('${out.path}/$name.png')
          .writeAsBytes(png!.buffer.asUint8List());
    });
  }

  const sizes = [
    Size(360, 640),
    Size(640, 360),
    Size(800, 1280),
    Size(1280, 800),
  ];
  final themes = {'light': AppTheme.light, 'dark': AppTheme.dark};
  final boards = {
    for (final (c, r) in [(1, 3), (3, 4), (5, 5)]) '${c}x$r': _board(c, r),
  };
  final screens = <String, Widget>{
    for (final MapEntry(:key, :value) in boards.entries)
      'board_$key': GameBoardScreen(categories: value),
    'question': const QuestionScreen(),
    'results': const ResultsScreen(),
  };

  group('renders without overflow', () {
    for (final MapEntry(key: screen, value: widget) in screens.entries) {
      for (final MapEntry(key: themeName, value: theme) in themes.entries) {
        for (final size in sizes) {
          final name =
              '${screen}_${themeName}_${size.width.toInt()}x${size.height.toInt()}';
          testWidgets(name, (tester) async {
            await pump(tester, widget, size: size, theme: theme);
            await capture(tester, name);
          });
        }
      }
    }
  });

  group('Game Board', () {
    testWidgets('open tiles report their column and row; played tiles do not '
        'respond', (tester) async {
      final taps = <(int, int)>[];
      await pump(
        tester,
        GameBoardScreen(
          categories: const [
            (
              name: 'Science',
              tiles: [
                (value: 100, played: true),
                (value: 200, played: false),
                (value: 300, played: false),
              ],
            ),
            (
              name: 'History',
              tiles: [
                (value: 100, played: false),
                (value: 200, played: false),
                (value: 300, played: true),
              ],
            ),
          ],
          onTilePressed: (column, row) => taps.add((column, row)),
        ),
        size: const Size(360, 640),
      );

      Finder tile(String category, int value) {
        final x = tester.getCenter(find.text(category)).dx;
        return find
            .text('$value')
            .evaluate()
            .map((e) => find.byWidget(e.widget))
            .firstWhere((f) => (tester.getCenter(f).dx - x).abs() < 1);
      }

      await tester.tap(tile('Science', 100));
      await tester.tap(tile('History', 300));
      expect(taps, isEmpty);

      await tester.tap(tile('Science', 300));
      await tester.tap(tile('History', 100));
      expect(taps, [(0, 2), (1, 0)]);
    });

    testWidgets('shows whose turn it is', (tester) async {
      await pump(
        tester,
        const GameBoardScreen(
          players: [(name: 'Ali', score: 0), (name: 'Mona', score: 300)],
          currentPlayer: 1,
        ),
        size: const Size(360, 640),
      );
      expect(find.text('Your turn: Mona'), findsOneWidget);
    });
  });

  testWidgets('Question answers are one column on a phone and a 2×2 grid '
      'after rotating', (tester) async {
    const answers = ['Mercury', 'Venus', 'Earth', 'Mars'];
    await pump(
      tester,
      const QuestionScreen(answers: answers),
      size: const Size(360, 640),
    );
    Set<double> xs() => {
      for (final a in answers) tester.getTopLeft(find.text(a)).dx,
    };
    Set<double> ys() => {
      for (final a in answers) tester.getTopLeft(find.text(a)).dy,
    };
    expect(xs(), hasLength(1));
    expect(ys(), hasLength(4));

    tester.view.physicalSize = const Size(640, 360);
    await tester.pumpAndSettle();
    expect(xs(), hasLength(2));
    expect(ys(), hasLength(2));
  });

  testWidgets('Results lists the highest score first', (tester) async {
    await pump(
      tester,
      const ResultsScreen(
        players: [
          (name: 'Ali', score: 300),
          (name: 'Mona', score: 900),
          (name: 'Omar', score: 500),
        ],
      ),
      size: const Size(360, 640),
    );
    double y(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(y('Mona'), lessThan(y('Omar')));
    expect(y('Omar'), lessThan(y('Ali')));
    expect(find.text('Mona wins!'), findsOneWidget);
  });
}

List<BoardCategory> _board(int columns, int rows) => [
  for (var c = 0; c < columns; c++)
    (
      name: [
        'Science',
        'Entertainment: Video Games',
        'History',
        'Art',
        'Sports',
      ][c],
      tiles: [
        for (var r = 0; r < rows; r++) (value: (r + 1) * 100, played: r == 1),
      ],
    ),
];

Future<void> _loadSdkFonts() async {
  final exe = Platform.resolvedExecutable;
  final cache = exe.indexOf(RegExp(r'[\\/]bin[\\/]cache[\\/]'));
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      (cache >= 0
          ? exe.substring(0, cache)
          : throw StateError('Set FLUTTER_ROOT to load the SDK fonts'));
  final dir = '$root/bin/cache/artifacts/material_fonts';
  Future<ByteData> font(String file) async =>
      ByteData.sublistView(await File('$dir/$file').readAsBytes());
  await (FontLoader('Roboto')
        ..addFont(font('roboto-regular.ttf'))
        ..addFont(font('roboto-medium.ttf'))
        ..addFont(font('roboto-bold.ttf')))
      .load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(font('materialicons-regular.otf'))).load();
}
