import 'package:flutter/material.dart';

import '../models/colouring_page.dart';
import '../theme/app_theme.dart';
import '../widgets/colouring_page_card.dart';
import 'colouring_editor_screen.dart';

class ColouringScreen extends StatelessWidget {
  const ColouringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose a Page')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth >= 600 ? 3 : 2;
            return GridView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 0.85,
              ),
              itemCount: sampleColouringPages.length,
              itemBuilder: (context, index) {
                final page = sampleColouringPages[index];
                return ColouringPageCard(
                  page: page,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ColouringEditorScreen(page: page),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
