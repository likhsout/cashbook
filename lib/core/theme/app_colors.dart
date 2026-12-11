import 'dart:math' as math;

import 'package:flutter/material.dart';

enum MaterialPalette {
  emerald,
  defaultBlue,
  sky,
  teal,
  purple,
  indigo,
  rose,
  orange,
  amber,
  blue,
}

extension MaterialPaletteX on MaterialPalette {
  String get label {
    switch (this) {
      case MaterialPalette.emerald:
        return 'Emerald';
      case MaterialPalette.defaultBlue:
        return 'Default Blue';
      case MaterialPalette.sky:
        return 'Sky Blue';
      case MaterialPalette.teal:
        return 'Teal';
      case MaterialPalette.purple:
        return 'Purple';
      case MaterialPalette.indigo:
        return 'Indigo';
      case MaterialPalette.rose:
        return 'Rose';
      case MaterialPalette.orange:
        return 'Orange';
      case MaterialPalette.amber:
        return 'Amber';
      case MaterialPalette.blue:
        return 'Blue';
    }
  }

  Color get seed {
    switch (this) {
      case MaterialPalette.emerald:
        return const Color(0xFF0F6B4F);
      case MaterialPalette.defaultBlue:
        return const Color(0xFF1A56DB);
      case MaterialPalette.sky:
        return const Color(0xFF0284C7);
      case MaterialPalette.teal:
        return const Color(0xFF0D9488);
      case MaterialPalette.purple:
        return const Color(0xFF7354B4);
      case MaterialPalette.indigo:
        return const Color(0xFF4F46E5);
      case MaterialPalette.rose:
        return const Color(0xFFA94767);
      case MaterialPalette.orange:
        return const Color(0xFFEA580C);
      case MaterialPalette.amber:
        return const Color(0xFF9A6410);
      case MaterialPalette.blue:
        return const Color(0xFF315CBE);
    }
  }

  /// Primary color tailored for Light or Dark mode while maintaining >= 4.5:1
  /// contrast when paired with [AppColors.accessibleForeground].
  Color primaryFor(Brightness brightness) {
    if (brightness == Brightness.dark && this == MaterialPalette.defaultBlue) {
      return const Color(0xFF4F8FF7);
    }
    return seed;
  }
}

/// Curated swatches displayed in the Personalize picker (9 balanced options).
const List<MaterialPalette> kCuratedPalettes = [
  MaterialPalette.emerald,
  MaterialPalette.defaultBlue,
  MaterialPalette.sky,
  MaterialPalette.teal,
  MaterialPalette.purple,
  MaterialPalette.indigo,
  MaterialPalette.rose,
  MaterialPalette.orange,
  MaterialPalette.amber,
];

enum AppBackdrop { plain, mist, skyMist, lavender, oceanDusk }

extension AppBackdropX on AppBackdrop {
  String get label {
    switch (this) {
      case AppBackdrop.plain:
        return 'Solid';
      case AppBackdrop.mist:
        return 'Mist';
      case AppBackdrop.skyMist:
        return 'Sky Mist';
      case AppBackdrop.lavender:
        return 'Lavender';
      case AppBackdrop.oceanDusk:
        return 'Ocean Dusk';
    }
  }

  List<Color> gradientColors(Brightness brightness, {Color? solidBase}) {
    final isDark = brightness == Brightness.dark;
    switch (this) {
      case AppBackdrop.plain:
        final base =
            solidBase ??
            (isDark ? AppColors.darkBackground : AppColors.lightBackground);
        return [base, base];
      case AppBackdrop.mist:
        return isDark
            ? const [Color(0xFF171D23), Color(0xFF1A2422), Color(0xFF1B202A)]
            : const [Color(0xFFF6FAF8), Color(0xFFEAF3EF), Color(0xFFF1F5F8)];
      case AppBackdrop.skyMist:
        return isDark
            ? const [Color(0xFF161C28), Color(0xFF1A2538), Color(0xFF191F2C)]
            : const [Color(0xFFF4F8FF), Color(0xFFE5EFFD), Color(0xFFEEF4FF)];
      case AppBackdrop.lavender:
        return isDark
            ? const [Color(0xFF1C1829), Color(0xFF231D36), Color(0xFF1B1927)]
            : const [Color(0xFFF7F5FC), Color(0xFFECE5FC), Color(0xFFE5DFFA)];
      case AppBackdrop.oceanDusk:
        return isDark
            ? const [Color(0xFF132022), Color(0xFF172B2B), Color(0xFF17202B)]
            : const [Color(0xFFF1FBF8), Color(0xFFE0F4F0), Color(0xFFE9F2FA)];
    }
  }
}

