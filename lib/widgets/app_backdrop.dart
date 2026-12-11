import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class AppBackdropTheme extends ThemeExtension<AppBackdropTheme> {
  final AppBackdrop backdrop;

  const AppBackdropTheme({required this.backdrop});

  @override
  AppBackdropTheme copyWith({AppBackdrop? backdrop}) {
    return AppBackdropTheme(backdrop: backdrop ?? this.backdrop);
  }

  @override
  AppBackdropTheme lerp(ThemeExtension<AppBackdropTheme>? other, double t) {
    if (other is! AppBackdropTheme) return this;
    return t < 0.5 ? this : other;
  }
}

class AppBackdropBackground extends StatelessWidget {
  final Widget child;
  final AppBackdrop? backdrop;

  const AppBackdropBackground({super.key, required this.child, this.backdrop});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active =
        backdrop ??
        theme.extension<AppBackdropTheme>()?.backdrop ??
        AppBackdrop.plain;

    if (active == AppBackdrop.plain) {
      return ColoredBox(color: theme.colorScheme.surface, child: child);
    }

    final colors = active.gradientColors(
      theme.brightness,
      solidBase: theme.colorScheme.surface,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: child,
    );
  }
}
