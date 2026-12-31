import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/mindful_session.dart';

class MindfulSessionService {
  static const String _storageKey = 'colourcalm_mindful_sessions';

  DateTime? _activeStart;
  int _accumulatedSeconds = 0;

  void start() {
    _activeStart ??= DateTime.now();
  }

  void pause() {
    if (_activeStart == null) return;
    _accumulatedSeconds += DateTime.now().difference(_activeStart!).inSeconds;
    _activeStart = null;
  }

  void resume() {
    _activeStart ??= DateTime.now();
  }

  Future<void> finishSession(String artworkId) async {
    pause();
    final totalSeconds = _accumulatedSeconds;
    _accumulatedSeconds = 0;
    if (totalSeconds <= 0) return;

    final sessions = await loadSessions();
    sessions.add(
      MindfulSession(
        artworkId: artworkId,
        date: DateTime.now(),
        durationSeconds: totalSeconds,
      ),
    );

    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(sessions.map((s) => s.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  Future<List<MindfulSession>> loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final sessions = <MindfulSession>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final parsed = MindfulSession.fromJson(item);
          if (parsed != null) sessions.add(parsed);
        }
      }
      return sessions;
    } catch (_) {
      return [];
    }
  }

  Future<({int todayMinutes, int allTimeMinutes, int sessionCount})> getTotals() async {
    final sessions = await loadSessions();
    final now = DateTime.now();
    var todaySeconds = 0;
    var allTimeSeconds = 0;

    for (final s in sessions) {
      allTimeSeconds += s.durationSeconds;
      if (s.date.year == now.year &&
          s.date.month == now.month &&
          s.date.day == now.day) {
        todaySeconds += s.durationSeconds;
      }
    }

    return (
      todayMinutes: todaySeconds ~/ 60,
      allTimeMinutes: allTimeSeconds ~/ 60,
      sessionCount: sessions.length,
    );
  }
}
