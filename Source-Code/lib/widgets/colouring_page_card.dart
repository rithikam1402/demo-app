import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../models/colouring_page.dart';
import '../theme/app_theme.dart';

class ColouringPageCard extends StatelessWidget {
  const ColouringPageCard({
    super.key,
    required this.page,
    this.onTap,
  });

  final ColouringPage page;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.16),
                    ),
                  ),
                  child: CustomPaint(
                    painter: _PageThumbnailPainter(
                      pageId: page.id,
                      strokeColor: AppTheme.darkText,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                page.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    page.category,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.secondary.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      page.difficulty,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageThumbnailPainter extends CustomPainter {
  const _PageThumbnailPainter({
    required this.pageId,
    required this.strokeColor,
  });

  final String pageId;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = math.min(size.width, size.height) / 2;
    final paint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    switch (pageId) {
      case 'mandala_lotus':
        canvas.drawCircle(center, r * 0.92, paint);
        canvas.drawCircle(center, r * 0.65, paint);
        for (var i = 0; i < 8; i++) {
          final angle = (2 * math.pi / 8) * i;
          final p = Offset(
            center.dx + math.cos(angle) * r * 0.45,
            center.dy + math.sin(angle) * r * 0.45,
          );
          canvas.drawCircle(p, r * 0.22, paint);
        }
        canvas.drawCircle(center, r * 0.22, paint);
      case 'mandala_sunburst':
        canvas.drawCircle(center, r * 0.9, paint);
        for (var i = 0; i < 12; i++) {
          final angle = (2 * math.pi / 12) * i;
          final outer = Offset(
            center.dx + math.cos(angle) * r * 0.9,
            center.dy + math.sin(angle) * r * 0.9,
          );
          canvas.drawLine(center, outer, paint);
        }
        canvas.drawCircle(center, r * 0.45, paint);
        canvas.drawCircle(center, r * 0.2, paint);
      case 'floral_meadow':
        for (var i = 0; i < 6; i++) {
          final angle = (2 * math.pi / 6) * i;
          final p = Offset(
            center.dx + math.cos(angle) * r * 0.48,
            center.dy + math.sin(angle) * r * 0.48,
          );
          canvas.drawCircle(p, r * 0.28, paint);
        }
        canvas.drawCircle(center, r * 0.26, paint);
      case 'floral_wreath':
        canvas.drawCircle(center, r * 0.85, paint);
        canvas.drawCircle(center, r * 0.52, paint);
        for (var i = 0; i < 8; i++) {
          final angle = (2 * math.pi / 8) * i;
          final p = Offset(
            center.dx + math.cos(angle) * r * 0.68,
            center.dy + math.sin(angle) * r * 0.68,
          );
          canvas.drawCircle(p, r * 0.14, paint);
        }
      case 'geo_prism':
        _drawPolygon(canvas, center, r * 0.9, 4, paint, rotation: 0);
        _drawPolygon(canvas, center, r * 0.62, 4, paint, rotation: 0);
        _drawPolygon(canvas, center, r * 0.36, 4, paint, rotation: math.pi / 4);
      default:
        _drawPolygon(canvas, center, r * 0.9, 6, paint, rotation: 0);
        _drawPolygon(canvas, center, r * 0.6, 6, paint, rotation: 0);
        _drawPolygon(canvas, center, r * 0.3, 6, paint, rotation: 0);
    }
  }

  void _drawPolygon(
    Canvas canvas,
    Offset center,
    double radius,
    int sides,
    Paint paint, {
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
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PageThumbnailPainter oldDelegate) {
    return oldDelegate.pageId != pageId || oldDelegate.strokeColor != strokeColor;
  }
}