class TonalSurfaceLadder {
  final Color surface;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color outlineVariant;

  const TonalSurfaceLadder({
    required this.surface,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.outlineVariant,
  });
}

class AppColors {
  AppColors._();

  // Default Light Tokens
  static const lightBackground = Color(0xFFFFFFFF);
  static const lightCard = Color(0xFFF1F3F4);
  static const lightSurfaceVariant = Color(0xFFE4E6F0);

  // Default Elevated Slate Dark Tokens
  static const darkBackground = Color(0xFF1E222B);
  static const darkCard = Color(0xFF323846);
  static const darkSurfaceVariant = Color(0xFF454D5E);

  /// Computes WCAG 2.1 contrast ratio between two opaque colors (1.0 .. 21.0).
  static double contrastRatio(Color a, Color b) {
    final l1 = a.computeLuminance();
    final l2 = b.computeLuminance();
    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Returns `#FFFFFF` or deep slate ink (`#081326`) whichever gives higher
  /// contrast on [background].
  static Color accessibleForeground(Color background) {
    const darkInk = Color(0xFF081326);
    const lightInk = Color(0xFFFFFFFF);
    return contrastRatio(darkInk, background) >=
            contrastRatio(lightInk, background)
        ? darkInk
        : lightInk;
  }

  /// Generates the 6-step tonal surface ladder subtly tinted with [primary].
  static TonalSurfaceLadder buildSurfaceLadder({
    required Color primary,
    required Brightness brightness,
    bool oled = false,
  }) {
    if (brightness == Brightness.light) {
      // Page is a soft tinted grey; cards are white so they lift off it.
      return TonalSurfaceLadder(
        surface: Color.alphaBlend(
          primary.withValues(alpha: 0.05),
          const Color(0xFFF0F2F6),
        ),
        surfaceContainerLowest: const Color(0xFFFFFFFF),
        surfaceContainerLow: Color.alphaBlend(
          primary.withValues(alpha: 0.03),
          const Color(0xFFF5F6F9),
        ),
        surfaceContainer: const Color(0xFFFFFFFF),
        surfaceContainerHigh: Color.alphaBlend(
          primary.withValues(alpha: 0.05),
          const Color(0xFFEAEDF2),
        ),
        surfaceContainerHighest: Color.alphaBlend(
          primary.withValues(alpha: 0.07),
          const Color(0xFFE0E4EB),
        ),
        outlineVariant: Color.alphaBlend(
          primary.withValues(alpha: 0.08),
          const Color(0xFFD5D9E3),
        ),
      );
    }

    if (oled) {
      return TonalSurfaceLadder(
        surface: const Color(0xFF000000),
        surfaceContainerLowest: const Color(0xFF0B0D14),
        surfaceContainerLow: Color.alphaBlend(
          primary.withValues(alpha: 0.03),
          const Color(0xFF10131C),
        ),
        surfaceContainer: Color.alphaBlend(
          primary.withValues(alpha: 0.05),
          const Color(0xFF141824),
        ),
        surfaceContainerHigh: Color.alphaBlend(
          primary.withValues(alpha: 0.07),
          const Color(0xFF1E2434),
        ),
        surfaceContainerHighest: Color.alphaBlend(
          primary.withValues(alpha: 0.09),
          const Color(0xFF283044),
        ),
        outlineVariant: Color.alphaBlend(
          primary.withValues(alpha: 0.10),
          const Color(0xFF2F384C),
        ),
      );
    }

    // Elevated Slate Dark
    return TonalSurfaceLadder(
      surface: Color.alphaBlend(
        primary.withValues(alpha: 0.03),
        const Color(0xFF171A21),
      ),
      surfaceContainerLowest: Color.alphaBlend(
        primary.withValues(alpha: 0.025),
        const Color(0xFF171A22),
      ),
      surfaceContainerLow: Color.alphaBlend(
        primary.withValues(alpha: 0.04),
        const Color(0xFF222630),
      ),
      surfaceContainer: Color.alphaBlend(
        primary.withValues(alpha: 0.06),
        const Color(0xFF323846),
      ),
      surfaceContainerHigh: Color.alphaBlend(
        primary.withValues(alpha: 0.08),
        const Color(0xFF3B4252),
      ),
      surfaceContainerHighest: Color.alphaBlend(
        primary.withValues(alpha: 0.10),
        const Color(0xFF454D5E),
      ),
      outlineVariant: Color.alphaBlend(
        primary.withValues(alpha: 0.11),
        const Color(0xFF4F586C),
      ),
    );
  }

  static MaterialPalette materialFromStorage(String? value) {
    for (final item in MaterialPalette.values) {
      if (item.name == value) return item;
    }
    return MaterialPalette.emerald;
  }

  static AppBackdrop backdropFromStorage(String? value) {
    for (final item in AppBackdrop.values) {
      if (item.name == value) return item;
    }
    return AppBackdrop.plain;
  }
}

class AppSemanticColors {
  AppSemanticColors._();

