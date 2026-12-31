import 'package:flutter/material.dart';

import '../models/colouring_page.dart';
import '../models/saved_artwork.dart';
import '../services/artwork_storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/mandala_vector_canvas.dart';
import 'colouring_editor_screen.dart';
import 'weekly_showcase_screen.dart';

enum _GalleryFilter { all, inProgress, completed }

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final ArtworkStorageService _storage = ArtworkStorageService();
  List<SavedArtwork> _artworks = [];
  _GalleryFilter _filter = _GalleryFilter.all;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadArtworks();
  }

  Future<void> _loadArtworks() async {
    final loaded = await _storage.loadAllArtworks();
    if (!mounted) return;
    setState(() {
      _artworks = loaded;
      _loading = false;
    });
  }

  List<SavedArtwork> get _filteredArtworks {
    switch (_filter) {
      case _GalleryFilter.all:
        return _artworks;
      case _GalleryFilter.inProgress:
        return _artworks.where((a) => !a.isCompleted).toList();
      case _GalleryFilter.completed:
        return _artworks.where((a) => a.isCompleted).toList();
    }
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

  String _formatDate(DateTime dt) {
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$month-$day';
  }

  Future<void> _confirmDelete(SavedArtwork artwork) async {
    final page = _pageFor(artwork.pageId);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete artwork?'),
        content: Text('Remove "${page.title}" from your gallery?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _storage.deleteArtwork(artwork.pageId);
      await _loadArtworks();
    }
  }

  Future<void> _openEditor(ColouringPage page) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ColouringEditorScreen(page: page),
      ),
    );
    await _loadArtworks();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final items = _filteredArtworks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Gallery'),
        actions: [
          IconButton(
            tooltip: 'Weekly Showcase',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const WeeklyShowcaseScreen(),
                ),
              );
            },
            icon: const Icon(Icons.auto_awesome_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _filter == _GalleryFilter.all,
                    onSelected: (_) =>
                        setState(() => _filter = _GalleryFilter.all),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: const Text('In Progress'),
                    selected: _filter == _GalleryFilter.inProgress,
                    onSelected: (_) =>
                        setState(() => _filter = _GalleryFilter.inProgress),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ChoiceChip(
                    label: const Text('Completed'),
                    selected: _filter == _GalleryFilter.completed,
                    onSelected: (_) =>
                        setState(() => _filter = _GalleryFilter.completed),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : items.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.photo_library_outlined,
                                  size: 56,
                                  color: colorScheme.primary.withValues(alpha: 0.5),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  'Your gallery is quiet',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Save a coloured mandala to see it here.',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurface
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            final artwork = items[index];
                            final page = _pageFor(artwork.pageId);
                            return Card(
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                onTap: () => _openEditor(page),
                                leading: SizedBox(
                                  width: 52,
                                  height: 52,
                                  child: MandalaVectorCanvas(
                                    page: page,
                                    regionColors: artwork.regionColors,
                                  ),
                                ),
                                title: Text(page.title),
                                subtitle: Text(
                                  'Edited ${_formatDate(artwork.updatedAt)} · ${artwork.isCompleted ? 'Completed' : 'In Progress'}',
                                ),
                                trailing: IconButton(
                                  tooltip: 'Delete',
                                  icon: const Icon(Icons.delete_outline_rounded),
                                  onPressed: () => _confirmDelete(artwork),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
