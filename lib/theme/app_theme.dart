import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFF1B1A17);
  static const Color surface = Color(0xFF2A2722);
  static const Color lightSquare = Color(0xFFF0D9B5);
  static const Color darkSquare = Color(0xFF7A5A3A);
  static const Color selected = Color(0xFF2E7D32);
  static const Color legal = Color(0xFFF9A825);
  static const Color lastMove = Color(0xFF6D8F4A);
  static const Color whitePiece = Color(0xFFF5F1E8);
  static const Color whitePieceEdge = Color(0xFFB8A88A);
  static const Color blackPiece = Color(0xFF3A2F28);
  static const Color blackPieceEdge = Color(0xFF1A1411);
  static const Color accent = Color(0xFFE0B15A);

  static ThemeData theme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accent,
        surface: surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: Color(0xFFF5F1E8),
        centerTitle: true,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Color(0xFF1B1A17),
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      useMaterial3: true,
    );
  }
}
