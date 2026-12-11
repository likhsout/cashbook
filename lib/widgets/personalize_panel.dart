import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_shapes.dart';
import '../providers/settings_provider.dart';
import 'expressive_pressable.dart';
import 'expressive_sheet.dart';

Future<void> showPersonalizeSheet(BuildContext context) {
  return showExpressiveModalSheet<void>(
    context: context,
    builder: (_) => const ExpressiveSheet(
      title: 'Personalize App',
      subtitle: 'Choose your vibe, colors & backgrounds',
      body: PersonalizePanel(),
    ),
  );
}

class PersonalizePanel extends StatelessWidget {
  const PersonalizePanel({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final showOledToggle =
        settings.themeMode == ThemeMode.dark ||
        (settings.themeMode == ThemeMode.system && isDark);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle('Theme Mode', color: scheme.primary),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ModePill(
                label: 'System',
                icon: Icons.auto_awesome_rounded,
                selected: settings.themeMode == ThemeMode.system,
                onTap: () {
                  HapticFeedback.selectionClick();
                  settings.setThemeMode(ThemeMode.system);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ModePill(
                label: 'Light',
                icon: Icons.light_mode_outlined,
                selected: settings.themeMode == ThemeMode.light,
                onTap: () {
                  HapticFeedback.selectionClick();
                  settings.setThemeMode(ThemeMode.light);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _ModePill(
                label: 'Dark',
                icon: Icons.dark_mode_outlined,
                selected: settings.themeMode == ThemeMode.dark,
                onTap: () {
                  HapticFeedback.selectionClick();
                  settings.setThemeMode(ThemeMode.dark);
                },
              ),
            ),
          ],
        ),
        if (showOledToggle) ...[
          const SizedBox(height: 10),
          Material(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppShapes.standaloneRowRadius),
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 4,
              ),
              secondary: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.contrast_rounded,
                  size: 20,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              title: const Text(
                'OLED True Black',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'Pure black backdrop in Dark Mode for OLED displays',
              ),
              value: settings.oledDark,
              onChanged: (value) {
                HapticFeedback.selectionClick();
                settings.setOledDark(value);
              },
            ),
          ),
        ],
        const SizedBox(height: 22),
        _SectionTitle('Theme Color', color: scheme.primary),
        const SizedBox(height: 10),
        Material(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppShapes.standaloneRowRadius),
          clipBehavior: Clip.antiAlias,
          child: SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 4,
            ),
            secondary: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wallpaper_rounded,
                size: 20,
                color: scheme.onPrimaryContainer,
              ),
            ),
            title: const Text(
              'Dynamic Color',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              settings.dynamicColorEnabled
                  ? 'Uses device wallpaper colors'
                  : 'Uses your selected swatch below',
            ),
            value: settings.dynamicColorEnabled,
            onChanged: (value) {
              HapticFeedback.selectionClick();
              settings.setDynamicColorEnabled(value);
            },
          ),
        ),
        const SizedBox(height: 10),
        AnimatedOpacity(
          opacity: settings.dynamicColorEnabled ? 0.55 : 1,
          duration: AppMotion.quick,
          curve: AppMotion.standardCurve,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(
                AppShapes.standaloneRowRadius,
              ),
            ),
            child: Center(
              child: Wrap(
                spacing: 10,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: kCuratedPalettes.map((item) {
                  final swatchColor = item.primaryFor(theme.brightness);
                  final isSelected =
                      !settings.dynamicColorEnabled &&
                      settings.materialPalette == item;
                  return _ColorSwatchCircle(
                    label: item.label,
                    color: swatchColor,
                    selected: isSelected,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      settings.setMaterialPalette(item);
                    },
                  );
                }).toList(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        _SectionTitle('Backgrounds', color: scheme.primary),
        const SizedBox(height: 10),
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: AppBackdrop.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final item = AppBackdrop.values[index];
              final selected = settings.appBackdrop == item;
              final colors = item.gradientColors(theme.brightness);

              return Semantics(
                button: true,
                selected: selected,
                label: item.label,
                child: ExpressivePressable(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    settings.setAppBackdrop(item);
                  },
                  color: selected
                      ? scheme.primaryContainer
                      : scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    width: 104,
                    child: Padding(
                      padding: const EdgeInsets.all(7),
                      child: Column(
                        children: [
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: colors,
                                ),
                              ),
                              child: selected
                                  ? Center(
                                      child: Container(
                                        width: 26,
                                        height: 26,
                                        decoration: BoxDecoration(
                                          color: scheme.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.check_rounded,
                                          color: scheme.onPrimary,
                                          size: 16,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: selected
                                  ? scheme.onPrimaryContainer
                                  : scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final Color color;

  const _SectionTitle(this.text, {required this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: color,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = selected ? scheme.primary : scheme.surfaceContainer;
    final fg = selected ? scheme.onPrimary : scheme.onSurface;

    return ExpressivePressable(
      onTap: onTap,
      color: bg,
      borderRadius: BorderRadius.circular(999),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: fg),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      color: fg,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorSwatchCircle extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ColorSwatchCircle({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final checkColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: AppMotion.quick,
            curve: AppMotion.standardCurve,
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(selected ? 14 : 23),
            ),
            child: selected
                ? Icon(Icons.check_rounded, color: checkColor, size: 20)
                : null,
          ),
        ),
      ),
    );
  }
}
