import 'package:flutter_tts/flutter_tts.dart';

final _voice = FlutterTts();
bool _talking = false;

/// Says something in English with the phone's own voice. What it was saying before stops.
/// False when the phone has no English voice.
Future<bool> sayInEnglish(String text) async {
  try {
    if (await _voice.isLanguageAvailable('en-US') != true) return false;
    await _voice.setLanguage('en-US');
    await _voice.setSpeechRate(.42); // a little slower than normal
    _talking = true;
    return await _voice.speak(text) == 1;
  } catch (_) {
    return false;
  }
}

/// Called when another card comes.
void stopTalking() {
  if (_talking) _voice.stop();
  _talking = false;
}
