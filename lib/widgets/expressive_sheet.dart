import 'package:flutter/material.dart';

import '../core/theme/app_motion.dart';
import '../core/theme/app_shapes.dart';

Future<T?> showExpressiveModalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    elevation: 0,
    backgroundColor: Colors.transparent,
    builder: builder,
  );
}

/// Fixed-chrome Material 3 Expressive bottom sheet (`36.dp` top corners,
/// `surfaceContainerLow` outer surface, fixed header & footer, scrollable
/// middle body with proportional pill scrollbar, keyboard-safe insets, and
/// `maxHeightFraction` cap so sheets breathe without overflowing).
class ExpressiveSheet extends StatefulWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget body;
  final Widget? footer;
  final double maxHeightFraction;
  final EdgeInsetsGeometry bodyPadding;
  final bool showCloseButton;

  const ExpressiveSheet({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    required this.body,
    this.footer,
    this.maxHeightFraction = 0.84,
    this.bodyPadding = const EdgeInsets.fromLTRB(20, 4, 20, 16),
    this.showCloseButton = true,
  });

  @override
  State<ExpressiveSheet> createState() => _ExpressiveSheetState();
}

class _ExpressiveSheetState extends State<ExpressiveSheet> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final maxHeight =
        MediaQuery.sizeOf(context).height * widget.maxHeightFraction;

    return AnimatedPadding(
      duration: AppMotion.quick,
      curve: AppMotion.standardCurve,
      padding: EdgeInsets.only(bottom: viewInsets),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Material(
          color: scheme.surfaceContainerLow,
          elevation: 0,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppShapes.sheetRadius),
          ),
          clipBehavior: Clip.antiAlias,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Fixed Drag Handle & Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 16, 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: scheme.onSurfaceVariant.withValues(
                            alpha: 0.35,
                          ),
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          if (widget.leading != null) ...[
                            widget.leading!,
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleLarge,
                                ),
                                if (widget.subtitle != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.subtitle!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (widget.showCloseButton) ...[
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'Close',
                              onPressed: () => Navigator.pop(context),
                              style: IconButton.styleFrom(
                                backgroundColor: scheme.surfaceContainerLowest,
                                foregroundColor: scheme.onSurfaceVariant,
                                minimumSize: const Size(40, 40),
                              ),
                              icon: const Icon(Icons.close_rounded, size: 20),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),

                // Scrollable Middle Body with proportional pill scrollbar
                Flexible(
                  fit: FlexFit.loose,
                  child: Scrollbar(
                    controller: _scrollController,
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: widget.bodyPadding,
                      child: widget.body,
                    ),
                  ),
                ),

                // Fixed Footer Actions
                if (widget.footer != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: widget.footer!,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Solid `surfaceContainerLow` `24dp` card loading dialog (never a floating
/// transparent spinner).
Future<void> showExpressiveLoadingDialog(
  BuildContext context, {
  String message = 'Please wait...',
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final scheme = theme.colorScheme;
      return Dialog(
        elevation: 0,
        backgroundColor: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
              const SizedBox(width: 16),
              Flexible(
                child: Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
