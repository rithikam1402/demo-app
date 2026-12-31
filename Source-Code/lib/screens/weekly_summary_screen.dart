import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../services/mindful_session_service.dart';
import '../theme/app_theme.dart';

class WeeklySummaryScreen extends StatefulWidget {
  const WeeklySummaryScreen({super.key});

  @override
  State<WeeklySummaryScreen> createState() => _WeeklySummaryScreenState();
}

class _WeeklySummaryScreenState extends State<WeeklySummaryScreen> {
  final MindfulSessionService _service = MindfulSessionService();
  List<int> _dailyMinutes = List.filled(7, 0);
  List<String> _dayLabels = const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  int _totalMinutes = 0;
  int _sessionCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadWeeklyData();
  }

  Future<void> _loadWeeklyData() async {
    final sessions = await _service.loadSessions();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final dailySeconds = List<int>.filled(7, 0);
    final labels = <String>[];
    const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    for (var i = 0; i < 7; i++) {
      final day = today.subtract(Duration(days: 6 - i));
      labels.add(weekdayNames[day.weekday - 1]);
    }

    var weeklySessions = 0;
    for (final s in sessions) {
      final localDate = DateTime(s.date.year, s.date.month, s.date.day);
      final diff = today.difference(localDate).inDays;
      if (diff >= 0 && diff < 7) {
        final index = 6 - diff;
        dailySeconds[index] += s.durationSeconds;
        weeklySessions++;
      }
    }

    final minutes = dailySeconds.map((sec) => sec ~/ 60).toList();
    final total = minutes.fold<int>(0, (sum, m) => sum + m);

    if (!mounted) return;
    setState(() {
      _dailyMinutes = minutes;
      _dayLabels = labels;
      _totalMinutes = total;
      _sessionCount = weeklySessions;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Mindful Summary')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Minutes',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: colorScheme.onSurface
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '$_totalMinutes min',
                                    style: textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sessions',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: colorScheme.onSurface
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '$_sessionCount',
                                    style: textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Last 7 Days',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            if (_sessionCount == 0)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.lg,
                                ),
                                child: Center(
                                  child: Text(
                                    'No colouring sessions this week yet.\nStart a mandala to see your mindful minutes.',
                                    textAlign: TextAlign.center,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurface
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                ),
                              )
                            else
                              SizedBox(
                                height: 180,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: _WeeklyBarChartPainter(
                                    values: _dailyMinutes,
                                    labels: _dayLabels,
                                    barColor: colorScheme.primary,
                                    labelColor: colorScheme.onSurface
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _WeeklyBarChartPainter extends CustomPainter {
  const _WeeklyBarChartPainter({
    required this.values,
    required this.labels,
    required this.barColor,
    required this.labelColor,
  });

  final List<int> values;
  final List<String> labels;
  final Color barColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = math.max(1, values.reduce(math.max));
    const bottomLabelHeight = 24.0;
    final chartHeight = size.height - bottomLabelHeight;
    final slotWidth = size.width / values.length;
    final barWidth = math.min(28.0, slotWidth * 0.52);

    final barPaint = Paint()
      ..color = barColor
      ..style = PaintingStyle.fill;

    for (var i = 0; i < values.length; i++) {
      final ratio = values[i] / maxVal;
      final barHeight = math.max(4.0, chartHeight * 0.85 * ratio);
      final left = i * slotWidth + (slotWidth - barWidth) / 2;
      final top = chartHeight - barHeight;

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        const Radius.circular(8),
      );
      canvas.drawRRect(rect, barPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: TextStyle(color: labelColor, fontSize: 12),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          i * slotWidth + (slotWidth - textPainter.width) / 2,
          chartHeight + 6,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyBarChartPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.barColor != barColor;
  }
}
