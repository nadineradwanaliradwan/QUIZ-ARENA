import '../models/game_config.dart';
import '../models/question.dart';

/// Source of the questions for one game board.
abstract interface class BoardRepository {
  /// Questions as [column][row], matching the config's categories and rows.
  Future<List<List<Question>>> fetchBoard(GameConfig config);
}
