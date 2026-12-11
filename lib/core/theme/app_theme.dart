import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/app_backdrop.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static const String fontFamily = 'Outfit';

  static ThemeData lightTheme({
    required Color seed,
    MaterialPalette? palette,
    ColorScheme? dynamicScheme,
    AppBackdrop backdrop = AppBackdrop.plain,
  }) {
    final baseScheme =
        dynamicScheme ??
        ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light);

    var scheme = ensureSurfaceLadder(baseScheme, Brightness.light, oled: false);

    if (dynamicScheme == null && palette == MaterialPalette.defaultBlue) {
      final primary = palette!.primaryFor(Brightness.light);
      scheme = scheme.copyWith(
        primary: primary,
        onPrimary: AppColors.accessibleForeground(primary),
      );
    }

    return _base(
      scheme: scheme,
      brightness: Brightness.light,
      backdrop: backdrop,
    );
  }

  static ThemeData darkTheme({
    required Color seed,
    MaterialPalette? palette,
    ColorScheme? dynamicScheme,
    AppBackdrop backdrop = AppBackdrop.plain,
    bool oled = false,
  }) {
    final baseScheme =
        dynamicScheme ??
        ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark);

    var scheme = ensureSurfaceLadder(baseScheme, Brightness.dark, oled: oled);

    if (dynamicScheme == null && palette == MaterialPalette.defaultBlue) {
      final primary = palette!.primaryFor(Brightness.dark);
      scheme = ensureSurfaceLadder(
        scheme.copyWith(
          primary: primary,
          onPrimary: AppColors.accessibleForeground(primary),
        ),
        Brightness.dark,
        oled: oled,
      );
    }

    return _base(
      scheme: scheme,
      brightness: Brightness.dark,
      backdrop: backdrop,
    );
  }

  /// Normalizes any [ColorScheme] (especially Android 12+ `DynamicColorBuilder`
  /// schemes) so that:
  /// 1. All 6 tonal `surface` / `surfaceContainer*` + `outlineVariant` steps
  ///    have clean depth separation instead of 2-tone flat steps.
  /// 2. Overly bright `*Container` tones from legacy CorePalette mappings are
  ///    re-seeded within safe luminance bounds (`<= 0.16` in Dark, `<= 0.80` in Light).
  /// 3. `primary` / `onPrimary` contrast is always >= 4.5:1.
  static ColorScheme ensureSurfaceLadder(
    ColorScheme scheme,
    Brightness brightness, {
    bool oled = false,
  }) {
    final isDark = brightness == Brightness.dark;
    final ladder = AppColors.buildSurfaceLadder(
      primary: scheme.primary,
      brightness: brightness,
      oled: oled,
    );
    final seedFallback = ColorScheme.fromSeed(
      seedColor: scheme.primary,
      brightness: brightness,
    );

    bool containerOutOfBounds(Color c) {
      final lum = c.computeLuminance();
      return isDark ? lum > 0.16 : lum > 0.80;
    }

    final primaryContainer = containerOutOfBounds(scheme.primaryContainer)
        ? seedFallback.primaryContainer
        : scheme.primaryContainer;
    final onPrimaryContainer = containerOutOfBounds(scheme.primaryContainer)
        ? seedFallback.onPrimaryContainer
        : scheme.onPrimaryContainer;

    final secondaryContainer = containerOutOfBounds(scheme.secondaryContainer)
        ? seedFallback.secondaryContainer
        : scheme.secondaryContainer;
    final onSecondaryContainer = containerOutOfBounds(scheme.secondaryContainer)
        ? seedFallback.onSecondaryContainer
        : scheme.onSecondaryContainer;

    final tertiaryContainer = containerOutOfBounds(scheme.tertiaryContainer)
        ? seedFallback.tertiaryContainer
        : scheme.tertiaryContainer;
    final onTertiaryContainer = containerOutOfBounds(scheme.tertiaryContainer)
        ? seedFallback.onTertiaryContainer
        : scheme.onTertiaryContainer;

    final onPrimary =
        AppColors.contrastRatio(scheme.onPrimary, scheme.primary) >= 4.5
        ? scheme.onPrimary
        : AppColors.accessibleForeground(scheme.primary);

    final error = isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
    final onError = AppColors.accessibleForeground(error);

    return scheme.copyWith(
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      tertiaryContainer: tertiaryContainer,
      onTertiaryContainer: onTertiaryContainer,
      error: error,
      onError: onError,
      errorContainer: isDark
          ? const Color(0xFF4C1D1D)
          : const Color(0xFFFEE2E2),
      onErrorContainer: isDark
          ? const Color(0xFFFECACA)
          : const Color(0xFF7F1D1D),
      surface: ladder.surface,
      surfaceContainerLowest: ladder.surfaceContainerLowest,
      surfaceContainerLow: ladder.surfaceContainerLow,
      surfaceContainer: ladder.surfaceContainer,
      surfaceContainerHigh: ladder.surfaceContainerHigh,
      surfaceContainerHighest: ladder.surfaceContainerHighest,
      outlineVariant: ladder.outlineVariant,
    );
  }

  static SystemUiOverlayStyle overlayStyleFor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: brightness,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static ThemeData _base({
    required ColorScheme scheme,
    required Brightness brightness,
    required AppBackdrop backdrop,
  }) {
    final isDark = brightness == Brightness.dark;
    final hasGradient = backdrop != AppBackdrop.plain;
    final overlay = overlayStyleFor(brightness);
    final trackColor = Color.alphaBlend(
      scheme.onSurface.withValues(alpha: 0.06),
      scheme.surfaceContainerHighest,
    );

    final textTheme = _buildOutfitTextTheme(scheme, isDark);

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: hasGradient
          ? Colors.transparent
          : scheme.surface,
      extensions: [AppBackdropTheme(backdrop: backdrop)],
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _BackdropPageTransitionsBuilder(),
          TargetPlatform.iOS: _BackdropPageTransitionsBuilder(),
          TargetPlatform.linux: _BackdropPageTransitionsBuilder(),
          TargetPlatform.macOS: _BackdropPageTransitionsBuilder(),
          TargetPlatform.windows: _BackdropPageTransitionsBuilder(),
        },
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        color: scheme.surfaceContainer,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide.none,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: hasGradient ? Colors.transparent : scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: overlay,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
        iconTheme: IconThemeData(color: scheme.onSurface),
      ),
      iconTheme: IconThemeData(color: scheme.onSurface),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        disabledElevation: 0,
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 0,
        backgroundColor: scheme.surfaceContainerHighest,
        indicatorColor: Color.alphaBlend(
          scheme.primary.withValues(alpha: isDark ? 0.16 : 0.14),
          scheme.surfaceContainerHighest,
        ),
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        trackOutlineWidth: const WidgetStatePropertyAll(0),
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHighest,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primaryContainer,
        disabledColor: scheme.surfaceContainer,
        side: BorderSide.none,
        elevation: 0,
        pressElevation: 0,
        showCheckmark: false,
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.surfaceContainerHigh,
          foregroundColor: scheme.onSurface,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          backgroundColor: scheme.surfaceContainerLow,
          side: BorderSide.none,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(0, 42),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          side: const WidgetStatePropertyAll(BorderSide.none),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.surfaceContainerHighest,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: trackColor,
        linearMinHeight: 8,
        borderRadius: BorderRadius.circular(999),
        stopIndicatorColor: Colors.transparent,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbVisibility: const WidgetStatePropertyAll(false),
        radius: const Radius.circular(100),
        thickness: const WidgetStatePropertyAll(4),
        thumbColor: WidgetStatePropertyAll(
          scheme.onSurfaceVariant.withValues(alpha: 0.35),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        color: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      dialogTheme: DialogThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.55),
        thickness: 1,
        space: 1,
      ),
      dividerColor: scheme.outlineVariant.withValues(alpha: 0.55),
    );
  }

  static TextTheme _buildOutfitTextTheme(ColorScheme scheme, bool isDark) {
    const features = [FontFeature.tabularFigures()];
    final onSurface = scheme.onSurface;
    final muted = scheme.onSurfaceVariant;

    TextStyle style(
      double size,
      FontWeight weight, {
      double? letterSpacing,
      Color? color,
    }) {
      return TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        color: color ?? onSurface,
        fontFeatures: features,
      );
    }

    return TextTheme(
      displayLarge: style(57, FontWeight.w700, letterSpacing: -0.25),
      displayMedium: style(45, FontWeight.w700),
      displaySmall: style(36, FontWeight.w700),
      headlineLarge: style(32, FontWeight.w800, letterSpacing: -0.5),
      headlineMedium: style(28, FontWeight.w800, letterSpacing: -0.4),
      headlineSmall: style(24, FontWeight.w800, letterSpacing: -0.4),
      titleLarge: style(22, FontWeight.w700, letterSpacing: -0.2),
      titleMedium: style(17, FontWeight.w700, letterSpacing: -0.1),
      titleSmall: style(14, FontWeight.w700),
      bodyLarge: style(16, FontWeight.w400),
      bodyMedium: style(14, FontWeight.w400),
      bodySmall: style(12, FontWeight.w400, color: muted),
      labelLarge: style(14, FontWeight.w600),
      labelMedium: style(12, FontWeight.w700, letterSpacing: 1.0),
      labelSmall: style(11, FontWeight.w600, color: muted),
    );
  }
}

class _BackdropPageTransitionsBuilder extends PageTransitionsBuilder {
  const _BackdropPageTransitionsBuilder();

  static const _delegate = FadeForwardsPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _delegate.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      AppBackdropBackground(child: child),
    );
  }
}
