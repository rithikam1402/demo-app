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
