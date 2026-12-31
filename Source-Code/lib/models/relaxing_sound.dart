import 'package:flutter/material.dart';

class RelaxingSound {
  const RelaxingSound({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.licenseNote,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String licenseNote;
}

const List<RelaxingSound> relaxingSounds = [
  RelaxingSound(
    id: 'rain',
    title: 'Rain',
    subtitle: 'Gentle rainfall on leaves',
    icon: Icons.water_drop_outlined,
    licenseNote: 'CC0 1.0 Universal (Royalty-free)',
  ),
  RelaxingSound(
    id: 'ocean',
    title: 'Ocean Waves',
    subtitle: 'Slow rhythmic tide',
    icon: Icons.waves_rounded,
    licenseNote: 'CC0 1.0 Universal (Royalty-free)',
  ),
  RelaxingSound(
    id: 'forest',
    title: 'Forest',
    subtitle: 'Soft breeze and distant birds',
    icon: Icons.park_outlined,
    licenseNote: 'CC0 1.0 Universal (Royalty-free)',
  ),
  RelaxingSound(
    id: 'instrumental',
    title: 'Soft Instrumental Music',
    subtitle: 'Warm ambient piano & pads',
    icon: Icons.music_note_outlined,
    licenseNote: 'Original ColourCalm Ambient Loop (MIT)',
  ),
  RelaxingSound(
    id: 'silence',
    title: 'Silence',
    subtitle: 'Pure quiet focus',
    icon: Icons.volume_off_outlined,
    licenseNote: 'No audio',
  ),
];
