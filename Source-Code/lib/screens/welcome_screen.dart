import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../theme/app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.onGetStarted});

  final VoidCallback? onGetStarted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - AppSpacing.lg * 2,
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const Spacer(),
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: CustomPaint(
                        painter: _MandalaPainter(
                          primary: colorScheme.primary,
                          secondary: colorScheme.secondary,
                          tertiary: colorScheme.tertiary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'ColourCalm',
                      style: textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Colour your stress away',
                      style: textTheme.titleMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.75),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: onGetStarted ??
                            () => Navigator.pushReplacementNamed(
                                  context,
                                  AppRoutes.home,
                                ),
                        child: const Text('Get Started'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MandalaPainter extends CustomPainter {
  const _MandalaPainter({
    required this.primary,
    required this.secondary,
    required this.tertiary,
  });

  final Color primary;
  final Color secondary;
  final Color tertiary;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) / 2;

    final outerPaint = Paint()
      ..color = primary.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, maxRadius, outerPaint);

    const petalCount = 12;
    final petalPaint = Paint()
      ..color = secondary.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < petalCount; i++) {
      final angle = (2 * math.pi / petalCount) * i;
      final petalCenter = Offset(
        center.dx + math.cos(angle) * maxRadius * 0.52,
        center.dy + math.sin(angle) * maxRadius * 0.52,
      );
      canvas.drawCircle(petalCenter, maxRadius * 0.22, petalPaint);
    }

    final innerPetalPaint = Paint()
      ..color = tertiary.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 8; i++) {
      final angle = (2 * math.pi / 8) * i;
      final petalCenter = Offset(
        center.dx + math.cos(angle) * maxRadius * 0.28,
        center.dy + math.sin(angle) * maxRadius * 0.28,
      );
      canvas.drawCircle(petalCenter, maxRadius * 0.14, innerPetalPaint);
    }

    final centerPaint = Paint()
      ..color = primary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, maxRadius * 0.16, centerPaint);
  }

  @override
  bool shouldRepaint(covariant _MandalaPainter oldDelegate) {
    return oldDelegate.primary != primary ||
        oldDelegate.secondary != secondary ||
        oldDelegate.tertiary != tertiary;
  }
}
