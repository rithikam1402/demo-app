import 'package:flutter/material.dart';

import '../services/settings_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService _settings = SettingsService();
  ThemeMode _themeMode = ThemeMode.system;
  bool _soundEnabled = true;
  bool _dailyReminder = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loaded = await _settings.loadSettings();
    if (!mounted) return;
    setState(() {
      _themeMode = loaded.themeMode;
      _soundEnabled = loaded.soundEnabled;
      _dailyReminder = loaded.dailyReminder;
      _reminderTime = loaded.reminderTime;
    });
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked == null || !mounted) return;
    setState(() => _reminderTime = picked);
    await _settings.setReminderTime(picked);
  }

  Future<void> _confirmResetProgress() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset all progress?'),
        content: const Text(
          'This will permanently delete all saved artworks and mindful session history on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _settings.resetAllProgress();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Local artwork and session history cleared.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.brightness_6_outlined),
                title: const Text('Theme Mode'),
                trailing: DropdownButton<ThemeMode>(
                  value: _themeMode,
                  underline: const SizedBox.shrink(),
                  onChanged: (mode) {
                    if (mode == null) return;
                    setState(() => _themeMode = mode);
                    _settings.setThemeMode(mode);
                  },
                  items: const [
                    DropdownMenuItem(
                      value: ThemeMode.system,
                      child: Text('System'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.light,
                      child: Text('Light'),
                    ),
                    DropdownMenuItem(
                      value: ThemeMode.dark,
                      child: Text('Dark'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.music_note_outlined),
                title: const Text('Relaxing Sounds'),
                subtitle: const Text('Enable ambient soundscapes'),
                value: _soundEnabled,
                onChanged: (value) {
                  setState(() => _soundEnabled = value);
                  _settings.setSoundEnabled(value);
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_none_rounded),
                    title: const Text('Daily Mindful Reminder'),
                    subtitle: const Text(
                      'Local on-device reminder to take a calming break',
                    ),
                    value: _dailyReminder,
                    onChanged: (value) {
                      setState(() => _dailyReminder = value);
                      _settings.setDailyReminder(value);
                    },
                  ),
                  if (_dailyReminder)
                    ListTile(
                      leading: const SizedBox(width: 24),
                      title: const Text('Reminder Time'),
                      trailing: TextButton(
                        onPressed: _pickReminderTime,
                        child: Text(_reminderTime.format(context)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: ListTile(
                leading: const Icon(Icons.delete_forever_outlined),
                title: const Text('Reset Progress'),
                subtitle: const Text('Delete local artwork and session history'),
                onTap: _confirmResetProgress,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text('About ColourCalm'),
                subtitle: const Text('Version 1.0.0 · Private & offline-first'),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'ColourCalm',
                    applicationVersion: '1.0.0',
                    children: const [
                      Text(
                        'A simple, private space to relax through mandala colouring, soothing palettes, and mindful minutes. All data stays on your device.',
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
