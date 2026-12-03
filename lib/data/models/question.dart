import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart' show listEquals;

enum Difficulty { easy, medium, hard }

/// One multiple-choice question. Built from the API with encode=base64.
class Question {
  final String id;            // stable id, used for "no repeats" (#20)
  final String category;
  final Difficulty difficulty;
  final String text;
  final String correctAnswer;
  final List<String> options; // 4 answers, shuffled ONCE, order never changes

  const Question({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.text,
    required this.correctAnswer,
    required this.options,
  });

  int get correctIndex => options.indexOf(correctAnswer);
  List<String> get incorrectAnswers =>
      options.where((o) => o != correctAnswer).toList();
  bool isCorrect(String answer) => answer == correctAnswer;
  int get points => switch (difficulty) {
    Difficulty.easy => 100,
    Difficulty.medium => 200,
    Difficulty.hard => 300,
  };

  static String _decode(Object? value) =>
      utf8.decode(base64.decode(value as String));

  static bool isMultiple(Map<String, dynamic> json) =>
      _decode(json['type']) == 'multiple';

  /// [random] lets tests make the shuffle predictable.
  factory Question.fromApiJson(Map<String, dynamic> json, {Random? random}) {
    if (!isMultiple(json)) {
      throw const FormatException('Only multiple-choice questions are supported');
    }
    final text = _decode(json['question']);
    final correct = _decode(json['correct_answer']);
    final incorrect =
    (json['incorrect_answers'] as List).map(_decode).toList();
    if (incorrect.length != 3) {
      throw const FormatException('Expected exactly 3 incorrect answers');
    }
    final category = _decode(json['category']);
    final options = [correct, ...incorrect]..shuffle(random);

    return Question(
      id: makeId(category, text),
      category: category,
      difficulty: Difficulty.values.byName(_decode(json['difficulty'])),
      text: text,
      correctAnswer: correct,
      options: List.unmodifiable(options),
    );
  }

  /// Parses the whole api.php response and skips true/false questions.
  static List<Question> listFromApiResponse(Map<String, dynamic> body,
      {Random? random}) =>
      (body['results'] as List)
          .cast<Map<String, dynamic>>()
          .where(isMultiple)
          .map((j) => Question.fromApiJson(j, random: random))
          .toList();

  static String makeId(String category, String text) =>
      base64Url.encode(utf8.encode('$category|$text'));

  // SQLite / Firestore
  Map<String, dynamic> toMap() => {
    'id': id,
    'category': category,
    'difficulty': difficulty.name,
    'question': text,
    'correct_answer': correctAnswer,
    'options': jsonEncode(options), // stored as a JSON string
  };

  factory Question.fromMap(Map<String, dynamic> m) => Question(
    id: m['id'] as String,
    category: m['category'] as String,
    difficulty: Difficulty.values.byName(m['difficulty'] as String),
    text: m['question'] as String,
    correctAnswer: m['correct_answer'] as String,
    options: List.unmodifiable(
        (jsonDecode(m['options'] as String) as List).cast<String>()),
  );

  @override
  bool operator ==(Object other) =>
      other is Question &&
          other.id == id &&
          other.category == category &&
          other.difficulty == difficulty &&
          other.text == text &&
          other.correctAnswer == correctAnswer &&
          listEquals(other.options, options);

  @override
  int get hashCode =>
      Object.hash(id, category, difficulty, text, correctAnswer, Object.hashAll(options));
}