import 'package:flutter/material.dart';

/// The only place in `lib/` where colours are written out. Widgets read
/// colours from `Theme.of(context).colorScheme` or [QuizColors], text styles
/// from `Theme.of(context).textTheme`, and spacing from [AppSpacing].
abstract final class AppTheme {
  /// Deep teal seed: Material 3 builds the whole light/dark scheme from it.
  static const _seed = Color(0xFF0F766E);

  static final light = _build(Brightness.light, QuizColors.light);
  static final dark = _build(Brightness.dark, QuizColors.dark);

  static ThemeData _build(Brightness brightness, QuizColors quiz) => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
    extensions: [quiz],
  );
}

/// Spacing scale. Use these instead of raw numbers in paddings and gaps.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

/// Game colours that Material's [ColorScheme] has no slot for.
/// Read with `context.quizColors`.
@immutable
class QuizColors extends ThemeExtension<QuizColors> {
  const QuizColors({
    required this.answers,
    required this.onAnswers,
    required this.tile,
    required this.onTile,
    required this.tilePlayed,
    required this.onTilePlayed,
  });

  /// Background of answer buttons A, B, C, D (index 0–3). Always 4 entries.
  final List<Color> answers;

  /// Text/icon colour on each answer button.
  final List<Color> onAnswers;

  /// Board tile that can still be picked, and its value text.
  final Color tile;
  final Color onTile;

  /// Board tile that was already played.
  final Color tilePlayed;
  final Color onTilePlayed;

  // Coral, teal, amber, plum.
  static const light = QuizColors(
    answers: [
      Color(0xFFD9481F),
      Color(0xFF138A80),
      Color(0xFFF2A541),
      Color(0xFF7B4B94),
    ],
    onAnswers: [
      Color(0xFFFFFFFF),
      Color(0xFFFFFFFF),
      Color(0xFF2B1A00),
      Color(0xFFFFFFFF),
    ],
    tile: Color(0xFF134E4A),
    onTile: Color(0xFFFFE8D6),
    tilePlayed: Color(0xFFD5DEDC),
    onTilePlayed: Color(0xFF6B7B78),
  );

  static const dark = QuizColors(
    answers: [
      Color(0xFFFF8A65),
      Color(0xFF4DB6AC),
      Color(0xFFFFC870),
      Color(0xFFB98AD1),
    ],
    onAnswers: [
      Color(0xFF3A0E00),
      Color(0xFF00201D),
      Color(0xFF2B1A00),
      Color(0xFF2A0F38),
    ],
    tile: Color(0xFF1E6B64),
    onTile: Color(0xFFFFE8D6),
    tilePlayed: Color(0xFF2A3331),
    onTilePlayed: Color(0xFF7E8B88),
  );

  @override
  QuizColors copyWith({
    List<Color>? answers,
    List<Color>? onAnswers,
    Color? tile,
    Color? onTile,
    Color? tilePlayed,
    Color? onTilePlayed,
  }) => QuizColors(
    answers: answers ?? this.answers,
    onAnswers: onAnswers ?? this.onAnswers,
    tile: tile ?? this.tile,
    onTile: onTile ?? this.onTile,
    tilePlayed: tilePlayed ?? this.tilePlayed,
    onTilePlayed: onTilePlayed ?? this.onTilePlayed,
  );

  @override
  QuizColors lerp(QuizColors? other, double t) {
    if (other == null) return this;
    List<Color> list(List<Color> a, List<Color> b) => [
      for (var i = 0; i < 4; i++) Color.lerp(a[i], b[i], t)!,
    ];
    return QuizColors(
      answers: list(answers, other.answers),
      onAnswers: list(onAnswers, other.onAnswers),
      tile: Color.lerp(tile, other.tile, t)!,
      onTile: Color.lerp(onTile, other.onTile, t)!,
      tilePlayed: Color.lerp(tilePlayed, other.tilePlayed, t)!,
      onTilePlayed: Color.lerp(onTilePlayed, other.onTilePlayed, t)!,
    );
  }
}

extension QuizColorsContext on BuildContext {
  QuizColors get quizColors => Theme.of(this).extension<QuizColors>()!;
}
