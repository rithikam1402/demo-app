class ColouringPage {
  const ColouringPage({
    required this.id,
    required this.title,
    required this.category,
    required this.thumbnailAssetPath,
    required this.difficulty,
  });

  final String id;
  final String title;
  final String category;
  final String thumbnailAssetPath;
  final String difficulty;
}

const List<ColouringPage> sampleColouringPages = [
  ColouringPage(
    id: 'mandala_lotus',
    title: 'Lotus Mandala',
    category: 'Mandala',
    thumbnailAssetPath: 'assets/pages/lotus_mandala.png',
    difficulty: 'Easy',
  ),
  ColouringPage(
    id: 'mandala_sunburst',
    title: 'Sunburst Mandala',
    category: 'Mandala',
    thumbnailAssetPath: 'assets/pages/sunburst_mandala.png',
    difficulty: 'Medium',
  ),
  ColouringPage(
    id: 'floral_meadow',
    title: 'Meadow Blooms',
    category: 'Floral',
    thumbnailAssetPath: 'assets/pages/meadow_blooms.png',
    difficulty: 'Easy',
  ),
  ColouringPage(
    id: 'floral_wreath',
    title: 'Botanical Wreath',
    category: 'Floral',
    thumbnailAssetPath: 'assets/pages/botanical_wreath.png',
    difficulty: 'Medium',
  ),
  ColouringPage(
    id: 'geo_prism',
    title: 'Calm Prism',
    category: 'Geometric',
    thumbnailAssetPath: 'assets/pages/calm_prism.png',
    difficulty: 'Easy',
  ),
  ColouringPage(
    id: 'geo_tessellation',
    title: 'Sacred Tessellation',
    category: 'Geometric',
    thumbnailAssetPath: 'assets/pages/sacred_tessellation.png',
    difficulty: 'Hard',
  ),
];
