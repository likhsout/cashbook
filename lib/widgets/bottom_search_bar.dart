import 'package:flutter/material.dart';

import '../core/theme/app_motion.dart';

/// Bottom-anchored search pill (`surfaceContainerHigh`, flat, `0.dp` elevation)
/// that floats cleanly above the dock / system bar or rises above the
/// software keyboard when open.
class BottomSearchBar extends StatelessWidget {
  final bool isOpen;
  final String hintText;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;
  final double restingBottomOffset;

  const BottomSearchBar({
    super.key,
    required this.isOpen,
    required this.hintText,
    required this.query,
    required this.onChanged,
    required this.onClose,
    this.restingBottomOffset = 92,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final viewInsetsBottom = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    // When keyboard is open, clear the keyboard; when closed, sit cleanly
    // above the floating bottom dock + system navigation bar.
    final bottomOffset = viewInsetsBottom > 0
        ? viewInsetsBottom + 12
        : safeBottom + restingBottomOffset;

    return AnimatedPositioned(
      duration: AppMotion.medium,
      curve: AppMotion.standardCurve,
      left: 16,
      right: 16,
      bottom: isOpen ? bottomOffset : -96,
      child: AnimatedOpacity(
        duration: AppMotion.quick,
        opacity: isOpen ? 1.0 : 0.0,
        child: IgnorePointer(
          ignoring: !isOpen,
          child: Material(
            color: scheme.surfaceContainerHigh,
            elevation: 0,
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    color: scheme.onSurfaceVariant,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: isOpen
                        ? TextField(
                            autofocus: true,
                            onChanged: onChanged,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: InputDecoration(
                              hintText: hintText,
                              filled: false,
                              isDense: true,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                            ),
                          )
                        : const SizedBox(height: 44),
                  ),
                  IconButton(
                    tooltip: 'Close search',
                    onPressed: onClose,
                    style: IconButton.styleFrom(
                      backgroundColor: scheme.surfaceContainerHighest,
                      foregroundColor: scheme.onSurfaceVariant,
                      minimumSize: const Size(40, 40),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
