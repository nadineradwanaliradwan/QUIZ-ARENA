import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

enum VoiceStatus { idle, speaking, listening }

/// A voice failure with a message to show the player.
class VoiceException implements Exception {
  const VoiceException(this.message);

  static const denied = VoiceException(
    'Microphone access is off. Allow it for this app in your phone\'s '
    'Settings to answer by voice.',
  );
  static const unavailable = VoiceException(
    "Speech recognition isn't available on this device.",
  );
  static const ttsUnavailable = VoiceException(
    "Reading aloud isn't available on this device.",
  );

  final String message;

  @override
  String toString() => message;
}

/// Speaks text aloud and listens for one spoken phrase.
class VoiceController extends ChangeNotifier {
  VoiceController({FlutterTts? tts, SpeechToText? stt})
    : _tts = tts ?? FlutterTts(),
      _stt = stt ?? SpeechToText();

  final FlutterTts _tts;
  final SpeechToText _stt;
  var _ttsReady = false;
  Completer<List<String>>? _hearing;

  /// Whether the current listen has reported that it is listening.
  var _sessionStarted = false;

  /// Latest non-empty phrases of the current listen.
  List<String> _latest = const [];

  /// Ends the current listen once no new words have arrived for a while.
  Timer? _settle;

  VoiceStatus get status => _status;
  var _status = VoiceStatus.idle;

  /// Counts calls to [speak] and [hear]; changes whenever someone new uses voice.
  int get activity => _activity;
  var _activity = 0;

  /// Reads [text] aloud and completes when it has been spoken.
  Future<void> speak(String text) async {
    _activity++;
    await _stopListening();
    _setStatus(VoiceStatus.speaking);
    try {
      if (!_ttsReady) {
        await _tts.awaitSpeakCompletion(true);
        await _tts.setLanguage('en-US');
        _ttsReady = true;
      }
      await _tts.speak(text);
    } on PlatformException {
      throw VoiceException.ttsUnavailable;
    } finally {
      if (_status == VoiceStatus.speaking) _setStatus(VoiceStatus.idle);
    }
  }

  /// Phrases heard in one utterance, best first; empty if nothing was understood.
  Future<List<String>> hear({
    Duration listenFor = const Duration(seconds: 8),
  }) async {
    _activity++;
    if (_status == VoiceStatus.speaking) await _tts.stop();
    await _stopListening();
    final Completer<List<String>> hearing;
    try {
      if (!_stt.isAvailable &&
          !await _stt.initialize(
            onError: _onError,
            onStatus: _onStatus,
            finalTimeout: const Duration(milliseconds: 500),
          )) {
        throw await _stt.hasPermission
            ? VoiceException.unavailable
            : VoiceException.denied;
      }
      hearing = _hearing = Completer<List<String>>();
      _sessionStarted = false;
      _latest = const [];
      _setStatus(VoiceStatus.listening);
      await _stt.listen(
        onResult: _onResult,
        listenOptions: SpeechListenOptions(
          listenFor: listenFor,
          localeId: 'en_US',
          partialResults: true,
          cancelOnError: true,
        ),
      );
    } on PlatformException {
      _hearing = null;
      _setStatus(VoiceStatus.idle);
      throw VoiceException.unavailable;
    }
    final phrases = await hearing.future.timeout(
      listenFor + const Duration(seconds: 5),
      onTimeout: () async {
        await _stopListening();
        return const [];
      },
    );
    debugPrint('voice heard: $phrases');
    return phrases;
  }

  /// Stops speaking and listening.
  Future<void> stop() async {
    await _tts.stop();
    await _stopListening();
    _setStatus(VoiceStatus.idle);
  }

  Future<void> _stopListening() async {
    if (_hearing == null) return;
    await _stt.cancel();
    _finish(const []);
  }

  void _onResult(SpeechRecognitionResult result) {
    if (!_sessionStarted || _hearing == null) return;
    final phrases = [
      for (final a in result.alternates)
        if (a.recognizedWords.trim().isNotEmpty) a.recognizedWords,
    ];
    if (phrases.isEmpty) return;
    _latest = phrases;
    if (result.finalResult) return _finish(phrases);
    _settle?.cancel();
    _settle = Timer(const Duration(seconds: 1), () async {
      await _stt.cancel();
      _finish(_latest);
    });
  }

  void _onStatus(String status) {
    if (status == SpeechToText.listeningStatus) _sessionStarted = true;
    if (status == SpeechToText.doneStatus && _sessionStarted) {
      _finish(_latest);
    }
  }

  void _onError(SpeechRecognitionError error) {
    if (!_sessionStarted) return;
    final hearing = _hearing;
    if (error.errorMsg == 'error_permission' && hearing != null) {
      _hearing = null;
      _setStatus(VoiceStatus.idle);
      hearing.completeError(VoiceException.denied);
    } else {
      _finish(_latest);
    }
  }

  void _finish(List<String> phrases) {
    final hearing = _hearing;
    if (hearing == null) return;
    _hearing = null;
    _settle?.cancel();
    _settle = null;
    _setStatus(VoiceStatus.idle);
    hearing.complete([
      for (final p in phrases)
        if (p.trim().isNotEmpty) p,
    ]);
  }

  void _setStatus(VoiceStatus status) {
    if (_status == status) return;
    _status = status;
    notifyListeners();
  }
}

/// The text read aloud for a question and its lettered options.
String questionSpeech(String question, List<String> answers) => [
  question,
  for (final (i, a) in answers.indexed) '${'ABCD'[i]}: $a.',
].join(' ');
