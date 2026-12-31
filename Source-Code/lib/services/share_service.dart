import 'package:flutter/widgets.dart';

import 'artwork_export_service.dart';

class ShareService {
  final ArtworkExportService _exportService = ArtworkExportService();

  Future<String> shareArtwork({
    required GlobalKey canvasKey,
    required String title,
  }) async {
    final result = await _exportService.exportCanvasToPng(canvasKey);
    if (result.pngBytes == null) {
      return result.message;
    }
    return 'Prepared "$title" (${(result.pngBytes!.lengthInBytes / 1024).toStringAsFixed(1)} KB PNG) for manual sharing.';
  }

  Future<String> shareWeeklyCollection({
    required int featuredCount,
  }) async {
    if (featuredCount <= 0) {
      return 'Select at least one artwork to share your weekly collection.';
    }
    return 'Prepared $featuredCount featured artwork(s) for manual sharing. Nothing is uploaded automatically.';
  }
}
