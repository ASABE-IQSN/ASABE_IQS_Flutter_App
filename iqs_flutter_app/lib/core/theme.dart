import 'package:flutter/material.dart';

class IqsTheme {
  static const _green = Color(0xFF2E7D32);

  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    colorSchemeSeed: _green,
    appBarTheme: const AppBarTheme(centerTitle: false),
    cardTheme: const CardThemeData(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: _green.withAlpha(60),
    ),
  );
}
