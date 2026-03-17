import 'package:flutter/material.dart';

class IqsTheme {
  static const primary = Color(0xFF6687FC);
  static const secondary = Color(0xFF0EA5E9);
  static const background = Color(0xFF020617);
  static const surface = Color(0xFF0A0F1E);
  static const surfaceCard = Color(0xFF0D1526);
  static const onSurface = Color(0xFFF3F6E7);
  static const muted = Color(0xFF9CA3AF);
  static const border = Color(0xFF1F2937);

  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
    ).copyWith(
      primary: primary,
      secondary: secondary,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: muted,
      outline: border,
      surfaceTint: Colors.transparent,
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    cardTheme: const CardThemeData(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: surfaceCard,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: border),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      indicatorColor: primary.withAlpha(50),
    ),
    dividerTheme: const DividerThemeData(color: border),
    chipTheme: ChipThemeData(
      backgroundColor: surfaceCard,
      side: const BorderSide(color: border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );
}
