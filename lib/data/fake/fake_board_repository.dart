import '../models/game_config.dart';
import '../models/question.dart';
import '../repositories/board_repository.dart';

/// Placeholder questions until the API repository lands (#19).
class FakeBoardRepository implements BoardRepository {
  @override
  Future<List<List<Question>>> fetchBoard(GameConfig config) async => [
    for (final (column, category) in config.categories.indexed)
      [
        for (var row = 0; row < config.rows; row++)
          _question(category.name, column, row),
      ],
  ];

  static Question _question(String category, int column, int row) {
    final label = '${column + 1}.${row + 1}';
    final text = 'Placeholder question $label about $category';
    final correct = 'Right answer $label';
    return Question(
      id: Question.makeId(category, text),
      category: category,
      difficulty: switch (row) {
        < 2 => Difficulty.easy,
        < 4 => Difficulty.medium,
        _ => Difficulty.hard,
      },
      text: text,
      correctAnswer: correct,
      options: List.unmodifiable(
        ['Wrong answer A $label', 'Wrong answer B $label', 'Wrong answer C $label']
          ..insert((column + row) % 4, correct),
      ),
    );
  }
}
