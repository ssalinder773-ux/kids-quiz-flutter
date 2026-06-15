import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AudioManager {
  static final AudioManager shared = AudioManager._();
  AudioManager._();

  final AudioPlayer _bgPlayer = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  bool _bgPlaying = false;

  Future<void> init() async {
    await _tts.setLanguage('en-AU');
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.3);
    await _tts.setVolume(1.0);
    _bgPlayer.setReleaseMode(ReleaseMode.loop);
    _bgPlayer.setVolume(0.08);
  }

  Future<void> playBackground() async {
    if (_bgPlaying) return;
    _bgPlaying = true;
    await _bgPlayer.play(AssetSource('audio/background.m4a'));
  }

  Future<void> stopBackground() async {
    _bgPlaying = false;
    await _bgPlayer.stop();
  }

  Future<void> speak(String text) async {
    await _tts.stop();
    final cleaned = text
        .replaceAll(' - ', ' minus ')
        .replaceAll(' + ', ' plus ');
    await _tts.speak(cleaned);
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
  }

  void dispose() {
    _bgPlayer.dispose();
    _tts.stop();
  }
}
