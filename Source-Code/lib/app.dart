import 'package:flutter/material.dart';

import 'routes/app_routes.dart';
import 'screens/app_shell.dart';
import 'screens/colouring_screen.dart';
import 'screens/sounds_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

class ColourCalmApp extends StatelessWidget {
  const ColourCalmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ColourCalm',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.welcome,
      routes: {
        AppRoutes.welcome: (context) => const WelcomeScreen(),
        AppRoutes.home: (context) => const AppShell(initialIndex: 0),
        AppRoutes.gallery: (context) => const AppShell(initialIndex: 1),
        AppRoutes.settings: (context) => const AppShell(initialIndex: 2),
        AppRoutes.colouring: (context) => const ColouringScreen(),
        AppRoutes.sounds: (context) => const SoundsScreen(),
      },
    );
  }
}
