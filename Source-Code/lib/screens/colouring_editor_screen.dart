import 'package:flutter/material.dart';

import '../models/colour_palette.dart';
import '../models/colouring_page.dart';
import '../models/saved_artwork.dart';
import '../services/artwork_export_service.dart';
import '../services/artwork_storage_service.dart';
import '../services/mindful_session_service.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import '../utils/colouring_history_controller.dart';
import '../widgets/mandala_vector_canvas.dart';

class ColouringEditorScreen extends StatefulWidget {
  const ColouringEditorScreen({super.key, required this.page});

  final ColouringPage page;

  @override
  State<ColouringEditorScreen> createState() => _ColouringEditorScreenState();
}

class _ColouringEditorScreenState extends State<ColouringEditorScreen> {
  int _selectedPaletteIndex = 0;
  Color _selectedColor = soothingPalettes.first.colors.first;
  final ColouringHistoryController _history = ColouringHistoryController();
  final ArtworkStorageService _storage = ArtworkStorageService();
  final ArtworkExportService _exportService = ArtworkExportService();
  final MindfulSessionService _sessionService = MindfulSessionService();
  final ShareService _shareService = ShareService();
  final GlobalKey _canvasKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _sessionService.start();
    _loadSavedArtwork();
  }

  @override
  void dispose() {
    _sessionService.finishSession(widget.page.id);
    super.dispose();
  }

  Future<void> _loadSavedArtwork() async {
    final saved = await _storage.loadArtwork(widget.page.id);
    if (!mounted || saved == null) return;
    setState(() {
      _history.loadInitial(saved.regionColors);
    });
  }

  Future<void> _exportPng() async {
    await _saveArtwork();
    final result = await _exportService.exportCanvasToPng(_canvasKey);
    if (!mounted) return;
    _showActionMessage(result.message);
  }

  ColourPalette get _activePalette => soothingPalettes[_selectedPaletteIndex];

  void _onRegionTap(String regionId) {
    setState(() {
      _history.applyColor(regionId, _selectedColor);
    });
  }

  void _undo() {
    setState(_history.undo);
  }

  void _redo() {
    setState(_history.redo);
  }

  Future<void> _shareArtwork() async {
    final msg = await _shareService.shareArtwork(
      canvasKey: _canvasKey,
      title: widget.page.title,
    );
    if (!mounted) return;
    _showActionMessage(msg);
  }

  Future<void> _saveArtwork() async {
    final artwork = SavedArtwork(
      pageId: widget.page.id,
      regionColors: _history.currentColors,
      updatedAt: DateTime.now(),
      isCompleted: _history.currentColors.isNotEmpty,
    );
    await _storage.saveArtwork(artwork);
    if (!mounted) return;
    _showActionMessage('Saved to Weekly Gallery');
  }

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset artwork?'),
        content: const Text('This will clear all colours on this page.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      setState(_history.reset);
      _showActionMessage('Canvas reset');
    }
  }

  void _showActionMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.page.title),
        actions: [
          IconButton(
            tooltip: 'Undo',
            onPressed: _history.canUndo ? _undo : null,
            icon: const Icon(Icons.undo_rounded),
          ),
          IconButton(
            tooltip: 'Redo',
            onPressed: _history.canRedo ? _redo : null,
            icon: const Icon(Icons.redo_rounded),
          ),
          IconButton(
            tooltip: 'Reset',
            onPressed: _history.canReset ? _confirmReset : null,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Share Artwork',
            onPressed: _shareArtwork,
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip: 'Export PNG',
            onPressed: _exportPng,
            icon: const Icon(Icons.download_rounded),
          ),
          IconButton(
            tooltip: 'Save',
            onPressed: _saveArtwork,
            icon: const Icon(Icons.check_rounded),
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
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _selectedColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.25),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Selected colour',
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: RepaintBoundary(
                    key: _canvasKey,
                    child: MandalaVectorCanvas(
                      page: widget.page,
                      regionColors: _history.currentColors,
                      onRegionTap: _onRegionTap,
                    ),
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: soothingPalettes.length,
                      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final palette = soothingPalettes[index];
                        final isSelected = index == _selectedPaletteIndex;
                        return ChoiceChip(
                          label: Text(palette.name),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              _selectedPaletteIndex = index;
                              _selectedColor = palette.colors.first;
                            });
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _activePalette.colors.length,
                      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final color = _activePalette.colors[index];
                        final isSelected = color == _selectedColor;
                        return Semantics(
                          label: '${_activePalette.name} colour ${index + 1}',
                          selected: isSelected,
                          button: true,
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedColor = color),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.onSurface
                                      : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                              child: isSelected
                                  ? Icon(
                                      Icons.check_rounded,
                                      size: 20,
                                      color: color.computeLuminance() > 0.5
                                          ? AppTheme.darkText
                                          : Colors.white,
                                    )
                                  : null,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
