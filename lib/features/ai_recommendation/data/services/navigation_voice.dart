import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:rahhala_app/core/logging/app_logger.dart';
import 'package:rahhala_app/core/utils/bidi.dart';

/// Reads the instructions of the way aloud. A phone without a voice only
/// loses the sound.
class NavigationVoice {
  NavigationVoice({FlutterTts Function()? engine})
      : _createEngine = engine ?? FlutterTts.new;

  final FlutterTts Function() _createEngine;
  FlutterTts? _engine;

  /// Kept while the app runs, so that the next route starts the same way.
  bool isMuted = false;

  Future<void> speak(String text) async {
    if (isMuted || text.trim().isEmpty) return;
    await _guarded(() async {
      final engine = _engine ??= _createEngine();
      await engine.stop();
      // The instructions come from the server, which may use another language
      // than the app.
      await engine.setLanguage(
        textDirectionOf(text) == TextDirection.rtl ? 'ar' : 'en-US',
      );
      await engine.setSpeechRate(0.46);
      await engine.speak(text);
    });
  }

  Future<void> stop() => _guarded(() async => _engine?.stop());

  Future<void> _guarded(Future<void> Function() work) async {
    try {
      await work();
    } catch (error) {
      AppLogger.instance.w('The voice is not available', error: error);
    }
  }
}
