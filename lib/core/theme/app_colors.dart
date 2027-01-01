import 'package:flutter/material.dart';

/// Dr. Maha Pharmacy — quiet dark system.
///
/// One brand colour, no gradients, no glows, no decorative shadows. Depth comes
/// from hairlines and a single frosted card. The token names are unchanged so
/// every existing screen keeps compiling; only the values moved.
class AppColors {
  AppColors._();

  // ---- Brand accent: the pharmacy green, and the only accent in the app ----
  static const Color accent = Color(0xFF4EE3A5);
  static const Color onAccent = Color(0xFF04120C);

  // Kept under their old names because screens reference them.
  static const Color primary = accent;
  static const Color onPrimary = onAccent;
  static const Color primaryContainer = Color(0xFF0E2A20);
  static const Color onPrimaryContainer = Color(0xFF9FF0CB);
  static const Color primaryFixed = Color(0xFF4EE3A5);
  static const Color primaryFixedDim = Color(0xFF2FBF87);
  static const Color onPrimaryFixed = Color(0xFF04120C);
  static const Color onPrimaryFixedVariant = Color(0xFF0B5B41);

  // Secondary reads as muted text, never as a second accent.
  static const Color secondary = Color(0xFF8A8A92);
  static const Color secondaryContainer = Color(0xFF16171C);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color onSecondaryContainer = Color(0xFFB9B9C0);
  static const Color secondaryFixed = Color(0xFF1B1C22);
  static const Color secondaryFixedDim = Color(0xFF22242A);
  static const Color onSecondaryFixed = Color(0xFFE8E8EC);

  // Tertiary is reserved for the accent's quiet sibling (badges, ticks).
  static const Color tertiary = accent;
  static const Color tertiaryContainer = Color(0xFF10241C);
  static const Color onTertiary = onAccent;
  static const Color tertiaryFixed = accent;
  static const Color tertiaryFixedDim = Color(0xFF2FBF87);
  static const Color onTertiaryFixed = onAccent;
  static const Color onTertiaryFixedVariant = Color(0xFF0B5B41);

  // ---- Surfaces: near-black page, stepping cards, hairline separators ----
  static const Color background = Color(0xFF060608);
  static const Color surface = Color(0xFF060608);
  static const Color surfaceDim = Color(0xFF0A0A0D);
  static const Color surfaceBright = Color(0xFF16171C);

  static const Color surfaceContainerLowest = Color(0xFF0C0D11);
  static const Color surfaceContainerLow = Color(0xFF101116);
  static const Color surfaceContainer = Color(0xFF121319);
  static const Color surfaceContainerHigh = Color(0xFF16171C);
  static const Color surfaceContainerHighest = Color(0xFF1B1D24);

  // ---- Content ----
  static const Color onBackground = Color(0xFFF5F6F7);
  static const Color onSurface = Color(0xFFF5F6F7);
  static const Color onSurfaceVariant = Color(0xFF8A8A92);
  static const Color outline = Color(0xFF6E7078);
  static const Color outlineVariant = Color(0xFF22242A);

  // ---- Feedback ----
  static const Color error = Color(0xFFFF6B6B);
  static const Color onError = Color(0xFF1A0505);
  static const Color errorContainer = Color(0xFF2A1214);
  static const Color onErrorContainer = Color(0xFFFFB4B4);
  static const Color success = Color(0xFF4EE3A5);
  static const Color warning = Color(0xFFE0B15C);

  // ---- Legacy role aliases kept so older screens still compile ----
  static const Color onSurfaceFixed = onSurface;
  static const Color onSurfaceFixedDim = onSurfaceVariant;
  static const Color onSurfaceContainer = onSurface;
  static const Color onSurfaceContainerHigh = onSurface;
  static const Color surfaceContainerFixed = surfaceContainer;
  static const Color surfaceFixed = surface;
  static const Color surfaceFixedDim = surfaceDim;

  // ---- Depth: hairlines only, so every existing BoxShadow disappears ----
  static const Color shadowTint = Color(0x00000000);
  static const Color shadowAmbient = Color(0x00000000);
  static const Color hairline = Color(0xFF22242A);

  // Frosted card fill (used with a BackdropFilter).
  static const Color glass = Color(0xFF101116);
  static const Color glassEdge = Color(0xFF2A2C33);

  // ---- Dark aliases: the app is dark only now, so these mirror the above ----
  static const Color darkBackground = background;
  static const Color darkOnBackground = onBackground;
  static const Color darkSurface = surface;
  static const Color darkOnSurface = onSurface;
  static const Color darkOnSurfaceVariant = onSurfaceVariant;
  static const Color darkOutline = outline;
  static const Color darkOutlineVariant = outlineVariant;
  static const Color darkSurfaceContainerLowest = surfaceContainerLowest;
  static const Color darkSurfaceContainerLow = surfaceContainerLow;
  static const Color darkSurfaceContainer = surfaceContainer;
  static const Color darkSurfaceContainerHigh = surfaceContainerHigh;
  static const Color darkSurfaceContainerHighest = surfaceContainerHighest;
  static const Color darkPrimary = accent;
  static const Color darkOnPrimary = onAccent;
  static const Color darkPrimaryContainer = primaryContainer;
  static const Color darkOnPrimaryContainer = onPrimaryContainer;
  static const Color darkSecondary = secondary;
  static const Color darkOnSecondary = onSecondary;
  static const Color darkSecondaryContainer = secondaryContainer;
  static const Color darkOnSecondaryContainer = onSecondaryContainer;

  // ---- Gradients are gone by rule; these stay as flat fills so old call
  // sites keep working and render as solid surfaces.
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [surfaceContainerLowest, surfaceContainerLowest],
  );

  static const LinearGradient heroMeshGradient = LinearGradient(
    colors: [surfaceContainerLowest, surfaceContainerLowest],
  );

  static const LinearGradient limeAccentGradient = LinearGradient(
    colors: [accent, accent],
  );
}