  // WCAG AA-verified foreground ink colors (-900 in Light, -200 in Dark)
  static Color incomeFor(Brightness brightness) => brightness == Brightness.dark
      ? const Color(0xFFA7F3D0)
      : const Color(0xFF064E3B);

  static Color expenseFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFFFECACA)
      : const Color(0xFF7F1D1D);

  static Color savingsFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFFBAE6FD)
      : const Color(0xFF0C4A6E);

  static Color warningFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFFFDE68A)
      : const Color(0xFF78350F);

  // Expressive solid accent colors for chart bars & progress strokes
  static Color incomeAccentFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFF34D399)
      : const Color(0xFF10B981);

  static Color expenseAccentFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFFF87171)
      : const Color(0xFFEF4444);

  static Color savingsAccentFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFF38BDF8)
      : const Color(0xFF0284C7);

  static Color warningAccentFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? const Color(0xFFFBBF24)
      : const Color(0xFFF59E0B);

  static Color income(BuildContext context) =>
      incomeFor(Theme.of(context).brightness);

  static Color expense(BuildContext context) =>
      expenseFor(Theme.of(context).brightness);

  static Color savings(BuildContext context) =>
      savingsFor(Theme.of(context).brightness);

  static Color warning(BuildContext context) =>
      warningFor(Theme.of(context).brightness);

  static Color incomeAccent(BuildContext context) =>
      incomeAccentFor(Theme.of(context).brightness);

  static Color expenseAccent(BuildContext context) =>
      expenseAccentFor(Theme.of(context).brightness);

  static Color savingsAccent(BuildContext context) =>
      savingsAccentFor(Theme.of(context).brightness);

  static Color warningAccent(BuildContext context) =>
      warningAccentFor(Theme.of(context).brightness);

  /// Computes a solid (opaque) semantic pill surface blended onto the scheme's
  /// recessed/low surface so ink contrast stays >= 4.5:1 without alpha washout.
  static Color solidPillSurface(
    ColorScheme scheme,
    Brightness brightness,
    Color inkOrAccent,
  ) {
    final isDark = brightness == Brightness.dark;
    final base = isDark
        ? scheme.surfaceContainerLowest
        : scheme.surfaceContainerLow;
    return Color.alphaBlend(
      inkOrAccent.withValues(alpha: isDark ? 0.14 : 0.12),
      base,
    );
  }

  /// Brightness-matched pill background & ink pair guaranteed >= 4.5:1 contrast.
  static ({Color background, Color foreground}) pillPair(
    BuildContext context,
    Color inkColor,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = solidPillSurface(scheme, theme.brightness, inkColor);
    return (background: bg, foreground: inkColor);
  }
}
