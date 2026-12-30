import 'package:flutter_tts/flutter_tts.dart';
import '../models/practice_models.dart';

class SpeechService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  Future<void> _ensureReady(SpeechAccent accent) async {
    if (!_initialized) {
      try {
        await _tts.setVolume(1.0);
        await _tts.setPitch(1.0);
        await _tts.awaitSpeakCompletion(true);
      } catch (_) {
        // Ignore on platforms where TTS is unavailable (e.g., widget tests).
      }
      _initialized = true;
    }
    try {
      await _tts.setLanguage(accent.locale);
    } catch (_) {}
  }

  Future<bool> speakWord(
    String text, {
    required SpeechAccent accent,
    required double rate,
    bool slow = false,
  }) async {
    await _ensureReady(accent);
    try {
      await _tts.stop();
      final effectiveRate = slow ? (rate * 0.62).clamp(0.2, 0.45) : rate;
      await _tts.setSpeechRate(effectiveRate);
      final result = await _tts.speak(text);
      return result == 1 || result == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  void dispose() {
    stop();
  }
}
