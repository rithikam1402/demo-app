import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../models/colouring_page.dart';
import '../theme/app_theme.dart';

class MandalaVectorCanvas extends StatelessWidget {
  const MandalaVectorCanvas({
    super.key,
    required this.page,
    this.regionColors = const {},
  });

  final ColouringPage page;
  final Map<int, Color> regionColors;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: CustomPaint(
          painter: _MandalaVectorPainter(
            pageId: page.id,
            regionColors: regionColors,
            strokeColor: AppTheme.darkText,
          ),
        ),
      ),
    );
  }
}

class _MandalaVectorPainter extends CustomPainter {
  const _MandalaVectorPainter({
    required this.pageId,
    required this.regionColors,
    required this.strokeColor,
  });

  final String pageId;
  final Map<int, Color> regionColors;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2;

    final stroke = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    void drawCircleRegion(int id, Offset c, double radius) {
      final fill = Paint()
        ..color = regionColors[id] ?? Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(c, radius, fill);
      canvas.drawCircle(c, radius, stroke);
    }

    void drawPolygonRegion(
      int id,
      double radius,
      int sides, {
      double rotation = 0,
    }) {
      final path = Path();
      for (var i = 0; i < sides; i++) {
        final angle = rotation + (2 * math.pi / sides) * i;
        final point = Offset(
          center.dx + math.cos(angle) * radius,
          center.dy + math.sin(angle) * radius,
        );
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      path.close();

      final fill = Paint()
        ..color = regionColors[id] ?? Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, fill);
      canvas.drawPath(path, stroke);
    }

    switch (pageId) {
      case 'mandala_lotus':
        drawCircleRegion(0, center, r * 0.94);
        drawCircleRegion(1, center, r * 0.68);
        for (var i = 0; i < 8; i++) {
          final angle = (2 * math.pi / 8) * i;
          final p = Offset(
            center.dx + math.cos(angle) * r * 0.45,
            center.dy + math.sin(angle) * r * 0.45,
          );
          drawCircleRegion(i + 2, p, r * 0.22);
        }
        drawCircleRegion(10, center, r * 0.22);
      case 'mandala_sunburst':
        drawCircleRegion(0, center, r * 0.92);
        for (var i = 0; i < 12; i++) {
          final angle = (2 * math.pi / 12) * i;
          final outer = Offset(
            center.dx + math.cos(angle) * r * 0.92,
            center.dy + math.sin(angle) * r * 0.92,
          );
          canvas.drawLine(center, outer, stroke);
        }
        drawCircleRegion(1, center, r * 0.48);
        drawCircleRegion(2, center, r * 0.22);
      case 'floral_meadow':
        for (var i = 0; i < 6; i++) {
          final angle = (2 * math.pi / 6) * i;
          final p = Offset(
            center.dx + math.cos(angle) * r * 0.48,
            center.dy + math.sin(angle) * r * 0.48,
          );
          drawCircleRegion(i, p, r * 0.28);
        }
        drawCircleRegion(6, center, r * 0.26);
      case 'floral_wreath':
        drawCircleRegion(0, center, r * 0.88);
        drawCircleRegion(1, center, r * 0.54);
        for (var i = 0; i < 8; i++) {
          final angle = (2 * math.pi / 8) * i;
          final p = Offset(
            center.dx + math.cos(angle) * r * 0.70,
            center.dy + math.sin(angle) * r * 0.70,
          );
          drawCircleRegion(i + 2, p, r * 0.14);
        }
      case 'geo_prism':
        drawPolygonRegion(0, r * 0.92, 4);
        drawPolygonRegion(1, r * 0.64, 4);
        drawPolygonRegion(2, r * 0.38, 4, rotation: math.pi / 4);
      default:
        drawPolygonRegion(0, r * 0.92, 6);
        drawPolygonRegion(1, r * 0.62, 6);
        drawPolygonRegion(2, r * 0.32, 6);
    }
  }

  @override
  bool shouldRepaint(covariant _MandalaVectorPainter oldDelegate) {
    return oldDelegate.pageId != pageId ||
        oldDelegate.regionColors != regionColors ||
        oldDelegate.strokeColor != strokeColor;
  }
}
