import 'package:flutter/material.dart';

/// Paleta alineada con `ERP_Restaurante_API/static/css/style.css` (:root).
class AppTheme {
  static const Color rcPrimary = Color(0xFF0D4F4F);
  static const Color rcPrimaryLight = Color(0xFF1A5F5F);
  static const Color rcPrimaryDark = Color(0xFF0A3F3F);
  static const Color rcAccent = Color(0xFF6B4423);
  static const Color rcAccentHover = Color(0xFF5A3820);
  static const Color rcBg = Color(0xFFF0F5F5);
  static const Color rcCard = Color(0xFFFFFFFF);
  static const Color rcText = Color(0xFF0D4F4F);
  static const Color rcTextMuted = Color(0xFF2D6A6A);
  static const Color rcBorder = Color(0xFFC5D9D9);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: rcPrimary,
      brightness: Brightness.light,
    ).copyWith(
      primary: rcPrimary,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFCEE5E5),
      onPrimaryContainer: rcPrimary,
      secondary: rcAccent,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFEDE4DB),
      onSecondaryContainer: rcAccentHover,
      tertiary: rcPrimaryLight,
      onTertiary: Colors.white,
      surface: rcBg,
      onSurface: rcText,
      onSurfaceVariant: rcTextMuted,
      outline: rcBorder,
      outlineVariant: rcBorder,
      surfaceContainerHighest: rcCard,
      surfaceContainerHigh: const Color(0xFFE8F0F0),
      surfaceContainer: const Color(0xFFE5EEEE),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: rcBg,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: rcPrimary,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: rcCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: rcBorder.withValues(alpha: 0.6)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: rcCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: rcBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: rcBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: rcPrimaryLight, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: rcAccent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: rcPrimary,
          side: const BorderSide(color: rcBorder),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return Colors.white;
            return rcText;
          }),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return rcPrimary;
            return rcCard;
          }),
          side: WidgetStateProperty.all(BorderSide(color: rcBorder)),
        ),
      ),
    );
  }
}
