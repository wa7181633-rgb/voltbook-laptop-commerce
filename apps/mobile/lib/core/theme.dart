import 'package:flutter/material.dart';

class VoltBookTheme {
  static const Color primary = Color(0xFF527BFF);
  static const Color cyan = Color(0xFF48D9E8);
  static const Color emerald = Color(0xFF21C58E);
  static const Color amber = Color(0xFFF5B84B);
  static const Color rose = Color(0xFFF16B83);
  static const Color darkBg = Color(0xFF080D18);
  static const Color darkSurface = Color(0xFF111A2A);
  static const Color darkElevated = Color(0xFF172338);
  static const Color darkBorder = Color(0xFF26344B);
  static const Color lightBg = Color(0xFFF4F7FC);
  static const Color lightBorder = Color(0xFFE2E8F2);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFF527BFF), Color(0xFF397EEB), Color(0xFF35C6D8)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );

  static ThemeData dark() => _build(Brightness.dark);
  static ThemeData light() => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final bg = dark ? darkBg : lightBg;
    final surface = dark ? darkSurface : Colors.white;
    final border = dark ? darkBorder : lightBorder;
    final fg = dark ? const Color(0xFFF4F7FF) : const Color(0xFF172033);
    final muted = dark ? const Color(0xFF9AA9C0) : const Color(0xFF64748B);
    return ThemeData(
      useMaterial3: true, brightness: brightness, scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: primary, brightness: brightness,
        primary: primary, secondary: cyan, surface: surface),
      appBarTheme: AppBarTheme(backgroundColor: bg, foregroundColor: fg,
        elevation: 0, scrolledUnderElevation: 0, centerTitle: false,
        titleTextStyle: TextStyle(color: fg, fontSize: 19,
          fontWeight: FontWeight.w900, letterSpacing: -0.4)),
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
        bodyColor: fg, displayColor: fg),
      cardTheme: CardTheme(color: surface, elevation: 0, margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: border))),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: surface, hintStyle: TextStyle(color: muted, fontSize: 13),
        prefixIconColor: muted, contentPadding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide(color: border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(17),
          borderSide: BorderSide(color: border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: primary, width: 1.5))),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
        backgroundColor: primary, foregroundColor: Colors.white,
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800))),
      snackBarTheme: SnackBarThemeData(behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
      dividerColor: border,
    );
  }
}