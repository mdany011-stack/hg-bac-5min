import 'package:flutter/material.dart';

class HgColors {
  HgColors._();
  static const green = Color(0xFF0F3D2E);
  static const greenMid = Color(0xFF1F6B4A);
  static const sand = Color(0xFFF4EDE0);
  static const cream = Color(0xFFFFFBF4);
  static const terracotta = Color(0xFFC45C26);
  static const ink = Color(0xFF1A1A1A);
  static const muted = Color(0xFF5C5C5C);
}

ThemeData hgTheme({required bool arabic}) {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: HgColors.green,
      brightness: Brightness.light,
      primary: HgColors.green,
      secondary: HgColors.terracotta,
      surface: HgColors.cream,
    ),
    scaffoldBackgroundColor: HgColors.sand,
    fontFamily: arabic ? 'sans-serif' : 'sans-serif',
    appBarTheme: const AppBarTheme(
      backgroundColor: HgColors.green,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: HgColors.green,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: HgColors.ink,
      displayColor: HgColors.ink,
    ),
  );
}
