import 'package:flutter/material.dart';

import '../core/theme/app_shapes.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_motion.dart';

class FloatingNavDockItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const FloatingNavDockItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// Flat borderless floating bottom navigation capsule using `surfaceContainerHighest`
/// and a calibrated `primary` + `surfaceContainerHighest` active highlight
/// (never raw `secondaryContainer`, which glows too brightly under Dynamic Color).
class FloatingNavDock extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<FloatingNavDockItem> items;

  const FloatingNavDock({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final activeFill = Color.alphaBlend(
      scheme.primary.withValues(alpha: isDark ? 0.16 : 0.14),
      scheme.surfaceContainerHighest,
    );
    final activeForeground = Color.lerp(
      scheme.primary,
      scheme.onSurface,
      isDark ? 0.58 : 0.35,
    )!;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: Material(
          color: scheme.surfaceContainerHighest,
          elevation: 6,
          shadowColor: AppDepth.floating(context).first.color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
            side: AppDepth.edgeSide(context),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Row(
              children: List.generate(items.length, (index) {
                final item = items[index];
                final selected = index == selectedIndex;

                return Expanded(
                  child: Semantics(
                    selected: selected,
                    button: true,
                    label: item.label,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onSelected(index);
                      },
                      borderRadius: BorderRadius.circular(26),
                      child: AnimatedContainer(
                        duration: AppMotion.medium,
                        curve: AppMotion.standardCurve,
                        constraints: const BoxConstraints(minHeight: 54),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? activeFill : Colors.transparent,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              selected ? item.selectedIcon : item.icon,
                              size: 22,
                              color: selected
                                  ? activeForeground
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 3),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                item.label,
                                maxLines: 1,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontSize: 11.5,
                                  fontWeight: selected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: selected
                                      ? activeForeground
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
