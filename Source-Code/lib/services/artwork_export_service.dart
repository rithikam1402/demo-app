import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class ExportResult {
  const ExportResult({
    required this.pngBytes,
    required this.savedToDeviceGallery,
    required this.message,
  });

  final Uint8List? pngBytes;
  final bool savedToDeviceGallery;
  final String message;
}

class ArtworkExportService {
  Future<ExportResult> exportCanvasToPng(GlobalKey boundaryKey) async {
    try {
      final context = boundaryKey.currentContext;
      if (context == null) {
        return const ExportResult(
          pngBytes: null,
          savedToDeviceGallery: false,
          message: 'Canvas is not ready to export yet.',
        );
      }

      final boundary =
          context.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        return const ExportResult(
          pngBytes: null,
          savedToDeviceGallery: false,
          message: 'Could not capture canvas boundary.',
        );
      }

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        return const ExportResult(
          pngBytes: null,
          savedToDeviceGallery: false,
          message: 'Failed to encode PNG bytes.',
        );
      }

      final bytes = byteData.buffer.asUint8List();
      return ExportResult(
        pngBytes: bytes,
        savedToDeviceGallery: false,
        message:
            'PNG rendered (${(bytes.lengthInBytes / 1024).toStringAsFixed(1)} KB) and saved in-app. Device gallery export requires platform permissions setup.',
      );
    } catch (_) {
      return const ExportResult(
        pngBytes: null,
        savedToDeviceGallery: false,
        message:
            'Could not export PNG on this platform; artwork remains saved in-app.',
      );
    }
  }
}
