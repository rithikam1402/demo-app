import 'package:flutter/material.dart';

class SavedArtwork {
  const SavedArtwork({
    required this.pageId,
    required this.regionColors,
    required this.updatedAt,
    required this.isCompleted,
  });

  final String pageId;
  final Map<String, Color> regionColors;
  final DateTime updatedAt;
  final bool isCompleted;

  Map<String, dynamic> toJson() {
    return {
      'pageId': pageId,
      'regionColors': regionColors.map(
        (key, value) => MapEntry(key, value.toARGB32()),
      ),
      'updatedAt': updatedAt.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  static SavedArtwork? fromJson(Map<String, dynamic> json) {
    final pageId = json['pageId'];
    if (pageId is! String || pageId.isEmpty) {
      return null;
    }

    final rawColors = json['regionColors'];
    final parsedColors = <String, Color>{};
    if (rawColors is Map) {
      for (final entry in rawColors.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is String && value is int) {
          parsedColors[key] = Color(value);
        }
      }
    }

    final rawUpdatedAt = json['updatedAt'];
    final updatedAt = rawUpdatedAt is String
        ? DateTime.tryParse(rawUpdatedAt) ?? DateTime.now()
        : DateTime.now();

    final isCompleted = json['isCompleted'] is bool
        ? json['isCompleted'] as bool
        : false;

    return SavedArtwork(
      pageId: pageId,
      regionColors: parsedColors,
      updatedAt: updatedAt,
      isCompleted: isCompleted,
    );
  }
}
