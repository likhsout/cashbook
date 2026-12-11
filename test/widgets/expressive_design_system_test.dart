import 'package:cashbook/core/theme/app_colors.dart';
import 'package:cashbook/core/theme/app_theme.dart';
import 'package:cashbook/widgets/expressive_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Material 3 Expressive Design System Safeguards', () {
    testWidgets(
      '(a) ExpressiveProgress inside unconstrained Column has full width (>100) and height == 8',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme(
              seed: MaterialPalette.emerald.seed,
              palette: MaterialPalette.emerald,
            ),
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    ExpressiveProgress(value: 0.6),
                    SizedBox(height: 12),
                    ExpressiveProgress(value: null),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 500));

        final bars = find.byType(ExpressiveProgress);
        expect(bars, findsNWidgets(2));

        final detSize = tester.getSize(bars.at(0));
        expect(detSize.width, greaterThan(100));
        expect(detSize.height, equals(8.0));

        final indetSize = tester.getSize(bars.at(1));
        expect(indetSize.width, greaterThan(100));
        expect(indetSize.height, equals(8.0));
      },
    );

    test(
      '(b) Dynamic Color surfaceContainer vs surfaceContainerHighest luminance separation in Light & Dark',
      () {
        final flatLightScheme = ColorScheme.fromSeed(
          seedColor: MaterialPalette.emerald.seed,
          brightness: Brightness.light,
        ).copyWith(
          surfaceContainer: const Color(0xFFF0F0F0),
          surfaceContainerHighest: const Color(0xFFF0F0F0),
        );

        final normalizedLight = AppTheme.ensureSurfaceLadder(
          flatLightScheme,
          Brightness.light,
        );
        expect(
          normalizedLight.surfaceContainer.toARGB32(),
          isNot(equals(normalizedLight.surfaceContainerHighest.toARGB32())),
        );
        expect(
          (normalizedLight.surfaceContainer.computeLuminance() -
                  normalizedLight.surfaceContainerHighest.computeLuminance())
              .abs(),
          greaterThan(0.015),
        );

        final flatDarkScheme = ColorScheme.fromSeed(
          seedColor: MaterialPalette.emerald.seed,
          brightness: Brightness.dark,
        ).copyWith(
          surfaceContainer: const Color(0xFF202020),
          surfaceContainerHighest: const Color(0xFF202020),
        );

        final normalizedDark = AppTheme.ensureSurfaceLadder(
          flatDarkScheme,
          Brightness.dark,
        );
        expect(
          normalizedDark.surfaceContainer.toARGB32(),
          isNot(equals(normalizedDark.surfaceContainerHighest.toARGB32())),
        );
        expect(
          normalizedDark.surfaceContainerHighest.computeLuminance(),
          greaterThan(normalizedDark.surfaceContainer.computeLuminance()),
        );

        final oledDark = AppTheme.ensureSurfaceLadder(
          flatDarkScheme,
          Brightness.dark,
          oled: true,
        );
        expect(oledDark.surface, equals(const Color(0xFF000000)));
      },
    );

    test(
      '(c) Overly bright Dynamic Color *Container normalization',
      () {
        final rawDarkSeeded = ColorScheme.fromSeed(
          seedColor: const Color(0xFF0EA5E9),
          brightness: Brightness.dark,
        );
        final glowingDarkScheme = rawDarkSeeded.copyWith(
          primaryContainer: const Color(0xFFBAE6FD), // lum > 0.16
          secondaryContainer: const Color(0xFFDCFCE7), // lum > 0.16
          tertiaryContainer: const Color(0xFFFEF3C7), // lum > 0.16
        );

        final normalizedDark = AppTheme.ensureSurfaceLadder(
          glowingDarkScheme,
          Brightness.dark,
        );
        expect(
          normalizedDark.primaryContainer.computeLuminance(),
          lessThanOrEqualTo(0.16),
        );
        expect(
          normalizedDark.secondaryContainer.computeLuminance(),
          lessThanOrEqualTo(0.16),
        );
        expect(
          normalizedDark.tertiaryContainer.computeLuminance(),
          lessThanOrEqualTo(0.16),
        );

        final rawLightSeeded = ColorScheme.fromSeed(
          seedColor: const Color(0xFF0EA5E9),
          brightness: Brightness.light,
        );
        final washedLightScheme = rawLightSeeded.copyWith(
          primaryContainer: const Color(0xFFFFFFFF), // lum > 0.80
        );
        final normalizedLight = AppTheme.ensureSurfaceLadder(
          washedLightScheme,
          Brightness.light,
        );
        expect(
          normalizedLight.primaryContainer.toARGB32(),
          equals(rawLightSeeded.primaryContainer.toARGB32()),
        );
      },
    );

    test(
      '(d) MaterialPalette.defaultBlue Dark & Light primary/onPrimary contrast >= 4.5:1',
      () {
        final dark = AppTheme.darkTheme(
          seed: MaterialPalette.defaultBlue.seed,
          palette: MaterialPalette.defaultBlue,
        );
        final light = AppTheme.lightTheme(
          seed: MaterialPalette.defaultBlue.seed,
          palette: MaterialPalette.defaultBlue,
        );

        expect(
          dark.colorScheme.primary.toARGB32(),
          equals(const Color(0xFF4F8FF7).toARGB32()),
        );
        expect(
          AppColors.contrastRatio(
            dark.colorScheme.onPrimary,
            dark.colorScheme.primary,
          ),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          AppColors.contrastRatio(
            light.colorScheme.onPrimary,
            light.colorScheme.primary,
          ),
          greaterThanOrEqualTo(4.5),
        );
      },
    );

    test(
      '(e) Borderless SwitchThemeData (trackOutlineColor is transparent)',
      () {
        final light = AppTheme.lightTheme(
          seed: MaterialPalette.emerald.seed,
          palette: MaterialPalette.emerald,
        );
        final dark = AppTheme.darkTheme(
          seed: MaterialPalette.emerald.seed,
          palette: MaterialPalette.emerald,
        );

        for (final theme in [light, dark]) {
          expect(
            theme.switchTheme.trackOutlineColor?.resolve(<WidgetState>{}),
            equals(Colors.transparent),
          );
          expect(
            theme.switchTheme.trackOutlineColor?.resolve(<WidgetState>{
              WidgetState.selected,
            }),
            equals(Colors.transparent),
          );
        }
      },
    );

    testWidgets(
      '(f) Semantic pills achieve >= 4.5:1 Light & Dark contrast across income, expense, savings, warning',
      (tester) async {
        Future<void> verifyMode(ThemeData theme) async {
          late Map<String, ({Color background, Color foreground})> pairs;

          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: Builder(
                builder: (context) {
                  pairs = {
                    'income': AppSemanticColors.pillPair(
                      context,
                      AppSemanticColors.income(context),
                    ),
                    'expense': AppSemanticColors.pillPair(
                      context,
                      AppSemanticColors.expense(context),
                    ),
                    'savings': AppSemanticColors.pillPair(
                      context,
                      AppSemanticColors.savings(context),
                    ),
                    'warning': AppSemanticColors.pillPair(
                      context,
                      AppSemanticColors.warning(context),
                    ),
                  };
                  return const SizedBox.shrink();
                },
              ),
            ),
          );

          for (final entry in pairs.entries) {
            final ratio = AppColors.contrastRatio(
              entry.value.foreground,
              entry.value.background,
            );
            expect(
              ratio,
              greaterThanOrEqualTo(4.5),
              reason:
                  '${entry.key} pill contrast in ${theme.brightness} was $ratio',
            );
          }
        }

        await verifyMode(
          AppTheme.lightTheme(
            seed: MaterialPalette.emerald.seed,
            palette: MaterialPalette.emerald,
          ),
        );
        await verifyMode(
          AppTheme.darkTheme(
            seed: MaterialPalette.emerald.seed,
            palette: MaterialPalette.emerald,
          ),
        );
      },
    );
  });
}
