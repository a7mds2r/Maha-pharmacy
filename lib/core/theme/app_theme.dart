import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  /// Shared corner radii, so a chip and a card never drift apart.
  static const double radiusChip = 999;
  static const double radiusCard = 20;

  static ThemeData lightTheme(String languageCode) {
    final bool isArabic = languageCode == 'ar';

    // Bi-directional font family selection
    TextTheme baseTextTheme(TextTheme base) {
      if (isArabic) {
        return base.apply(fontFamily: 'IBMPlexSansArabic');
      }
      return base.apply(fontFamily: 'IBMPlexSansArabic');
    }

    final ThemeData base = ThemeData.light(useMaterial3: true);

    return base.copyWith(
      // Tiles inherit their text colours explicitly; the default was leaving
      // secondary rows fainter than the cards they sit in.
      listTileTheme: const ListTileThemeData(
        textColor: AppColors.onSurface,
        iconColor: AppColors.onSurfaceVariant,
      ),
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        onPrimaryContainer: AppColors.onPrimaryContainer,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
        secondaryContainer: AppColors.secondaryContainer,
        onSecondaryContainer: AppColors.onSecondaryContainer,
        tertiary: AppColors.tertiary,
        onTertiary: AppColors.onTertiary,
        tertiaryContainer: AppColors.tertiaryContainer,
        onTertiaryContainer: AppColors.tertiaryFixed,
        error: AppColors.error,
        onError: AppColors.onError,
        errorContainer: AppColors.errorContainer,
        onErrorContainer: AppColors.onErrorContainer,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        onSurfaceVariant: AppColors.onSurfaceVariant,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
      ),
      textTheme: baseTextTheme(base.textTheme).copyWith(
        displayLarge: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 32,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
          letterSpacing: isArabic ? 0 : -0.5,
          height: isArabic ? 1.4 : 1.2,
        ),
        headlineLarge: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
          letterSpacing: isArabic ? 0 : -0.3,
          height: isArabic ? 1.4 : 1.25,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
          height: isArabic ? 1.4 : 1.3,
        ),
        titleLarge: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
          height: isArabic ? 1.35 : 1.3,
        ),
        titleMedium: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
          height: isArabic ? 1.35 : 1.3,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 15,
          fontWeight: FontWeight.w400,
          color: AppColors.onSurface,
          height: isArabic ? 1.5 : 1.4,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.onSurfaceVariant,
          height: isArabic ? 1.45 : 1.4,
        ),
        bodySmall: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.onSurfaceVariant,
          height: isArabic ? 1.4 : 1.3,
        ),
        labelLarge: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
          height: isArabic ? 1.3 : 1.2,
        ),
        labelMedium: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurfaceVariant,
          letterSpacing: isArabic ? 0 : 0.2,
        ),
        labelSmall: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurfaceVariant,
          letterSpacing: isArabic ? 0 : 0.3,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.primary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: Color(0x0F17231E),
            width: 1,
          ),
        ),
        shadowColor: AppColors.shadowTint,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandMagenta,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'IBM Plex Sans',
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'IBM Plex Sans',
          ),
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: Color(0x33004230),
        selectionHandleColor: AppColors.primary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(
          fontFamily: 'IBMPlexSansArabic', color: Color(0xFF6B7770),
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: const TextStyle(
          fontFamily: 'IBMPlexSansArabic', color: Color(0xFF17231E),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        floatingLabelStyle: const TextStyle(
          fontFamily: 'IBMPlexSansArabic', color: AppColors.primary,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Color(0x2817231E),
            width: 1.2,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: Color(0x2817231E),
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 2.0,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 1.5,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.surfaceContainerHigh,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF105B45),
        contentTextStyle: const TextStyle(
          fontFamily: 'IBMPlexSansArabic', color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  static ThemeData darkTheme(String languageCode) {
    final bool isArabic = languageCode == 'ar';

    TextTheme baseTextTheme(TextTheme base) {
      if (isArabic) {
        return base.apply(fontFamily: 'IBMPlexSansArabic');
      }
      return base.apply(fontFamily: 'IBMPlexSansArabic');
    }

    final ThemeData base = ThemeData.dark(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: AppColors.darkPrimary,
        onPrimary: AppColors.darkOnPrimary,
        primaryContainer: AppColors.darkPrimaryContainer,
        onPrimaryContainer: AppColors.darkOnPrimaryContainer,
        secondary: AppColors.darkSecondary,
        onSecondary: AppColors.darkOnSecondary,
        secondaryContainer: AppColors.darkSecondaryContainer,
        onSecondaryContainer: AppColors.darkOnSecondaryContainer,
        tertiary: AppColors.tertiaryFixed,
        onTertiary: AppColors.onTertiaryFixed,
        tertiaryContainer: AppColors.tertiaryContainer,
        onTertiaryContainer: AppColors.tertiaryFixed,
        error: AppColors.error,
        onError: AppColors.onError,
        errorContainer: AppColors.errorContainer,
        onErrorContainer: AppColors.onErrorContainer,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkOnSurface,
        onSurfaceVariant: AppColors.darkOnSurfaceVariant,
        outline: AppColors.darkOutline,
        outlineVariant: AppColors.darkOutlineVariant,
      ),
      textTheme: baseTextTheme(base.textTheme).copyWith(
        displayLarge: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 32,
          fontWeight: FontWeight.w700,
          color: AppColors.darkOnSurface,
          letterSpacing: isArabic ? 0 : -0.5,
          height: isArabic ? 1.4 : 1.2,
        ),
        headlineLarge: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.darkOnSurface,
          letterSpacing: isArabic ? 0 : -0.3,
          height: isArabic ? 1.4 : 1.25,
        ),
        headlineMedium: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.darkOnSurface,
          height: isArabic ? 1.4 : 1.3,
        ),
        titleLarge: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.darkOnSurface,
          height: isArabic ? 1.35 : 1.3,
        ),
        titleMedium: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.darkOnSurface,
          height: isArabic ? 1.35 : 1.3,
        ),
        bodyLarge: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 15,
          fontWeight: FontWeight.w400,
          color: AppColors.darkOnSurface,
          height: isArabic ? 1.5 : 1.4,
        ),
        bodyMedium: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.darkOnSurfaceVariant,
          height: isArabic ? 1.45 : 1.4,
        ),
        bodySmall: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.darkOnSurfaceVariant,
          height: isArabic ? 1.4 : 1.3,
        ),
        labelLarge: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.darkOnSurface,
          height: isArabic ? 1.3 : 1.2,
        ),
        labelMedium: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.darkOnSurfaceVariant,
          letterSpacing: isArabic ? 0 : 0.2,
        ),
        labelSmall: TextStyle(
          fontFamily: 'IBMPlexSansArabic', fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.darkOnSurfaceVariant,
          letterSpacing: isArabic ? 0 : 0.3,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.darkPrimary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(
            color: Color(0x334EE3A5),
            width: 1,
          ),
        ),
        shadowColor: Colors.black26,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandMagenta,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'IBM Plex Sans',
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.darkPrimary,
          minimumSize: const Size.fromHeight(50),
          side: const BorderSide(color: AppColors.darkPrimary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : 'IBM Plex Sans',
          ),
        ),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.darkPrimary,
        selectionColor: Color(0x5560DBAF),
        selectionHandleColor: AppColors.darkPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceContainerLowest,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(
          fontFamily: 'IBMPlexSansArabic', color: AppColors.darkOutline,
          fontSize: 14,
        ),
        labelStyle: const TextStyle(
          fontFamily: 'IBMPlexSansArabic', color: AppColors.darkOnSurface,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.darkOutlineVariant,
            width: 1.2,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.darkOutlineVariant,
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.darkPrimary,
            width: 2.0,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 1.5,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkOutlineVariant,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF105B45),
        contentTextStyle: const TextStyle(
          fontFamily: 'IBMPlexSansArabic', color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}

