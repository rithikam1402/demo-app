import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../models/colouring_page.dart';
import '../theme/app_theme.dart';

class _MandalaRegion {
  const _MandalaRegion({required this.id, required this.path});

  final String id;
  final Path path;
}

class MandalaVectorCanvas extends StatelessWidget {
  const MandalaVectorCanvas({
    super.key,
    required this.page,
    this.regionColors = const {},
    this.onRegionTap,
  });

  final ColouringPage page;
  final Map<String, Color> regionColors;
  final ValueChanged<String>? onRegionTap;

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
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            final regions = _buildRegions(page.id, size);

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: onRegionTap == null
                  ? null
                  : (details) {
                      final pos = details.localPosition;
                      for (var i = regions.length - 1; i >= 0; i--) {
                        if (regions[i].path.contains(pos)) {
                          onRegionTap!(regions[i].id);
                          break;
                        }
                      }
                    },
              child: CustomPaint(
                size: size,
                painter: _MandalaVectorPainter(
                  regions: regions,
                  regionColors: regionColors,
                  strokeColor: AppTheme.darkText,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

List<_MandalaRegion> _buildRegions(String pageId, Size size) {
  final center = Offset(size.width / 2, size.height / 2);
  final r = math.min(size.width, size.height) / 2;
  final regions = <_MandalaRegion>[];

  Path circlePath(Offset c, double radius) =>
      Path()..addOval(Rect.fromCircle(center: c, radius: radius));

  Path polygonPath(double radius, int sides, {double rotation = 0}) {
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
    return path..close();
  }

  switch (pageId) {
    case 'mandala_lotus':
      regions.add(_MandalaRegion(id: 'outer_ring', path: circlePath(center, r * 0.94)));
      regions.add(_MandalaRegion(id: 'inner_ring', path: circlePath(center, r * 0.68)));
      for (var i = 0; i < 8; i++) {
        final angle = (2 * math.pi / 8) * i;
        final p = Offset(
          center.dx + math.cos(angle) * r * 0.45,
          center.dy + math.sin(angle) * r * 0.45,
        );
        regions.add(_MandalaRegion(id: 'petal_$i', path: circlePath(p, r * 0.22)));
      }
      regions.add(_MandalaRegion(id: 'center', path: circlePath(center, r * 0.22)));
    case 'mandala_sunburst':
      regions.add(_MandalaRegion(id: 'outer_sun', path: circlePath(center, r * 0.92)));
      regions.add(_MandalaRegion(id: 'mid_sun', path: circlePath(center, r * 0.48)));
      regions.add(_MandalaRegion(id: 'core_sun', path: circlePath(center, r * 0.22)));
    case 'floral_meadow':
      for (var i = 0; i < 6; i++) {
        final angle = (2 * math.pi / 6) * i;
        final p = Offset(
          center.dx + math.cos(angle) * r * 0.48,
          center.dy + math.sin(angle) * r * 0.48,
        );
        regions.add(_MandalaRegion(id: 'bloom_$i', path: circlePath(p, r * 0.28)));
      }
      regions.add(_MandalaRegion(id: 'center', path: circlePath(center, r * 0.26)));
    case 'floral_wreath':
      regions.add(_MandalaRegion(id: 'wreath_outer', path: circlePath(center, r * 0.88)));
      regions.add(_MandalaRegion(id: 'wreath_inner', path: circlePath(center, r * 0.54)));
      for (var i = 0; i < 8; i++) {
        final angle = (2 * math.pi / 8) * i;
        final p = Offset(
          center.dx + math.cos(angle) * r * 0.70,
          center.dy + math.sin(angle) * r * 0.70,
        );
        regions.add(_MandalaRegion(id: 'leaf_$i', path: circlePath(p, r * 0.14)));
      }
    case 'geo_prism':
      regions.add(_MandalaRegion(id: 'prism_outer', path: polygonPath(r * 0.92, 4)));
      regions.add(_MandalaRegion(id: 'prism_mid', path: polygonPath(r * 0.64, 4)));
      regions.add(
        _MandalaRegion(
          id: 'prism_core',
          path: polygonPath(r * 0.38, 4, rotation: math.pi / 4),
        ),
      );
    default:
      regions.add(_MandalaRegion(id: 'hex_outer', path: polygonPath(r * 0.92, 6)));
      regions.add(_MandalaRegion(id: 'hex_mid', path: polygonPath(r * 0.62, 6)));
      regions.add(_MandalaRegion(id: 'hex_core', path: polygonPath(r * 0.32, 6)));
  }

  return regions;
}

class _MandalaVectorPainter extends CustomPainter {
  const _MandalaVectorPainter({
    required this.regions,
    required this.regionColors,
    required this.strokeColor,
  });

  final List<_MandalaRegion> regions;
  final Map<String, Color> regionColors;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    for (final region in regions) {
      final fill = Paint()
        ..color = regionColors[region.id] ?? Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawPath(region.path, fill);
      canvas.drawPath(region.path, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _MandalaVectorPainter oldDelegate) {
    return oldDelegate.regionColors != regionColors ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.regions.length != regions.length;
  }
}
