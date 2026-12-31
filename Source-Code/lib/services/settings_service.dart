import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _themeKey = 'colourcalm_theme_mode';
  static const String _soundKey = 'colourcalm_sound_enabled';
  static const String _reminderKey = 'colourcalm_daily_reminder';
  static const String _reminderHourKey = 'colourcalm_reminder_hour';
  static const String _reminderMinuteKey = 'colourcalm_reminder_minute';

  Future<({
    ThemeMode themeMode,
    bool soundEnabled,
    bool dailyReminder,
    TimeOfDay reminderTime,
  })> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_themeKey) ?? 0;
    final themeMode = ThemeMode.values[
        themeIndex.clamp(0, ThemeMode.values.length - 1)];
    final soundEnabled = prefs.getBool(_soundKey) ?? true;
    final dailyReminder = prefs.getBool(_reminderKey) ?? false;
    final hour = prefs.getInt(_reminderHourKey) ?? 20;
    final minute = prefs.getInt(_reminderMinuteKey) ?? 0;

    return (
      themeMode: themeMode,
      soundEnabled: soundEnabled,
      dailyReminder: dailyReminder,
      reminderTime: TimeOfDay(hour: hour, minute: minute),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, mode.index);
  }

  Future<void> setSoundEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, enabled);
  }

  Future<void> setDailyReminder(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_reminderKey, enabled);
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_reminderHourKey, time.hour);
    await prefs.setInt(_reminderMinuteKey, time.minute);
  }

  Future<void> resetAllProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final keysToRemove = prefs
        .getKeys()
        .where((k) =>
            k.startsWith('colourcalm_artwork_') ||
            k == 'colourcalm_mindful_sessions')
        .toList();
    for (final key in keysToRemove) {
      await prefs.remove(key);
    }
  }
}
