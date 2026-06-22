import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  static final FlutterTts _tts = FlutterTts();

  static Future speak(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }
}