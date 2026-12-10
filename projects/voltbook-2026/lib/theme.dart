import 'package:flutter/material.dart';

class VoltTheme {
  static const bg = Color(0xFF080B12);
  static const panel = Color(0xFF111824);
  static const panel2 = Color(0xFF172232);
  static const border = Color(0xFF263447);
  static const text = Color(0xFFF3F6FC);
  static const muted = Color(0xFF9BA9BA);
  static const accent = Color(0xFF8B9BFF);
  static const cyan = Color(0xFF63E2D2);

  static ThemeData dark() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(primary: accent, secondary: cyan, surface: panel),
    appBarTheme: const AppBarTheme(backgroundColor: bg, foregroundColor: text, elevation: 0),
    cardTheme: CardThemeData(
      color: panel, elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: border)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: panel2,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: border)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: panel, indicatorColor: accent.withOpacity(.2),
      labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
    ),
  );
}
