import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:quiz_arena/core/theme/app_theme.dart';
import 'package:quiz_arena/core/voice/voice_controller.dart';
import 'package:quiz_arena/views/game/question_screen.dart';
import 'package:quiz_arena/views/home/home_screen.dart';

/// Real text-to-speech on the device; only what the recognizer hears is scripted.
class ScriptedVoice extends VoiceController {
  ScriptedVoice(this.replies);

  /// Each entry is the phrases one `hear()` returns, or a VoiceException.
  final List<Object> replies;
  final spoken = <String>[];

  @override
  Future<void> speak(String text) {
    spoken.add(text);
    debugPrint('E2E spoke: $text');
    return super.speak(text);
  }

  @override
  Future<List<String>> hear({
    Duration listenFor = const Duration(seconds: 8),
  }) async {
    final reply = replies.removeAt(0);
    debugPrint('E2E heard: $reply');
    if (reply is VoiceException) throw reply;
    return reply as List<String>;
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const question = 'Which planet is closest to the Sun?';
  const answers = ['Venus', 'Mercury', 'Earth', 'Neptune'];

  Future<void> waitFor(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 600 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();
    }
    expect(done(), isTrue, reason: 'timed out after 60 s');
  }

  Future<List<int>> play(WidgetTester tester, ScriptedVoice voice) async {
    final picked = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: QuestionScreen(
          question: question,
          answers: answers,
          voice: voice,
          onAnswer: picked.add,
        ),
      ),
    );
    return picked;
  }

  testWidgets('reads the question aloud and takes "option b" by voice', (
    tester,
  ) async {
    final voice = ScriptedVoice([
      ['option b'],
    ]);
    final picked = await play(tester, voice);
    await waitFor(tester, () => voice.spoken.length >= 2);

    expect(picked, [1]);
    expect(voice.spoken.first, questionSpeech(question, answers));
    expect(voice.spoken[1], 'B, Mercury');
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('takes the answer text from a sentence', (tester) async {
    final voice = ScriptedVoice([
      ['I think it is Neptune'],
    ]);
    final picked = await play(tester, voice);
    await waitFor(tester, () => picked.isNotEmpty);

    expect(picked, [3]);
  });

  testWidgets('asks again once when it did not understand', (tester) async {
    final voice = ScriptedVoice([
      ['hmm'],
      ['letter c'],
    ]);
    final picked = await play(tester, voice);
    await waitFor(tester, () => picked.isNotEmpty);

    expect(picked, [2]);
    expect(
      voice.spoken,
      contains("Didn't catch that. Say A, B, C or D, or the answer."),
    );
  });

  testWidgets('says and shows why when the microphone is denied', (
    tester,
  ) async {
    final voice = ScriptedVoice([VoiceException.denied]);
    await play(tester, voice);
    await waitFor(
      tester,
      () => find.text(VoiceException.denied.message).evaluate().isNotEmpty,
    );

    expect(voice.spoken, contains(VoiceException.denied.message));
  });

  testWidgets('Home mic switches tab by voice', (tester) async {
    final voice = ScriptedVoice([
      ['profile'],
    ]);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: HomeScreen(voice: voice),
      ),
    );
    await tester.tap(find.byTooltip('Voice command'));
    await waitFor(
      tester,
      () => find
          .descendant(of: find.byType(AppBar), matching: find.text('Profile'))
          .evaluate()
          .isNotEmpty,
    );
  });

  testWidgets('the real recognizer starts listening and ends cleanly', (
    tester,
  ) async {
    final voice = VoiceController();
    List<String>? heard;
    Object? error;
    unawaited(() async {
      try {
        heard = await voice.hear(listenFor: const Duration(seconds: 4));
      } catch (e) {
        error = e;
      }
    }());
    await waitFor(tester, () => heard != null || error != null);
    debugPrint('E2E real recognizer: heard=$heard error=$error');

    expect(error, isNull);
    expect(voice.status, VoiceStatus.idle);
  });
}
