import 'package:flutter/material.dart';

class SpelloraColors {
  // Light palette — warm editorial paper + botanical teal + terracotta amber
  static const Color lightBackground = Color(0xFFFAF7F2);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF2ECE2);
  static const Color lightBorder = Color(0xFFE6DDD0);
  static const Color lightText = Color(0xFF1B2430);
  static const Color lightTextMuted = Color(0xFF667080);

  // Dark palette — deep slate ink + sage teal
  static const Color darkBackground = Color(0xFF111720);
  static const Color darkSurface = Color(0xFF1A222E);
  static const Color darkSurfaceAlt = Color(0xFF232D3D);
  static const Color darkBorder = Color(0xFF2D3849);
  static const Color darkText = Color(0xFFF3EEE5);
  static const Color darkTextMuted = Color(0xFFA0AABB);

  // Brand & semantic colors
  static const Color primaryLight = Color(0xFF1A7F72);
  static const Color primaryDark = Color(0xFF4AC0AD);
  static const Color accentAmber = Color(0xFFD97736);
  static const Color accentAmberDark = Color(0xFFF09A5E);
  static const Color danger = Color(0xFFC84B4B);
  static const Color dangerDark = Color(0xFFE57373);
  static const Color success = Color(0xFF1F8A5B);
  static const Color successDark = Color(0xFF56C291);
  static const Color indigo = Color(0xFF475B9E);
}

class SpelloraTheme {
  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: SpelloraColors.primaryLight,
      onPrimary: Colors.white,
      secondary: SpelloraColors.accentAmber,
      onSecondary: Colors.white,
      error: SpelloraColors.danger,
      onError: Colors.white,
      surface: SpelloraColors.lightSurface,
      onSurface: SpelloraColors.lightText,
      surfaceContainerHighest: SpelloraColors.lightSurfaceAlt,
      onSurfaceVariant: SpelloraColors.lightTextMuted,
      outline: SpelloraColors.lightBorder,
      outlineVariant: SpelloraColors.lightBorder,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: SpelloraColors.lightBackground,
      cardBg: SpelloraColors.lightSurface,
      borderColor: SpelloraColors.lightBorder,
      textPrimary: SpelloraColors.lightText,
      textMuted: SpelloraColors.lightTextMuted,
    );
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: SpelloraColors.primaryDark,
      onPrimary: Color(0xFF0B2320),
      secondary: SpelloraColors.accentAmberDark,
      onSecondary: Color(0xFF2B1608),
      error: SpelloraColors.dangerDark,
      onError: Color(0xFF2E0D0D),
      surface: SpelloraColors.darkSurface,
      onSurface: SpelloraColors.darkText,
      surfaceContainerHighest: SpelloraColors.darkSurfaceAlt,
      onSurfaceVariant: SpelloraColors.darkTextMuted,
      outline: SpelloraColors.darkBorder,
      outlineVariant: SpelloraColors.darkBorder,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBg: SpelloraColors.darkBackground,
      cardBg: SpelloraColors.darkSurface,
      borderColor: SpelloraColors.darkBorder,
      textPrimary: SpelloraColors.darkText,
      textMuted: SpelloraColors.darkTextMuted,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBg,
    required Color cardBg,
    required Color borderColor,
    required Color textPrimary,
    required Color textMuted,
  }) {
    final isDark = colorScheme.brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: borderColor),
        ),
      ),
      dividerTheme: DividerThemeData(color: borderColor, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? SpelloraColors.darkSurfaceAlt : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        hintStyle: TextStyle(color: textMuted, fontWeight: FontWeight.w400),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          side: BorderSide(color: borderColor, width: 1.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerHighest,
        selectedColor: colorScheme.primary.withValues(alpha: 0.16),
        side: BorderSide(color: borderColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: TextStyle(
          color: textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardBg,
        elevation: 0,
        height: 68,
        indicatorColor: colorScheme.primary.withValues(alpha: isDark ? 0.22 : 0.13),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? colorScheme.primary : textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? colorScheme.primary : textMuted,
            size: 24,
          );
        }),
      ),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          color: textPrimary,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
          height: 1.15,
        ),
        headlineSmall: TextStyle(
          color: textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: textPrimary,
          fontSize: 15,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          color: textMuted,
          fontSize: 14,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          color: textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
