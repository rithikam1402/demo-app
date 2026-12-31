# ColourCalm

**Statement:** Students and adults need a simple, private way to relax through colouring and mindful activities.

**Outcome:** A calm, offline-first Flutter mobile app with original mandala, floral, and geometric designs, soothing palettes, relaxing soundscapes, mindful-minute tracking, and a private weekly gallery.

## Features
- **Material 3 Theme:** Lavender, sage green, blush pink, and cream palette with light and dark modes.
- **Original Vector Designs:** Six closed-region line-art designs (mandalas, floral patterns, and geometric designs).
- **Tap-to-Fill Colouring Editor:** Region-based colouring with Pastel, Nature, Sunset, Ocean, and Monochrome palettes, plus Undo, Redo, Reset, Save, PNG Export, and manual Share.
- **Relaxing Sounds:** Ambient soundscapes (Rain, Ocean Waves, Forest, Soft Instrumental Music, Silence) with volume control and sleep timer (5, 10, 15, 30 min).
- **Mindful-Minute Tracking & Weekly Summary:** Tracks active colouring time locally and displays a 7-day bar chart.
- **Private Weekly Gallery & Showcase:** Filter by All, In Progress, or Completed, curate a private weekly collection, and manage preferences in Settings.

## Setup & Verification
```bash
cd Source-Code
flutter pub get
flutter analyze
flutter test
```

## Build Release APK
```bash
cd Source-Code
flutter build apk --release
```
The release APK is generated at `Source-Code/build/app/outputs/flutter-apk/app-release.apk`.
