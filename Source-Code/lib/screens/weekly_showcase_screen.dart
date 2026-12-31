import 'package:flutter/material.dart';

import '../models/colouring_page.dart';
import '../models/saved_artwork.dart';
import '../services/artwork_storage_service.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import '../widgets/mandala_vector_canvas.dart';

class WeeklyShowcaseScreen extends StatefulWidget {
  const WeeklyShowcaseScreen({super.key});

  @override
  State<WeeklyShowcaseScreen> createState() => _WeeklyShowcaseScreenState();
}

class _WeeklyShowcaseScreenState extends State<WeeklyShowcaseScreen> {
  final ArtworkStorageService _storage = ArtworkStorageService();
  final ShareService _shareService = ShareService();
  Map<String, List<SavedArtwork>> _groupedByWeek = {};
  final Set<String> _featuredIds = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGroupedArtworks();
  }

  String _weekKey(DateTime date) {
    final local = DateTime(date.year, date.month, date.day);
    final monday = local.subtract(Duration(days: local.weekday - 1));
    final month = monday.month.toString().padLeft(2, '0');
    final day = monday.day.toString().padLeft(2, '0');
    return 'Week of ${monday.year}-$month-$day';
  }

  Future<void> _loadGroupedArtworks() async {
    final all = await _storage.loadAllArtworks();
    final grouped = <String, List<SavedArtwork>>{};
    for (final art in all) {
      final key = _weekKey(art.updatedAt);
      grouped.putIfAbsent(key, () => []).add(art);
    }

    if (!mounted) return;
    setState(() {
      _groupedByWeek = grouped;
      _featuredIds.addAll(all.take(3).map((a) => a.pageId));
      _loading = false;
    });
  }

  ColouringPage _pageFor(String pageId) {
    return sampleColouringPages.firstWhere(
      (p) => p.id == pageId,
      orElse: () => ColouringPage(
        id: pageId,
        title: 'Saved Mandala',
        category: 'Mandala',
        thumbnailAssetPath: '',
        difficulty: 'Easy',
      ),
    );
  }

  void _previewCollection() {
    final featured = _groupedByWeek.values
        .expand((list) => list)
        .where((a) => _featuredIds.contains(a.pageId))
        .toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Private Weekly Collection',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Stored locally on your device only.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              if (featured.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Text(
                    'Select at least one artwork to preview.',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                SizedBox(
                  height: 180,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: featured.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final art = featured[index];
                      final page = _pageFor(art.pageId);
                      return SizedBox(
                        width: 150,
                        child: Column(
                          children: [
                            Expanded(
                              child: MandalaVectorCanvas(
                                page: page,
                                regionColors: art.regionColors,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              page.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _groupedByWeek.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Showcase'),
        actions: [
          IconButton(
            tooltip: 'Share Weekly Collection',
            onPressed: _groupedByWeek.isEmpty
                ? null
                : () async {
                    final msg = await _shareService.shareWeeklyCollection(
                      featuredCount: _featuredIds.length,
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(msg)),
                    );
                  },
            icon: const Icon(Icons.share_outlined),
          ),
          TextButton.icon(
            onPressed: _groupedByWeek.isEmpty ? null : _previewCollection,
            icon: const Icon(Icons.visibility_outlined),
            label: const Text('Preview'),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : entries.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.lg),
                      child: Text(
                        'Save some artworks first to curate your private weekly showcase.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final weekEntry = entries[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm,
                            ),
                            child: Text(
                              weekEntry.key,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          ...weekEntry.value.map((artwork) {
                            final page = _pageFor(artwork.pageId);
                            final isFeatured =
                                _featuredIds.contains(artwork.pageId);
                            return Card(
                              margin: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: CheckboxListTile(
                                value: isFeatured,
                                onChanged: (checked) {
                                  setState(() {
                                    if (checked == true) {
                                      _featuredIds.add(artwork.pageId);
                                    } else {
                                      _featuredIds.remove(artwork.pageId);
                                    }
                                  });
                                },
                                secondary: SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: MandalaVectorCanvas(
                                    page: page,
                                    regionColors: artwork.regionColors,
                                  ),
                                ),
                                title: Text(page.title),
                                subtitle: const Text('Feature in weekly collection'),
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),
      ),
    );
  }
}
