import 'package:flutter/material.dart';

class AppShapes {
  AppShapes._();

  static const double groupedOuterRadius = 24.0;
  static const double groupedInnerRadius = 6.0;
  static const double groupedGap = 4.0;

  static const double standaloneRowRadius = 20.0;
  static const double featureTileRadius = 22.0;
  static const double heroCardRadius = 24.0;
  static const double chartCardRadius = 28.0;
  static const double sheetRadius = 36.0;
  static const double dialogRadius = 28.0;
  static const double fabRadius = 16.0;

  /// Returns grouped border radii (`24.dp` outer corners, `6.dp` inner seams)
  /// for multi-item stacked cards and Bento clusters. Single items keep
  /// uniform `24.dp` corners.
  static BorderRadius groupedCornerRadius(int index, int totalCount) {
    if (totalCount <= 1) {
      return BorderRadius.circular(groupedOuterRadius);
    }
    if (index <= 0) {
      return const BorderRadius.vertical(
        top: Radius.circular(groupedOuterRadius),
        bottom: Radius.circular(groupedInnerRadius),
      );
    }
    if (index >= totalCount - 1) {
      return const BorderRadius.vertical(
        top: Radius.circular(groupedInnerRadius),
        bottom: Radius.circular(groupedOuterRadius),
      );
    }
    return BorderRadius.circular(groupedInnerRadius);
  }

  static RoundedRectangleBorder groupedCornerShape(int index, int totalCount) {
    return RoundedRectangleBorder(
      borderRadius: groupedCornerRadius(index, totalCount),
    );
  }
}

/// Soft depth tokens that lift cards off the page background: a two-layer
/// ambient shadow in light themes, and a faint top-lit edge plus a deeper
/// shadow in dark themes (where shadows alone are barely visible).
class AppDepth {
  AppDepth._();

  static List<BoxShadow> card(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.32),
          blurRadius: 14,
          spreadRadius: -4,
          offset: const Offset(0, 6),
        ),
      ];
    }
    return [
      BoxShadow(
        color: const Color(0xFF0F172A).withValues(alpha: 0.05),
        blurRadius: 2,
        offset: const Offset(0, 1),
      ),
      BoxShadow(
        color: const Color(0xFF0F172A).withValues(alpha: 0.10),
        blurRadius: 20,
        spreadRadius: -6,
        offset: const Offset(0, 8),
      ),
    ];
  }

  /// Coloured glow under hero cards (balance, net summary), tinted with the
  /// card's own [tint] so it reads as lifted rather than outlined.
  static List<BoxShadow> hero(BuildContext context, Color tint) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark
            ? Colors.black.withValues(alpha: 0.40)
            : Color.alphaBlend(
                tint.withValues(alpha: 0.55),
                const Color(0xFF0F172A),
              ).withValues(alpha: 0.22),
        blurRadius: 24,
        spreadRadius: -8,
        offset: const Offset(0, 12),
      ),
    ];
  }

  /// Stronger shadow for surfaces that float above scrolling content.
  static List<BoxShadow> floating(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark
            ? Colors.black.withValues(alpha: 0.50)
            : const Color(0xFF0F172A).withValues(alpha: 0.16),
        blurRadius: 24,
        spreadRadius: -4,
        offset: const Offset(0, 10),
      ),
    ];
  }

  static BorderSide edgeSide(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BorderSide(
      color: isDark
          ? Colors.white.withValues(alpha: 0.07)
          : const Color(0xFF0F172A).withValues(alpha: 0.05),
    );
  }

  static Border edge(BuildContext context) =>
      Border.fromBorderSide(edgeSide(context));
}
