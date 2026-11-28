import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the player's light/dark choice and saves it so it survives restarts.
/// Create it with [load] before `runApp` so the first frame already has the
/// right theme.
class ThemeController extends ChangeNotifier {
  ThemeController._(this._mode);

  static const _key = 'theme_mode';

  /// Reads the saved choice; follows the system setting if none was saved.
  static Future<ThemeController> load() async {
    final saved = await SharedPreferencesAsync().getString(_key);
    return ThemeController._(
      ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system,
    );
  }

  ThemeMode _mode;
  ThemeMode get mode => _mode;

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await SharedPreferencesAsync().setString(_key, mode.name);
  }
}
