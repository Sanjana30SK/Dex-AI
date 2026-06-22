import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class WindowsTTSService {
  static final FlutterTts _tts = FlutterTts();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;

    // final voices = await _tts.getVoices;

    // debugPrint("===== AVAILABLE VOICES =====");
    // for (final voice in voices) {
    //   debugPrint(voice.toString());
    // }

    _initialized = true;
  }

  static Future<void> speak(String text) async {
    await init();

    await _tts.setLanguage("en-IN");

    await _tts.setVoice({"name": "Microsoft Heera", "locale": "en-IN"});

    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);

    await _tts.stop();
    await _tts.speak(text);
  }

  static Future<void> stop() async {
    await _tts.stop();
  }
}
