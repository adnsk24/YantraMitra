import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Wraps [speech_to_text] with Marathi + English support.
class SpeechService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _initialized = false;
  bool _isListening = false;

  bool get isListening => _isListening;
  bool get isAvailable => _initialized;

  /// Initialize once; returns true if speech recognition is available.
  Future<bool> initialize() async {
    if (_initialized) return true;
    _initialized = await _speech.initialize(
      onError: (e) => debugPrint('SpeechService error: ${e.errorMsg}'),
      onStatus: (status) => debugPrint('SpeechService status: $status'),
    );
    return _initialized;
  }

  /// Start listening in the given language ('en' → en_IN, 'mr' → mr_IN).
  Future<void> startListening({
    required String language,
    required void Function(String text, bool isFinal) onResult,
    VoidCallback? onDone,
  }) async {
    if (!_initialized) {
      final ok = await initialize();
      if (!ok) return;
    }

    final localeId = language == 'mr' ? 'mr_IN' : 'en_IN';
    _isListening = true;

    await _speech.listen(
      localeId: localeId,
      onResult: (result) {
        onResult(result.recognizedWords, result.finalResult);
        if (result.finalResult) {
          _isListening = false;
          onDone?.call();
        }
      },
      listenOptions: stt.SpeechListenOptions(
        listenMode: stt.ListenMode.dictation,
        cancelOnError: true,
        partialResults: true,
      ),
    );
  }

  /// Stop listening.
  Future<void> stopListening() async {
    _isListening = false;
    await _speech.stop();
  }

  /// Cancel listening without triggering final result.
  Future<void> cancel() async {
    _isListening = false;
    await _speech.cancel();
  }

  /// Available locales on device.
  Future<List<stt.LocaleName>> getLocales() async {
    if (!_initialized) await initialize();
    return _speech.locales();
  }
}
