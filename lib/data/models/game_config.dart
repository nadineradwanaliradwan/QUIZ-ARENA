import 'category.dart';

/// Everything the board needs to start a game. Built by Game Setup when the
/// player taps Start, then handed to the board screen as route arguments.
class GameConfig {
  const GameConfig({
    required this.categories,
    required this.rows,
    required this.playerNames,
  });

  /// Board columns, left to right, in the order they were picked (1–5).
  final List<Category> categories;

  /// Questions per column: 3, 4 or 5. Row 1 is worth 100, row 5 is 500.
  final int rows;

  /// Turn order, 1–4 names.
  final List<String> playerNames;

  /// Tile values from top to bottom, e.g. [100, 200, 300] for 3 rows.
  List<int> get values => [for (var r = 1; r <= rows; r++) r * 100];

  int get questionCount => categories.length * rows;

  @override
  String toString() =>
      'GameConfig(${categories.map((c) => c.name).join(', ')}; '
          '$rows rows; players: ${playerNames.join(', ')})';
}