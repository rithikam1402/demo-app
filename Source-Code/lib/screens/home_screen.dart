import 'package:flutter/material.dart';

import '../routes/app_routes.dart';
import '../services/mindful_session_service.dart';
import '../theme/app_theme.dart';
import 'weekly_summary_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.onOpenGallery});

  final VoidCallback? onOpenGallery;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MindfulSessionService _sessionService = MindfulSessionService();
  int _todayMinutes = 0;
  int _allTimeMinutes = 0;
  int _sessionsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadTotals();
  }

  Future<void> _loadTotals() async {
    final totals = await _sessionService.getTotals();
    if (!mounted) return;
    setState(() {
      _todayMinutes = totals.todayMinutes;
      _allTimeMinutes = totals.allTimeMinutes;
      _sessionsCount = totals.sessionCount;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ColourCalm'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Good day, take a breath',
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'A quiet space to colour and unwind.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _HeroColouringCard(
                    onStartColouring: () =>
                        Navigator.pushNamed(context, AppRoutes.colouring),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _MindfulMinutesCard(
                    todayMinutes: _todayMinutes,
                    allTimeMinutes: _allTimeMinutes,
                    sessionsCount: _sessionsCount,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const WeeklySummaryScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (isWide)
                    Row(
                      children: [
                        Expanded(
                          child: _ShortcutCard(
                            icon: Icons.music_note_rounded,
                            title: 'Relaxing Sounds',
                            subtitle: 'Ambient rain, forest & chimes',
                            accentColor: colorScheme.secondary,
                            onTap: () =>
                                Navigator.pushNamed(context, AppRoutes.sounds),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _ShortcutCard(
                            icon: Icons.photo_library_rounded,
                            title: 'Weekly Gallery',
                            subtitle: '0 artworks saved this week',
                            accentColor: colorScheme.tertiary,
                            onTap: widget.onOpenGallery ??
                                () => Navigator.pushNamed(
                                      context,
                                      AppRoutes.gallery,
                                    ),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _ShortcutCard(
                      icon: Icons.music_note_rounded,
                      title: 'Relaxing Sounds',
                      subtitle: 'Ambient rain, forest & chimes',
                      accentColor: colorScheme.secondary,
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.sounds),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _ShortcutCard(
                      icon: Icons.photo_library_rounded,
                      title: 'Weekly Gallery',
                      subtitle: '0 artworks saved this week',
                      accentColor: colorScheme.tertiary,
                      onTap: widget.onOpenGallery ??
                          () => Navigator.pushNamed(
                                context,
                                AppRoutes.gallery,
                              ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeroColouringCard extends StatelessWidget {
  const _HeroColouringCard({required this.onStartColouring});

  final VoidCallback onStartColouring;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: colorScheme.primary.withValues(alpha: 0.14),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colorScheme.primary.withValues(alpha: 0.2),
                  foregroundColor: colorScheme.primary,
                  child: const Icon(Icons.brush_rounded),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Daily Mandala',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Pick a soothing palette and colour at your own pace.',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.78),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton.icon(
              onPressed: onStartColouring,
              icon: const Icon(Icons.palette_outlined),
              label: const Text('Start Colouring'),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _MindfulMinutesCard extends StatelessWidget {
  const _MindfulMinutesCard({
    required this.todayMinutes,
    required this.allTimeMinutes,
    required this.sessionsCount,
    this.onTap,
  });

  final int todayMinutes;
  final int allTimeMinutes;
  final int sessionsCount;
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
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: colorScheme.secondary.withValues(alpha: 0.2),
              foregroundColor: colorScheme.secondary,
              child: const Icon(Icons.self_improvement_rounded),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mindful Minutes',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Today: $todayMinutes min · All-time: $allTimeMinutes min ($sessionsCount sessions)',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  const _ShortcutCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: accentColor.withValues(alpha: 0.22),
                foregroundColor: accentColor,
                child: Icon(icon),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
