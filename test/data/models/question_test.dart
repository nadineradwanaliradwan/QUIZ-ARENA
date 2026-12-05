import 'dart:convert';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_arena/data/models/question.dart'; // match your pubspec name

String b64(String s) => base64.encode(utf8.encode(s));

Map<String, dynamic> apiQuestion({
  String type = 'multiple',
  String question = 'Who wrote "Les Misérables" & \'Notre-Dame\'?',
  String correct = 'Victor Hugo',
  List<String> incorrect = const ['Émile Zola', 'Molière', 'Alexandre Dumas'],
}) =>
    {
      'type': b64(type),
      'difficulty': b64('medium'),
      'category': b64('Entertainment: Books'),
      'question': b64(question),
      'correct_answer': b64(correct),
      'incorrect_answers': incorrect.map(b64).toList(),
    };

void main() {
  group('Question.fromApiJson', () {
    test('decodes base64 into readable text with special characters', () {
      final q = Question.fromApiJson(apiQuestion());
      expect(q.text, 'Who wrote "Les Misérables" & \'Notre-Dame\'?');
      expect(q.correctAnswer, 'Victor Hugo');
      expect(q.options, containsAll(['Émile Zola', 'Molière']));
      expect(q.category, 'Entertainment: Books');
      expect(q.difficulty, Difficulty.medium);
    });

    test('has 4 unique options including the correct one', () {
      final q = Question.fromApiJson(apiQuestion());
      expect(q.options.length, 4);
      expect(q.options.toSet().length, 4);
      expect(q.options[q.correctIndex], q.correctAnswer);
      expect(q.incorrectAnswers.length, 3);
    });

    test('shuffle is repeatable with the same seed', () {
      final a = Question.fromApiJson(apiQuestion(), random: Random(1));
      final b = Question.fromApiJson(apiQuestion(), random: Random(1));
      expect(a.options, b.options);
    });

    test('rejects true/false questions', () {
      expect(
            () => Question.fromApiJson(apiQuestion(
            type: 'boolean', correct: 'True', incorrect: ['False'])),
        throwsFormatException,
      );
    });
  });

  test('listFromApiResponse skips non-multiple questions', () {
    final body = {
      'response_code': 0,
      'results': [
        apiQuestion(),
        apiQuestion(type: 'boolean', correct: 'True', incorrect: ['False']),
      ],
    };
    expect(Question.listFromApiResponse(body).length, 1);
  });

  test('toMap / fromMap round-trip keeps everything, including option order', () {
    final q = Question.fromApiJson(apiQuestion());
    final back = Question.fromMap(q.toMap());
    expect(back, q);
    expect(back.options, q.options);
  });

  test('points depend on difficulty', () {
    expect(Question.fromApiJson(apiQuestion()).points, 200);
  });
}