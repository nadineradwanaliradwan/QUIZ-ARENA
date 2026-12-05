import 'package:flutter/widgets.dart';

import '../data/models/category.dart';
import '../data/models/game_config.dart';

/// State of the Game Setup screen. The screen keeps one of these in its
/// State object, so the picks survive rotation, and rebuilds through a
/// ListenableBuilder (no provider needed).
class GameSetupViewModel extends ChangeNotifier {
  GameSetupViewModel({required this.categories}) {
    for (var i = 0; i < minPlayers; i++) {
      _players.add(TextEditingController());
    }
  }

  static const maxCategories = 5;
  static const rowOptions = [3, 4, 5];
  static const minPlayers = 2;
  static const maxPlayers = 4;

  /// Every category the player can choose from.
  final List<Category> categories;

  // A list, not a set, so the board columns keep the order they were picked.
  final List<Category> _selected = [];
  int _rows = 5;
  final List<TextEditingController> _players = [];

  List<Category> get selected => List.unmodifiable(_selected);
  int get rows => _rows;
  List<TextEditingController> get players => List.unmodifiable(_players);

  int get questionCount => _selected.length * _rows;
  bool isSelected(Category c) => _selected.contains(c);
  bool get canPickMore => _selected.length < maxCategories;
  bool get canAddPlayer => _players.length < maxPlayers;
  bool get canRemovePlayer => _players.length > minPlayers;

  /// Layout-only rule for now. The full checks are #21.
  bool get canStart => _selected.isNotEmpty;

  void toggleCategory(Category c) {
    if (_selected.contains(c)) {
      _selected.remove(c);
    } else if (canPickMore) {
      _selected.add(c);
    } else {
      return;
    }
    notifyListeners();
  }

  void setRows(int rows) {
    if (!rowOptions.contains(rows) || rows == _rows) return;
    _rows = rows;
    notifyListeners();
  }

  void addPlayer() {
    if (!canAddPlayer) return;
    _players.add(TextEditingController());
    notifyListeners();
  }

  void removePlayer(int index) {
    if (!canRemovePlayer) return;
    _players.removeAt(index).dispose();
    notifyListeners();
  }

  /// Empty name fields become "Player 1", "Player 2", and so on.
  GameConfig buildConfig() => GameConfig(
    categories: List.unmodifiable(_selected),
    rows: _rows,
    playerNames: List.unmodifiable([
      for (var i = 0; i < _players.length; i++)
        _players[i].text.trim().isEmpty
            ? 'Player ${i + 1}'
            : _players[i].text.trim(),
    ]),
  );

  @override
  void dispose() {
    for (final c in _players) {
      c.dispose();
    }
    super.dispose();
  }
}