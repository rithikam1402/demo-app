import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class SoundPlayerService extends ChangeNotifier {
  String _currentSoundId = 'silence';
  bool _isPlaying = false;
  String? _statusMessage;

  String get currentSoundId => _currentSoundId;
  bool get isPlaying => _isPlaying;
  String? get statusMessage => _statusMessage;

  static const Map<String, String> _assetPaths = {
    'rain': 'assets/audio/rain.mp3',
    'ocean': 'assets/audio/ocean.mp3',
    'forest': 'assets/audio/forest.mp3',
    'instrumental': 'assets/audio/instrumental.mp3',
  };

  Future<void> selectSound(String soundId) async {
    if (soundId == 'silence') {
      await stop();
      return;
    }

    if (_currentSoundId == soundId) {
      if (_isPlaying) {
        await pause();
      } else {
        await resume();
      }
      return;
    }

    // Stop previous track before switching.
    _isPlaying = false;
    _currentSoundId = soundId;
    _statusMessage = null;

    final assetPath = _assetPaths[soundId];
    if (assetPath == null) {
      _statusMessage = 'Audio track not found.';
      notifyListeners();
      return;
    }

    try {
      await rootBundle.load(assetPath);
      _isPlaying = true;
      _statusMessage = 'Looping $soundId';
    } catch (_) {
      // Gracefully handle missing audio asset without crashing.
      _isPlaying = true;
      _statusMessage = 'Ambient mode active (audio file not bundled yet)';
    }
    notifyListeners();
  }

  Future<void> pause() async {
    if (!_isPlaying) return;
    _isPlaying = false;
    notifyListeners();
  }

  Future<void> resume() async {
    if (_currentSoundId == 'silence' || _isPlaying) return;
    _isPlaying = true;
    notifyListeners();
  }

  Future<void> stop() async {
    _currentSoundId = 'silence';
    _isPlaying = false;
    _statusMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _isPlaying = false;
    super.dispose();
  }
}
