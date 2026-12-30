import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Pušta unaprijed pripremljene hrvatske glasovne isječke u
/// assets/audio/00.wav .. 25.wav. Ako isječak ne može svirati,
/// vraća se na Androidov sustav za čitanje teksta (TTS, `hr-HR`).
class AudioService {
  AudioService._();

  static final AudioService instance = AudioService._();

  final AudioPlayer _player = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  /// Točno dok se zvuk reproducira (isječak ili pričuvni TTS).
  final ValueNotifier<bool> isPlaying = ValueNotifier<bool>(false);

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      await _player.setReleaseMode(ReleaseMode.stop);
      _player.onPlayerStateChanged.listen((state) {
        isPlaying.value = state == PlayerState.playing;
      });
    } catch (e) {
      debugPrint('AudioService: pogreška pri pokretanju reproduktora: $e');
    }
    try {
      await _tts.setLanguage('hr-HR');
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(true);
      final available = await _tts.isLanguageAvailable('hr-HR');
      debugPrint('AudioService: hr-HR dostupan=$available');
    } catch (e) {
      debugPrint('AudioService: pogreška pri pokretanju: $e');
    }
  }

  Future<void> speak({
    required int index,
    required String latin,
    required String word,
  }) async {
    final asset = 'audio/${index.toString().padLeft(2, '0')}.wav';
    try {
      await _player.stop();
      await _player.play(AssetSource(asset));
      return;
    } catch (e) {
      debugPrint('AudioService: isječak nije odsviran ($e), koristim TTS');
    }
    try {
      await _tts.stop();
      isPlaying.value = true;
      await _tts.speak('$latin, $word');
    } catch (e) {
      debugPrint('AudioService: pogreška izgovora: $e');
    } finally {
      isPlaying.value = false;
    }
  }
}
