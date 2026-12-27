import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'lang.dart';

/// Speaks phrases aloud. An interface so tests can record speech instead.
abstract class Speaker {
  /// True while audio is playing.
  ValueListenable<bool> get speaking;

  Future<bool> supports(AppLang lang);
  Future<void> speak(String text, AppLang lang, {required bool slow});
  Future<void> stop();
}

class TtsSpeaker implements Speaker {
  TtsSpeaker() {
    _tts.setStartHandler(() => _speaking.value = true);
    _tts.setCompletionHandler(_ended);
    _tts.setCancelHandler(_ended);
    _tts.setErrorHandler((_) => _ended());
  }

  final FlutterTts _tts = FlutterTts();
  final ValueNotifier<bool> _speaking = ValueNotifier(false);

  /// Only the newest request may speak; older ones give up at their next await.
  int _request = 0;

  void _ended() => _speaking.value = false;

  @override
  ValueListenable<bool> get speaking => _speaking;

  @override
  Future<bool> supports(AppLang lang) async {
    // Browsers load their voice list in the background, so allow a few tries.
    for (var attempt = 0; attempt < (kIsWeb ? 6 : 1); attempt++) {
      if (attempt > 0) await Future<void>.delayed(const Duration(milliseconds: 250));
      try {
        final tag = kIsWeb ? lang.locale.languageCode : lang.speechTag;
        if (await _tts.isLanguageAvailable(tag) == true) return true;
      } catch (_) {
        return false;
      }
    }
    return false;
  }

  @override
  Future<void> speak(String text, AppLang lang, {required bool slow}) async {
    final request = ++_request;
    try {
      await _halt();
      if (request != _request) return;
      // Browsers ignore a tag they have no voice for, so ask for any voice in the
      // language first, then prefer the regional one (Pakistani Urdu).
      if (kIsWeb) await _tts.setLanguage(lang.locale.languageCode);
      await _tts.setLanguage(lang.speechTag);
      // 1.0 is normal speed in browsers; 0.5 is normal on Android and iOS.
      const normal = kIsWeb ? 1.0 : 0.5;
      await _tts.setSpeechRate(slow ? normal * 0.65 : normal * 0.9);
      if (request != _request) return;
      await _tts.speak(text);
    } catch (e) {
      debugPrint('Speech failed: $e');
      _ended();
    }
  }

  @override
  Future<void> stop() async {
    _request++;
    try {
      await _halt();
    } catch (e) {
      debugPrint('Stopping speech failed: $e');
    }
  }

  /// The web plugin ignores a new speak() until the browser confirms that the
  /// previous one ended, so wait briefly for that.
  Future<void> _halt() async {
    await _tts.stop();
    for (var i = 0; i < 20 && _speaking.value; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }
}
