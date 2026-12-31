import 'package:flutter/material.dart';

import '../models/relaxing_sound.dart';
import '../services/sound_player_service.dart';
import '../theme/app_theme.dart';

class SoundsScreen extends StatefulWidget {
  const SoundsScreen({super.key});

  @override
  State<SoundsScreen> createState() => _SoundsScreenState();
}

class _SoundsScreenState extends State<SoundsScreen> {
  final SoundPlayerService _player = SoundPlayerService();

  @override
  void initState() {
    super.initState();
    _player.addListener(_onPlayerChanged);
  }

  @override
  void dispose() {
    _player.removeListener(_onPlayerChanged);
    _player.dispose();
    super.dispose();
  }

  void _onPlayerChanged() {
    if (mounted) setState(() {});
  }

  RelaxingSound get _currentSound => relaxingSounds.firstWhere(
        (s) => s.id == _player.currentSoundId,
        orElse: () => relaxingSounds.last,
      );

  void _selectSound(RelaxingSound sound) {
    _player.selectSound(sound.id);
  }

  void _togglePlayPause() {
    if (_player.isPlaying) {
      _player.pause();
    } else {
      _player.resume();
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Relaxing Sounds')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Card(
                color: colorScheme.primary.withValues(alpha: 0.14),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: colorScheme.primary.withValues(alpha: 0.2),
                        foregroundColor: colorScheme.primary,
                        child: Icon(_currentSound.icon),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.volume_up_rounded, size: 20),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'Volume (${(_player.volume * 100).round()}%)',
                            style: textTheme.titleSmall,
                          ),
                        ],
                      ),
                      Slider(
                        value: _player.volume,
                        onChanged: _player.setVolume,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _player.hasActiveTimer
                                ? 'Sleep timer: ${_formatDuration(_player.remainingSleepTime)}'
                                : 'Sleep timer',
                            style: textTheme.titleSmall,
                          ),
                          if (_player.hasActiveTimer)
                            TextButton(
                              onPressed: _player.cancelSleepTimer,
                              child: const Text('Cancel'),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [5, 10, 15, 30].map((minutes) {
                          return ChoiceChip(
                            label: Text('${minutes}m'),
                            selected: false,
                            onSelected: (_) => _player.startSleepTimer(minutes),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _player.isPlaying
                                  ? 'Playing: ${_currentSound.title}'
                                  : 'Current: ${_currentSound.title}',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              _player.statusMessage ?? _currentSound.licenseNote,
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filled(
                        tooltip: _player.isPlaying ? 'Pause' : 'Play',
                        onPressed: _player.currentSoundId == 'silence'
                            ? null
                            : _togglePlayPause,
                        icon: Icon(
                          _player.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.volume_up_rounded, size: 20),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'Volume (${(_player.volume * 100).round()}%)',
                            style: textTheme.titleSmall,
                          ),
                        ],
                      ),
                      Slider(
                        value: _player.volume,
                        onChanged: _player.setVolume,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _player.hasActiveTimer
                                ? 'Sleep timer: ${_formatDuration(_player.remainingSleepTime)}'
                                : 'Sleep timer',
                            style: textTheme.titleSmall,
                          ),
                          if (_player.hasActiveTimer)
                            TextButton(
                              onPressed: _player.cancelSleepTimer,
                              child: const Text('Cancel'),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [5, 10, 15, 30].map((minutes) {
                          return ChoiceChip(
                            label: Text('${minutes}m'),
                            selected: false,
                            onSelected: (_) => _player.startSleepTimer(minutes),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                itemCount: relaxingSounds.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final sound = relaxingSounds[index];
                  final isSelected = sound.id == _player.currentSoundId;
                  final isThisPlaying = isSelected && _player.isPlaying;

                  return Card(
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: isSelected
                          ? BorderSide(color: colorScheme.primary, width: 1.5)
                          : BorderSide.none,
                    ),
                    child: ListTile(
                      onTap: () => _selectSound(sound),
                      leading: CircleAvatar(
                        backgroundColor: colorScheme.secondary.withValues(alpha: 0.2),
                        foregroundColor: colorScheme.secondary,
                        child: Icon(sound.icon),
                      ),
                      title: Text(sound.title),
                      subtitle: Text('${sound.subtitle} · ${sound.licenseNote}'),
                      trailing: Icon(
                        sound.id == 'silence'
                            ? Icons.volume_off_rounded
                            : (isThisPlaying
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_fill_rounded),
                        color: colorScheme.primary,
                        size: 32,
                      ),
                    ),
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
