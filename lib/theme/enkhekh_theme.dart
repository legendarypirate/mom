import 'package:flutter/material.dart';

enum BabyTheme { unknown, girl, boy }

class EnkhekhColors {
  const EnkhekhColors({
    required this.primary,
    required this.strong,
    required this.soft,
    required this.soft2,
    required this.accent,
    required this.ink,
    required this.sub,
    required this.line,
    required this.bg,
    required this.artOrb,
    required this.artDress1,
    required this.artDress2,
    required this.artHeart,
  });

  final Color primary;
  final Color strong;
  final Color soft;
  final Color soft2;
  final Color accent;
  final Color ink;
  final Color sub;
  final Color line;
  final Color bg;
  final Color artOrb;
  final Color artDress1;
  final Color artDress2;
  final Color artHeart;

  static const paper = Color(0xFFFFFFFF);
  static const success = Color(0xFF3A9B80);
  static const danger = Color(0xFFC95E64);

  factory EnkhekhColors.of(BabyTheme theme) {
    switch (theme) {
      case BabyTheme.girl:
        return const EnkhekhColors(
          primary: Color(0xFFD779A0),
          strong: Color(0xFFB74C7B),
          soft: Color(0xFFFFE8F1),
          soft2: Color(0xFFFFF4F8),
          accent: Color(0xFFF6BFD2),
          ink: Color(0xFF342A3A),
          sub: Color(0xFF8D8291),
          line: Color(0xFFF5E8EE),
          bg: Color(0xFFFFF9FC),
          artOrb: Color(0xFFFBD1E1),
          artDress1: Color(0xFFCB7096),
          artDress2: Color(0xFFF5A6BD),
          artHeart: Color(0xFFD45F8B),
        );
      case BabyTheme.boy:
        return const EnkhekhColors(
          primary: Color(0xFF74A9D7),
          strong: Color(0xFF437BA7),
          soft: Color(0xFFE7F4FF),
          soft2: Color(0xFFF4FAFF),
          accent: Color(0xFFC0E2F9),
          ink: Color(0xFF342A3A),
          sub: Color(0xFF8D8291),
          line: Color(0xFFE9F1F8),
          bg: Color(0xFFF8FBFF),
          artOrb: Color(0xFFD8EDFF),
          artDress1: Color(0xFF7AADD2),
          artDress2: Color(0xFFAED7ED),
          artHeart: Color(0xFF709FCB),
        );
      case BabyTheme.unknown:
        return const EnkhekhColors(
          primary: Color(0xFFCF799D),
          strong: Color(0xFFAF587F),
          soft: Color(0xFFFFE9F0),
          soft2: Color(0xFFFFF4F7),
          accent: Color(0xFFF3C4D3),
          ink: Color(0xFF342A3A),
          sub: Color(0xFF8D8291),
          line: Color(0xFFF4EAF0),
          bg: Color(0xFFFFFAFC),
          artOrb: Color(0xFFFBD8E7),
          artDress1: Color(0xFFD7809D),
          artDress2: Color(0xFFF1A7BA),
          artHeart: Color(0xFFE7799A),
        );
    }
  }

  ThemeData material() {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      secondary: strong,
      surface: paper,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      fontFamily: null,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF2A2732),
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
