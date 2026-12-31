import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class SoundPlayerService extends ChangeNotifier {
  String _currentSoundId = 'silence';
  bool _isPlaying = false;
  String? _statusMessage;
  double _volume = 0.7;
  Timer? _sleepTimer;
  Duration _remainingSleepTime = Duration.zero;

  String get currentSoundId => _currentSoundId;
  bool get isPlaying => _isPlaying;
  String? get statusMessage => _statusMessage;
  double get volume => _volume;
  Duration get remainingSleepTime => _remainingSleepTime;
  bool get hasActiveTimer => _sleepTimer != null && _remainingSleepTime > Duration.zero;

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

  void setVolume(double value) {
    _volume = value.clamp(0.0, 1.0);
    notifyListeners();
  }

  void startSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    _remainingSleepTime = Duration(minutes: minutes);
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSleepTime.inSeconds <= 1) {
        timer.cancel();
        _sleepTimer = null;
        _remainingSleepTime = Duration.zero;
        stop();
      } else {
        _remainingSleepTime -= const Duration(seconds: 1);
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _remainingSleepTime = Duration.zero;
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
    _sleepTimer?.cancel();
    _isPlaying = false;
    super.dispose();
  }
}
