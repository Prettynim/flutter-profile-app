import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const MyProfileApp());
}

/// Root of the app: sets the theme and opens the home screen.
class MyProfileApp extends StatelessWidget {
  const MyProfileApp({super.key});

  // Main brand colors for the app
  static const Color indigo = Color(0xFF3949AB);
  static const Color purple = Color(0xFF7E57C2);

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: indigo,
      primary: indigo,
      tertiary: purple,
    );

    return MaterialApp(
      title: 'My Profile & Favorites',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: const Color(0xFFF5F6FB),
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: colorScheme.surfaceContainerLowest,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
