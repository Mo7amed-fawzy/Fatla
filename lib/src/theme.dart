import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themePreferenceKey = 'fatla_theme_mode';
final fatlaThemeMode = ValueNotifier<ThemeMode>(ThemeMode.light);
final _preferences = SharedPreferencesAsync();

Future<void> loadFatlaTheme() async {
  final saved = await _preferences.getString(_themePreferenceKey);
  fatlaThemeMode.value = saved == 'dark' ? ThemeMode.dark : ThemeMode.light;
}

Future<void> setFatlaThemeMode(ThemeMode mode) async {
  fatlaThemeMode.value = mode;
  await _preferences.setString(
    _themePreferenceKey,
    mode == ThemeMode.dark ? 'dark' : 'light',
  );
}

abstract final class FatlaColors {
  static const primary = Color(0xFF7C2D12);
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

ThemeData buildFatlaTheme({Brightness brightness = Brightness.light}) {
  final dark = brightness == Brightness.dark;
  final background = dark ? const Color(0xFF1B100D) : FatlaColors.background;
  final surface = dark ? const Color(0xFF2A1914) : FatlaColors.surface;
  final text = dark ? const Color(0xFFF9EFE4) : FatlaColors.text;
  final muted = dark ? const Color(0xFFD7BFB0) : FatlaColors.mutedText;
  final border = dark ? const Color(0xFF634438) : FatlaColors.border;
  final primary = dark ? const Color(0xFFF2B36B) : FatlaColors.primary;
  final onPrimary = dark ? const Color(0xFF32180E) : Colors.white;
  final baseTextTheme = ThemeData(
    useMaterial3: true,
    brightness: brightness,
  ).textTheme.apply(bodyColor: text, displayColor: text);
  final colors = ColorScheme(
    brightness: brightness,
    primary: primary,
    onPrimary: onPrimary,
    primaryContainer: dark ? const Color(0xFF713619) : const Color(0xFFF4E2D3),
    onPrimaryContainer: text,
    secondary: dark ? const Color(0xFFE8B564) : FatlaColors.accent,
    onSecondary: dark ? const Color(0xFF33200A) : Colors.white,
    tertiary: dark ? const Color(0xFF9EDAB8) : FatlaColors.ready,
    onTertiary: dark ? const Color(0xFF153B29) : Colors.white,
    error: dark ? const Color(0xFFFFB4AB) : const Color(0xFFB3261E),
    onError: dark ? const Color(0xFF690005) : Colors.white,
    surface: surface,
    surfaceContainerLow: dark
        ? const Color(0xFF342018)
        : const Color(0xFFFFFBF7),
    onSurface: text,
    onSurfaceVariant: muted,
    outline: border,
    outlineVariant: border,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: background,
    textTheme: baseTextTheme.copyWith(
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(fontSize: 15, height: 1.5),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
    iconTheme: IconThemeData(color: text),
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: text,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: border),
      ),
    ),
    dividerColor: border,
    dividerTheme: DividerThemeData(color: border, thickness: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colors.error, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        foregroundColor: primary,
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        foregroundColor: primary,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    expansionTileTheme: ExpansionTileThemeData(
      iconColor: primary,
      collapsedIconColor: muted,
      textColor: text,
      collapsedTextColor: text,
      shape: const Border(),
      collapsedShape: const Border(),
    ),
    listTileTheme: ListTileThemeData(iconColor: primary, textColor: text),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: dark ? const Color(0xFF4B3025) : FatlaColors.text,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 15),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: onPrimary,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: background,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
  );
}
