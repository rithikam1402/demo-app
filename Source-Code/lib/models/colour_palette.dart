import 'package:flutter/material.dart';

class ColourPalette {
  const ColourPalette({
    required this.id,
    required this.name,
    required this.colors,
  });

  final String id;
  final String name;
  final List<Color> colors;
}

const List<ColourPalette> soothingPalettes = [
  ColourPalette(
    id: 'pastel',
    name: 'Pastel',
    colors: [
      Color(0xFFB5A9D6),
      Color(0xFFA3C9A8),
      Color(0xFFE7B6C1),
      Color(0xFFF6D6AD),
      Color(0xFFA9D1E6),
      Color(0xFFE9C9E4),
    ],
  ),
  ColourPalette(
    id: 'nature',
    name: 'Nature',
    colors: [
      Color(0xFF7FA98E),
      Color(0xFF557C67),
      Color(0xFFA8C69F),
      Color(0xFFD9C5A0),
      Color(0xFF9E7B66),
      Color(0xFF4A5D4E),
    ],
  ),
  ColourPalette(
    id: 'sunset',
    name: 'Sunset',
    colors: [
      Color(0xFFE08D79),
      Color(0xFFF3C68F),
      Color(0xFFD96B6B),
      Color(0xFFB67698),
      Color(0xFF8B7EC8),
      Color(0xFFF7E0B5),
    ],
  ),
  ColourPalette(
    id: 'ocean',
    name: 'Ocean',
    colors: [
      Color(0xFF8FB8DE),
      Color(0xFF5D93B8),
      Color(0xFF3E6C8E),
      Color(0xFF7AC1B7),
      Color(0xFFBBE1E8),
      Color(0xFF2E4D6B),
    ],
  ),
  ColourPalette(
    id: 'monochrome',
    name: 'Monochrome',
    colors: [
      Color(0xFF23202A),
      Color(0xFF4A4656),
      Color(0xFF767184),
      Color(0xFFA4A0B0),
      Color(0xFFD1CED8),
      Color(0xFFF2F0F5),
    ],
  ),
];
