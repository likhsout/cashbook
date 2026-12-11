import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_motion.dart';
import '../core/theme/app_shapes.dart';
import '../utils/money_formatter.dart';
import 'expressive_pressable.dart';

/// Material 3 Expressive custom numeric and arithmetic keyboard.
///
/// Replaces the OS soft keyboard and legacy calculator bar with a flat,
/// borderless tonal keypad (`0dp` elevation, solid `ColorScheme` containers,
/// `Outfit` tabular numerals, `AC` on bottom-left, live total preview on top).
///
/// Key haptics come from the editing callbacks, so the keys stay silent.
class ExpressiveNumericKeyboard extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final ValueChanged<String> onOperator;
  final VoidCallback onBackspace;
  final VoidCallback onClear;
  final VoidCallback? onDismiss;
  final int? liveResult;
  final String resultLabel;
  final bool hasExpression;
  final bool enabled;
  final bool compact;
  final Color? accentColor;

  const ExpressiveNumericKeyboard({
    super.key,
    required this.onDigit,
    required this.onOperator,
    required this.onBackspace,
    required this.onClear,
    this.onDismiss,
    this.liveResult,
    this.resultLabel = 'Total',
    this.hasExpression = false,
    this.enabled = true,
    this.compact = false,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final keyHeight = compact ? 44.0 : 50.0;
    final gap = compact ? 6.0 : 8.0;
    final validPositive = liveResult != null && liveResult! > 0;
    final showPreviewBar =
        hasExpression || liveResult != null || onDismiss != null;

    return Container(
      padding: EdgeInsets.fromLTRB(
        compact ? 10 : 12,
        compact ? 10 : 12,
        compact ? 10 : 12,
        compact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(
          compact ? AppShapes.heroCardRadius : AppShapes.chartCardRadius,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showPreviewBar) ...[
            Row(
              children: [
                Expanded(
                  child: AnimatedContainer(
                    duration: AppMotion.quick,
                    curve: AppMotion.standardCurve,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: validPositive
                          ? scheme.primaryContainer
                          : scheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          hasExpression
                              ? Icons.calculate_outlined
                              : Icons.payments_outlined,
                          size: 15,
                          color: validPositive
                              ? scheme.onPrimaryContainer
                              : scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            liveResult == null
                                ? 'Enter amount'
                                : '$resultLabel ${MoneyFormatter.currency(liveResult!)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: validPositive
                                  ? scheme.onPrimaryContainer
                                  : scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (onDismiss != null) ...[
                  const SizedBox(width: 8),
                  Tooltip(
                    message: 'Hide keypad',
                    child: ExpressivePressable(
                      onTap: onDismiss,
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(999),
                      child: SizedBox(
                        width: 36,
                        height: 34,
                        child: Icon(
                          Icons.keyboard_hide_rounded,
                          size: 18,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: gap),
          ],
          _buildRow(
            context,
            gap: gap,
            height: keyHeight,
            children: [
              _DigitKey('7', onTap: enabled ? () => onDigit('7') : null),
              _DigitKey('8', onTap: enabled ? () => onDigit('8') : null),
              _DigitKey('9', onTap: enabled ? () => onDigit('9') : null),
              _OperatorKey('÷', onTap: enabled ? () => onOperator('÷') : null),
            ],
          ),
          SizedBox(height: gap),
          _buildRow(
            context,
            gap: gap,
            height: keyHeight,
            children: [
              _DigitKey('4', onTap: enabled ? () => onDigit('4') : null),
              _DigitKey('5', onTap: enabled ? () => onDigit('5') : null),
              _DigitKey('6', onTap: enabled ? () => onDigit('6') : null),
              _OperatorKey('×', onTap: enabled ? () => onOperator('×') : null),
            ],
          ),
          SizedBox(height: gap),
          _buildRow(
            context,
            gap: gap,
            height: keyHeight,
            children: [
              _DigitKey('1', onTap: enabled ? () => onDigit('1') : null),
              _DigitKey('2', onTap: enabled ? () => onDigit('2') : null),
              _DigitKey('3', onTap: enabled ? () => onDigit('3') : null),
              _OperatorKey('−', onTap: enabled ? () => onOperator('−') : null),
            ],
          ),
          SizedBox(height: gap),
          _buildRow(
            context,
            gap: gap,
            height: keyHeight,
            children: [
              _ActionKey(
                label: 'AC',
                tooltip: 'Clear all',
                backgroundColor: scheme.errorContainer,
                foregroundColor: scheme.onErrorContainer,
                onTap: enabled ? onClear : null,
              ),
              _DigitKey('0', onTap: enabled ? () => onDigit('0') : null),
              _BackspaceKey(
                onTap: enabled ? onBackspace : null,
                onLongPress: enabled
                    ? () {
                        HapticFeedback.mediumImpact();
                        onClear();
                      }
                    : null,
              ),
              _OperatorKey('+', onTap: enabled ? () => onOperator('+') : null),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required double gap,
    required double height,
    required List<Widget> children,
  }) {
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            Expanded(child: children[i]),
          ],
        ],
      ),
    );
  }
}

class _DigitKey extends StatelessWidget {
  final String digit;
  final VoidCallback? onTap;

  const _DigitKey(this.digit, {this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ExpressivePressable(
      haptic: false,
      onTap: onTap,
      color: scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      child: Center(
        child: Text(
          digit,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}

class _OperatorKey extends StatelessWidget {
  final String symbol;
  final VoidCallback? onTap;

  const _OperatorKey(this.symbol, {this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ExpressivePressable(
      haptic: false,
      onTap: onTap,
      color: scheme.secondaryContainer,
      borderRadius: BorderRadius.circular(999),
      child: Center(
        child: Text(
          symbol,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: scheme.onSecondaryContainer,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _ActionKey extends StatelessWidget {
  final String label;
  final String tooltip;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback? onTap;

  const _ActionKey({
    required this.label,
    required this.tooltip,
    required this.backgroundColor,
    required this.foregroundColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: ExpressivePressable(
        haptic: false,
        onTap: onTap,
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _BackspaceKey extends StatelessWidget {
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const _BackspaceKey({this.onTap, this.onLongPress});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: 'Backspace (hold to clear)',
      child: ExpressivePressable(
        haptic: false,
        onTap: onTap,
        onLongPress: onLongPress,
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        child: Center(
          child: Icon(
            Icons.backspace_outlined,
            size: 20,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
