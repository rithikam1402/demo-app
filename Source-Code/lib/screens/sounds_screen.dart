import 'package:flutter/material.dart';

import '../models/relaxing_sound.dart';
import '../theme/app_theme.dart';

class SoundsScreen extends StatefulWidget {
  const SoundsScreen({super.key});

  @override
  State<SoundsScreen> createState() => _SoundsScreenState();
}

class _SoundsScreenState extends State<SoundsScreen> {
  String _currentSoundId = 'silence';
  bool _isPlaying = false;

  RelaxingSound get _currentSound => relaxingSounds.firstWhere(
        (s) => s.id == _currentSoundId,
        orElse: () => relaxingSounds.last,
      );

  void _selectSound(RelaxingSound sound) {
    setState(() {
      if (sound.id == 'silence') {
        _currentSoundId = 'silence';
        _isPlaying = false;
      } else if (_currentSoundId == sound.id) {
        _isPlaying = !_isPlaying;
      } else {
        _currentSoundId = sound.id;
        _isPlaying = true;
      }
    });
  }

  void _togglePlayPause() {
    if (_currentSoundId == 'silence') return;
    setState(() {
      _isPlaying = !_isPlaying;
    });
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
                              _isPlaying
                                  ? 'Playing: ${_currentSound.title}'
                                  : 'Current: ${_currentSound.title}',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              _currentSound.licenseNote,
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filled(
                        tooltip: _isPlaying ? 'Pause' : 'Play',
                        onPressed: _currentSoundId == 'silence'
                            ? null
                            : _togglePlayPause,
                        icon: Icon(
                          _isPlaying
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
                  final isSelected = sound.id == _currentSoundId;
                  final isThisPlaying = isSelected && _isPlaying;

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
