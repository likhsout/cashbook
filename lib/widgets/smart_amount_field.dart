import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_motion.dart';
import '../utils/amount_expression.dart';
import '../utils/money_formatter.dart';
import 'expressive_numeric_keyboard.dart';

/// Shared cursor-aware editing helpers for [SmartAmountField] and externally
/// docked [ExpressiveNumericKeyboard] instances.
class SmartAmountEditingHelper {
  SmartAmountEditingHelper._();

  static const int maxLength = 40;
  static const _operators = {'+', '-', '*', '/', '×', '÷', '−'};

  static bool hasArithmeticOperator(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return false;
    return trimmed.contains(RegExp(r'[+\-*/×÷−]'));
  }

  static void insertDigit(TextEditingController controller, String digit) {
    final text = controller.text;
    final sel = _normalizedSelection(controller);
    final next = text.replaceRange(sel.start, sel.end, digit);
    if (next.length > maxLength) return;

    controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: sel.start + digit.length),
    );
    HapticFeedback.selectionClick();
  }

  /// Inserts [operator] at the cursor (replacing any selection). An operator
  /// directly before the cursor is swapped instead of doubled.
  static void appendOperator(
    TextEditingController controller,
    String operator,
  ) {
    final text = controller.text;
    final sel = _normalizedSelection(controller);

    final normalized = switch (operator) {
      '×' => '*',
      '÷' => '/',
      '−' => '-',
      _ => operator,
    };

    var before = text.substring(0, sel.start).trimRight();
    final after = text.substring(sel.end).trimLeft();
    if (before.isEmpty) return;

    if (_operators.contains(before[before.length - 1])) {
      before = before.substring(0, before.length - 1).trimRight();
      if (before.isEmpty) return;
    }
    // Never leave two operators side by side when inserting mid-expression.
    if (after.isNotEmpty && _operators.contains(after[0])) return;

    final head = '$before $normalized ';
    final next = '$head$after';
    if (next.length > maxLength) return;

    controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: head.length),
    );
    HapticFeedback.selectionClick();
  }

  static void backspace(TextEditingController controller) {
    final text = controller.text;
    if (text.isEmpty) return;

    final sel = _normalizedSelection(controller);
    if (sel.start != sel.end) {
      final next = text.replaceRange(sel.start, sel.end, '');
      controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: sel.start),
      );
      HapticFeedback.selectionClick();
      return;
    }

    if (sel.start <= 0) return;

    var deleteFrom = sel.start - 1;
    // If deleting a trailing space right after an operator, remove the operator
    // and its leading space cleanly in one tap.
    if (deleteFrom > 0 &&
        text[deleteFrom] == ' ' &&
        _operators.contains(text[deleteFrom - 1])) {
      deleteFrom -= 1;
      if (deleteFrom > 0 && text[deleteFrom - 1] == ' ') {
        deleteFrom -= 1;
      }
    }

    final next = text.replaceRange(deleteFrom, sel.start, '');
    controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: deleteFrom),
    );
    HapticFeedback.selectionClick();
  }

  static void clear(TextEditingController controller) {
    if (controller.text.isEmpty) return;
    controller.clear();
    HapticFeedback.selectionClick();
  }

  /// Evaluates the expression in-place if it contains an operator.
  /// Returns `true` if an expression was evaluated, `false` if the field
  /// already holds a simple number (so the caller can treat tap as Done).
  static bool evaluateIfExpression(TextEditingController controller) {
    final raw = controller.text.trim();
    if (!hasArithmeticOperator(raw)) return false;

    final evaluated = AmountExpression.evaluate(raw);
    if (evaluated == null || evaluated < 0) {
      HapticFeedback.heavyImpact();
      return true;
    }

    final formatted = evaluated.toString();
    controller.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
    HapticFeedback.mediumImpact();
    return true;
  }

  static TextSelection _normalizedSelection(TextEditingController controller) {
    final len = controller.text.length;
    final sel = controller.selection;
    if (!sel.isValid || sel.start < 0 || sel.end > len) {
      return TextSelection.collapsed(offset: len);
    }
    return sel;
  }
}

class SmartAmountField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String labelText;
  final String? hintText;
  final bool autofocus;
  final bool enabled;
  final TextStyle? style;
  final TextStyle? prefixStyle;
  final TextAlign textAlign;
  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? border;
  final InputBorder? enabledBorder;
  final InputBorder? focusedBorder;
  final InputBorder? errorBorder;
  final InputBorder? focusedErrorBorder;
  final bool filled;
  final Color? fillColor;
  final ValueChanged<int?>? onResultChanged;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? Function(int? value)? validator;
  final bool compact;
  final bool showCalculator;
  final bool inlineKeypad;
  final bool premiumCalculator;
  final Color? accentColor;
  final String resultLabel;
  final VoidCallback? onTapField;

  const SmartAmountField({
    super.key,
    required this.controller,
    this.focusNode,
    this.labelText = 'Amount',
    this.hintText,
    this.autofocus = false,
    this.enabled = true,
    this.style,
    this.prefixStyle,
    this.textAlign = TextAlign.start,
    this.contentPadding,
    this.border,
    this.enabledBorder,
    this.focusedBorder,
    this.errorBorder,
    this.focusedErrorBorder,
    this.filled = false,
    this.fillColor,
    this.onResultChanged,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.compact = false,
    this.showCalculator = true,
    this.inlineKeypad = true,
    this.premiumCalculator = false,
    this.accentColor,
    this.resultLabel = 'Total',
    this.onTapField,
  });

  @override
  State<SmartAmountField> createState() => _SmartAmountFieldState();
}

