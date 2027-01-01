import 'package:flutter/material.dart';

/// Clinical Botanics & Modern Wellness Color System
/// Designed for Dr. Maha Pharmacy (صيدلية د. مها أحمد سليمان)
class AppColors {
  AppColors._();

  // Primary Botanics & Forest Greens
  static const Color primary = Color(0xFF004230);
  static const Color primaryContainer = Color(0xFF105B45);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryFixed = Color(0xFFABF1D4);
  static const Color primaryFixedDim = Color(0xFF90D4B8);
  static const Color onPrimaryFixed = Color(0xFF002116);
  static const Color onPrimaryContainer = Color(0xFF8CD1B4);

  // Secondary Clinical Mint & Sage
  static const Color secondary = Color(0xFF3D6751);
  static const Color secondaryContainer = Color(0xFFBCEACE);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onSecondaryContainer = Color(0xFF416B55);
  static const Color secondaryFixed = Color(0xFFBFEDD1);
  static const Color secondaryFixedDim = Color(0xFFA4D1B6);
  static const Color onSecondaryFixed = Color(0xFF002113);

  // Tertiary Energetic Modern Lime Accents
  static const Color tertiary = Color(0xFF333E00);
  static const Color tertiaryContainer = Color(0xFF485600);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryFixed = Color(0xFFD6ED73);
  static const Color tertiaryFixedDim = Color(0xFFBBD15A);
  static const Color onTertiaryFixed = Color(0xFF181E00);
  static const Color onTertiaryFixedVariant = Color(0xFF3F4C00);

  // Backgrounds & Alabaster Canvas
  static const Color background = Color(0xFFFFFFFF);
  static const Color onBackground = Color(0xFF1A1C1A);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDim = Color(0xFFE6E8EA);
  static const Color surfaceBright = Color(0xFFFFFFFF);

  // Container Elevations
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF7F8F9);
  static const Color surfaceContainer = Color(0xFFF0F2F4);
  static const Color surfaceContainerHigh = Color(0xFFE9ECEF);
  static const Color surfaceContainerHighest = Color(0xFFE2E5E8);

  // Typography & Content
  static const Color onSurface = Color(0xFF17191B);

  // The exact magenta of the logo artwork, sampled from the source file.
  static const Color brandMagenta = Color(0xFFDC07AF);
  static const Color onBrandMagenta = Color(0xFFFFFFFF);

  // Alias used by shared widgets: the brand colour, and the 1px card edge.
  static const Color accent = primary;
  static const Color hairline = Color(0xFFE2E5E8);
  static const Color onSurfaceVariant = Color(0xFF525A63);
  static const Color outline = Color(0xFF8A9099);
  static const Color outlineVariant = Color(0xFFDDE1E5);

  // Feedback & Status
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);
  static const Color success = Color(0xFF1B8755);
  static const Color warning = Color(0xFFD97706);

  // Soft Tinted Shadows
  static const Color shadowTint = Color(0x12105B45);
  static const Color shadowAmbient = Color(0x0A004230);

  // Dark Mode Tokens (Deep Botanical Night System)
  static const Color darkBackground = Color(0xFF0F1A15);
  static const Color darkOnBackground = Color(0xFFE2E9E4);
  static const Color darkSurface = Color(0xFF13221B);
  static const Color darkOnSurface = Color(0xFFE2E9E4);
  static const Color darkOnSurfaceVariant = Color(0xFFAAB8B0);
  static const Color darkOutline = Color(0xFF7A8D83);
  static const Color darkOutlineVariant = Color(0xFF2E4338);

  static const Color darkSurfaceContainerLowest = Color(0xFF172B22);
  static const Color darkSurfaceContainerLow = Color(0xFF1B3228);
  static const Color darkSurfaceContainer = Color(0xFF203B2F);
  static const Color darkSurfaceContainerHigh = Color(0xFF264638);
  static const Color darkSurfaceContainerHighest = Color(0xFF2E5242);

  static const Color darkPrimary = Color(0xFF4EE3A5);
  static const Color darkOnPrimary = Color(0xFF003827);
  static const Color darkPrimaryContainer = Color(0xFF00523C);
  static const Color darkOnPrimaryContainer = Color(0xFFABF1D4);

  static const Color darkSecondary = Color(0xFFA7D5BD);
  static const Color darkOnSecondary = Color(0xFF123825);
  static const Color darkSecondaryContainer = Color(0xFF264F3B);
  static const Color darkOnSecondaryContainer = Color(0xFFC3F1D8);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF004230), Color(0xFF105B45)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroMeshGradient = LinearGradient(
    colors: [Color(0xFF17181A), Color(0xFF202124), Color(0xFF2A2B2F)],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );

  static const LinearGradient limeAccentGradient = LinearGradient(
    colors: [Color(0xFFD6ED73), Color(0xFFBBD15A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

