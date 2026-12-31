import 'package:flutter/material.dart';

import '../models/colouring_page.dart';
import '../theme/app_theme.dart';
import '../widgets/mandala_vector_canvas.dart';

class ColouringEditorScreen extends StatefulWidget {
  const ColouringEditorScreen({super.key, required this.page});

  final ColouringPage page;

  @override
  State<ColouringEditorScreen> createState() => _ColouringEditorScreenState();
}

class _ColouringEditorScreenState extends State<ColouringEditorScreen> {
  static const List<Color> _palette = [
    AppTheme.lavender,
    AppTheme.sageGreen,
    AppTheme.blushPink,
    Color(0xFFF3C68F),
    Color(0xFF8FB8DE),
    Color(0xFFE08D79),
    Color(0xFFB5A9D6),
    Color(0xFFA3C9A8),
  ];

  Color _selectedColor = AppTheme.lavender;
  final Map<String, Color> _regionColors = {};

  void _onRegionTap(String regionId) {
    setState(() {
      _regionColors[regionId] = _selectedColor;
    });
  }

  void _resetCanvas() {
    setState(() {
      _regionColors.clear();
    });
    _showActionMessage('Canvas reset');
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
            onPressed: () => _showActionMessage('Undo'),
            icon: const Icon(Icons.undo_rounded),
          ),
          IconButton(
            tooltip: 'Redo',
            onPressed: () => _showActionMessage('Redo'),
            icon: const Icon(Icons.redo_rounded),
          ),
          IconButton(
            tooltip: 'Reset',
            onPressed: _resetCanvas,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Save',
            onPressed: () => _showActionMessage('Saved to Weekly Gallery'),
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
                  child: MandalaVectorCanvas(
                    page: widget.page,
                    regionColors: Map<String, Color>.unmodifiable(_regionColors),
                    onRegionTap: _onRegionTap,
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: SizedBox(
                height: 48,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _palette.length,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final color = _palette[index];
                    final isSelected = color == _selectedColor;
                    return GestureDetector(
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
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
