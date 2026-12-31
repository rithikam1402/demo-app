import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/saved_artwork.dart';

class ArtworkStorageService {
  static const String _keyPrefix = 'colourcalm_artwork_';

  Future<void> saveArtwork(SavedArtwork artwork) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(artwork.toJson());
    await prefs.setString('$_keyPrefix${artwork.pageId}', encoded);
  }

  Future<SavedArtwork?> loadArtwork(String pageId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_keyPrefix$pageId');
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      return SavedArtwork.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<List<SavedArtwork>> loadAllArtworks() async {
    final prefs = await SharedPreferences.getInstance();
    final artworks = <SavedArtwork>[];

    for (final key in prefs.getKeys()) {
      if (!key.startsWith(_keyPrefix)) continue;
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) continue;
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final parsed = SavedArtwork.fromJson(decoded);
          if (parsed != null) {
            artworks.add(parsed);
          }
        }
      } catch (_) {
        // Ignore corrupted entries without crashing.
      }
    }

    artworks.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return artworks;
  }

  Future<void> deleteArtwork(String pageId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_keyPrefix$pageId');
  }
}
