import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const KodowanieSplotoweApp());
}

class KodowanieSplotoweApp extends StatelessWidget {
  const KodowanieSplotoweApp({super.key});

  @override
  Widget build(BuildContext context) {
    const tlo = Color(0xFF0B0F14);
    const powierzchnia = Color(0xFF121820);
    const akcent = Color(0xFF00C2A8);

    final colorScheme = ColorScheme.fromSeed(
      seedColor: akcent,
      brightness: Brightness.dark,
      surface: powierzchnia,
    );

    return MaterialApp(
      title: 'Kodowanie splotowe',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: tlo,
        cardTheme: CardThemeData(
          color: powierzchnia,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: const Color(0xFF0E141C),
          foregroundColor: colorScheme.onSurface,
          centerTitle: false,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.black.withValues(alpha: 0.25),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
        sliderTheme: const SliderThemeData(
          trackHeight: 4,
        ),
        tabBarTheme: TabBarThemeData(
          indicatorColor: akcent,
          labelColor: akcent,
          unselectedLabelColor: Colors.white54,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}