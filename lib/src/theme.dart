import 'package:flutter/material.dart';

abstract final class FatlaColors {
  static const primary = Color(0xFF7C2D12);
  static const onPrimary = Colors.white;
  static const accent = Color(0xFFA16207);
  static const background = Color(0xFFFAF7F2);
  static const surface = Colors.white;
  static const text = Color(0xFF2E201A);
  static const mutedText = Color(0xFF655A54);
  static const border = Color(0xFFE8DED4);
  static const pending = Color(0xFF8A5508);
  static const progress = Color(0xFF7C2D12);
  static const ready = Color(0xFF216345);
  static const delivered = Color(0xFF475569);
}

ThemeData buildFatlaTheme() {
  const colors = ColorScheme.light(
    primary: FatlaColors.primary,
    onPrimary: FatlaColors.onPrimary,
    secondary: FatlaColors.accent,
    onSecondary: Colors.white,
    surface: FatlaColors.surface,
    onSurface: FatlaColors.text,
    error: Color(0xFFB3261E),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: FatlaColors.background,
    appBarTheme: const AppBarTheme(
      backgroundColor: FatlaColors.background,
      foregroundColor: FatlaColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: FatlaColors.text,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: FatlaColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: FatlaColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: FatlaColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: FatlaColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: FatlaColors.primary, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: FatlaColors.primary,
      foregroundColor: FatlaColors.onPrimary,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: FatlaColors.background,
      showDragHandle: true,
    ),
  );
}
