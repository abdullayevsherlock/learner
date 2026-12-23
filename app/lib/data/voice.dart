import 'package:flutter_tts/flutter_tts.dart';

final _voice = FlutterTts();

/// Says an English word with the phone's own voice. False when the phone has no English voice.
Future<bool> sayInEnglish(String text) async {
  try {
    if (await _voice.isLanguageAvailable('en-US') != true) return false;
    await _voice.setLanguage('en-US');
    await _voice.setSpeechRate(.42); // a little slower than normal
    return await _voice.speak(text) == 1;
  } catch (_) {
    return false;
  }
}