class _SmartAmountFieldState extends State<SmartAmountField> {
  late final FocusNode _internalFocusNode;
  late FocusNode _focusNode;
  int? _result;
  bool _keypadDismissed = false;

  @override
  void initState() {
    super.initState();
    _internalFocusNode = FocusNode();
    _focusNode = widget.focusNode ?? _internalFocusNode;
    _focusNode.addListener(_handleFocusChange);
    widget.controller.addListener(_recalculate);
    _recalculate(notify: false);
  }

  @override
  void didUpdateWidget(covariant SmartAmountField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_recalculate);
      widget.controller.addListener(_recalculate);
      _recalculate(notify: false);
    }

    if (oldWidget.focusNode != widget.focusNode) {
      _focusNode.removeListener(_handleFocusChange);
      _focusNode = widget.focusNode ?? _internalFocusNode;
      _focusNode.addListener(_handleFocusChange);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    widget.controller.removeListener(_recalculate);
    _internalFocusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus) {
      _keypadDismissed = false;
    }
    if (mounted) setState(() {});
  }

  void _recalculate({bool notify = true}) {
    final value = AmountExpression.evaluate(widget.controller.text);

    if (_result == value) {
      if (notify) widget.onResultChanged?.call(value);
      if (mounted) setState(() {});
      return;
    }

    if (mounted) {
      setState(() => _result = value);
    } else {
      _result = value;
    }

    if (notify) widget.onResultChanged?.call(value);
  }

  void _dismissKeypad() {
    setState(() => _keypadDismissed = true);
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = widget.accentColor ?? scheme.primary;
    final expression = widget.controller.text.trim();
    final hasExpression = SmartAmountEditingHelper.hasArithmeticOperator(
      expression,
    );
    final result = _result;
    final showInlineKeypad =
        widget.showCalculator &&
        widget.inlineKeypad &&
        widget.enabled &&
        _focusNode.hasFocus &&
        !_keypadDismissed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextFormField(
          controller: widget.controller,
          focusNode: _focusNode,
          autofocus: widget.autofocus,
          enabled: widget.enabled,
          keyboardType: TextInputType.none,
          textAlign: widget.textAlign,
          style: widget.style?.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-*/×÷− ]')),
            LengthLimitingTextInputFormatter(
              SmartAmountEditingHelper.maxLength,
            ),
          ],
          onTap: () {
            if (_keypadDismissed) {
              setState(() => _keypadDismissed = false);
            }
            if (!_focusNode.hasFocus) {
              _focusNode.requestFocus();
            }
            widget.onTapField?.call();
          },
          decoration: InputDecoration(
            labelText: widget.labelText,
            hintText: widget.hintText,
            prefix: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                MoneyFormatter.currencySymbol,
                style: widget.prefixStyle,
              ),
            ),
            suffixIcon: (!showInlineKeypad && hasExpression && result != null)
                ? Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Chip(
                      visualDensity: VisualDensity.compact,
                      backgroundColor: scheme.primaryContainer,
                      side: BorderSide.none,
                      label: Text(
                        '${widget.resultLabel} ${MoneyFormatter.currency(result)}',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ),
                  )
                : null,
            contentPadding: widget.contentPadding,
            filled: widget.filled,
            fillColor: widget.fillColor,
            border: widget.border,
            enabledBorder: widget.enabledBorder,
            focusedBorder: widget.focusedBorder,
            errorBorder: widget.errorBorder,
            focusedErrorBorder: widget.focusedErrorBorder,
          ),
          validator: (_) => widget.validator?.call(_result),
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
        ),
        if (widget.showCalculator && widget.inlineKeypad)
          AnimatedSize(
            duration: AppMotion.medium,
            curve: AppMotion.standardCurve,
            alignment: Alignment.topCenter,
            child: showInlineKeypad
                ? Padding(
                    padding: EdgeInsets.only(top: widget.compact ? 10 : 12),
                    child: ExpressiveNumericKeyboard(
                      compact: widget.compact,
                      accentColor: accent,
                      liveResult: result,
                      resultLabel: widget.resultLabel,
                      hasExpression: hasExpression,
                      enabled: widget.enabled,
                      onDigit: (digit) {
                        SmartAmountEditingHelper.insertDigit(
                          widget.controller,
                          digit,
                        );
                        widget.onChanged?.call(widget.controller.text);
                      },
                      onOperator: (op) {
                        SmartAmountEditingHelper.appendOperator(
                          widget.controller,
                          op,
                        );
                        widget.onChanged?.call(widget.controller.text);
                      },
                      onBackspace: () {
                        SmartAmountEditingHelper.backspace(widget.controller);
                        widget.onChanged?.call(widget.controller.text);
                      },
                      onClear: () {
                        SmartAmountEditingHelper.clear(widget.controller);
                        widget.onChanged?.call(widget.controller.text);
                      },
                      onDismiss: _dismissKeypad,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }
}
