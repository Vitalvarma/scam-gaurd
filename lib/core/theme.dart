import 'package:flutter/material.dart';

class AppTheme {
  static const bg = Color(0xFF080E19);
  static const surface = Color(0xFF111B2B);
  static const surface2 = Color(0xFF172438);
  static const mint = Color(0xFF54E0B5);
  static const muted = Color(0xFF8B9BB0);
  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark, scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(primary: mint, secondary: Color(0xFF7C8CFF), surface: surface, error: Color(0xFFFF657A)),
    useMaterial3: true, fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(backgroundColor: bg, elevation: 0, centerTitle: false),
    cardTheme: CardTheme(color: surface, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: surface2, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
  );
}
