import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_shapes.dart';
import '../../../models/debt_model.dart';
import '../../../models/debt_payment_model.dart';
import '../../../utils/amount_expression.dart';
import '../../../utils/money_formatter.dart';
import '../../../widgets/expressive_pressable.dart';
import '../../../widgets/expressive_sheet.dart';
import '../../../widgets/smart_amount_field.dart';
import 'debt_models.dart';

class DebtPaymentSheet extends StatefulWidget {
  final DebtItem debt;
  final int remaining;
  final DebtPayment? payment;

  const DebtPaymentSheet({
    super.key,
    required this.debt,
    required this.remaining,
    this.payment,
  });

  @override
  State<DebtPaymentSheet> createState() => _DebtPaymentSheetState();
}

class _DebtPaymentSheetState extends State<DebtPaymentSheet> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  DateTime _date = DateTime.now();
  bool _useFullRemaining = false;
  String _source = 'main';

  @override
  void initState() {
    super.initState();

    final payment = widget.payment;
    if (payment != null) {
      _amount.text = payment.amount.toString();
      _note.text = payment.note;
      _date = payment.date;
      _source = payment.source;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(
      widget.debt.createdAt.year,
      widget.debt.createdAt.month,
      widget.debt.createdAt.day,
    );
    final initialDate = _date.isBefore(firstDate) ? firstDate : _date;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: now,
    );

    if (!mounted || picked == null) return;
    setState(() => _date = picked);
  }

  void _save() {
    final amount = AmountExpression.evaluate(_amount.text) ?? 0;

    if (amount <= 0 || amount > widget.remaining) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Enter an amount up to ${MoneyFormatter.currency(widget.remaining)}.',
          ),
        ),
      );
      return;
    }

    Navigator.pop(
      context,
      PaymentDraft(
        amount: amount,
        date: _date,
        note: _note.text.trim(),
        source: _source,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ExpressiveSheet(
      title: widget.payment != null
          ? 'Edit Debt Payment'
          : (widget.debt.isYouOwe ? 'Record Repayment' : 'Record Collection'),
      subtitle:
          '${widget.debt.person} • Remaining ${MoneyFormatter.currency(widget.remaining)}',
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExpressivePressable(
            color: _useFullRemaining
                ? scheme.primary
                : scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(999),
            onTap: () {
              setState(() {
                _useFullRemaining = true;
                _amount.text = widget.remaining.toString();
                _amount.selection = TextSelection.collapsed(
                  offset: _amount.text.length,
                );
              });
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 46),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _useFullRemaining
                          ? Icons.check_circle_rounded
                          : Icons.done_all_rounded,
                      size: 18,
                      color: _useFullRemaining
                          ? scheme.onPrimary
                          : scheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _useFullRemaining
                            ? 'Full remaining selected • ${MoneyFormatter.currency(widget.remaining)}'
                            : 'Use full remaining ${MoneyFormatter.currency(widget.remaining)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _useFullRemaining
                              ? scheme.onPrimary
                              : scheme.onSecondaryContainer,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SmartAmountField(
            controller: _amount,
            autofocus: true,
            labelText: 'Amount',
            compact: true,
            onChanged: (_) {
              if (_useFullRemaining) {
                setState(() => _useFullRemaining = false);
              }
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.surfaceContainerLowest,
                    foregroundColor: scheme.onSurface,
                  ),
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(DateFormat('dd MMM yyyy').format(_date)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.surfaceContainerLowest,
                    foregroundColor: scheme.onSurface,
                  ),
                  onPressed: () async {
                    final selected = await showExpressiveModalSheet<String>(
                      context: context,
                      builder: (sheetContext) {
                        final sheetScheme = Theme.of(sheetContext).colorScheme;
                        final receive = !widget.debt.isYouOwe;
                        final options = [
                          (
                            id: 'main',
                            icon: Icons.account_balance_wallet_outlined,
                            title: 'Main Balance',
                          ),
                          (
                            id: 'savings',
                            icon: Icons.savings_outlined,
                            title: 'Savings',
                          ),
                        ];
                        return ExpressiveSheet(
                          title: receive ? 'Receive To' : 'Pay From',
                          body: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(options.length, (index) {
                              final option = options[index];
                              final selectedOption = _source == option.id;
                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: index == options.length - 1
                                      ? 0
                                      : AppShapes.groupedGap,
                                ),
                                child: ExpressivePressable(
                                  onTap: () =>
                                      Navigator.pop(sheetContext, option.id),
                                  color: selectedOption
                                      ? sheetScheme.primaryContainer
                                      : sheetScheme.surfaceContainerLowest,
                                  borderRadius: AppShapes.groupedCornerRadius(
                                    index,
                                    options.length,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          option.icon,
                                          color: selectedOption
                                              ? sheetScheme.onPrimaryContainer
                                              : sheetScheme.onSurfaceVariant,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            option.title,
                                            style: Theme.of(sheetContext)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                  color: selectedOption
                                                      ? sheetScheme
                                                            .onPrimaryContainer
                                                      : sheetScheme.onSurface,
                                                  fontWeight: selectedOption
                                                      ? FontWeight.w800
                                                      : FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                        if (selectedOption)
                                          Icon(
                                            Icons.check_rounded,
                                            color:
                                                sheetScheme.onPrimaryContainer,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        );
                      },
                    );

                    if (!mounted || selected == null) return;

                    setState(() => _source = selected);
                  },
                  icon: Icon(
                    _source == 'main'
                        ? Icons.account_balance_wallet_outlined
                        : Icons.savings_outlined,
                  ),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(_source == 'main' ? 'Main Balance' : 'Savings'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Note',
              hintText: 'Optional',
            ),
          ),
        ],
      ),
      footer: SizedBox(
        width: double.infinity,
        height: 50,
        child: FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.check_rounded),
          label: Text(
            widget.payment != null ? 'Save Changes' : 'Record Payment',
          ),
        ),
      ),
    );
  }
}
