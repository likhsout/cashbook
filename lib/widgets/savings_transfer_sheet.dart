import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/savings_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/amount_expression.dart';
import '../utils/money_formatter.dart';
import 'expressive_sheet.dart';
import 'smart_amount_field.dart';

Future<bool?> showSavingsTransferSheet(
  BuildContext context, {
  required bool deposit,
}) {
  return showExpressiveModalSheet<bool>(
    context: context,
    builder: (_) => _SavingsTransferSheet(deposit: deposit),
  );
}

class _SavingsTransferSheet extends StatefulWidget {
  final bool deposit;

  const _SavingsTransferSheet({required this.deposit});

  @override
  State<_SavingsTransferSheet> createState() => _SavingsTransferSheetState();
}

class _SavingsTransferSheetState extends State<_SavingsTransferSheet> {
  final _controller = TextEditingController();
  final _noteController = TextEditingController();
  bool _saving = false;

  /// Whether the money moves against the main balance. Off by default, so a
  /// transfer leaves the main balance alone unless the user asks otherwise.
  bool _useMain = false;

  @override
  void dispose() {
    _controller.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    final amount = AmountExpression.evaluate(_controller.text) ?? 0;
    final savings = context.read<SavingsProvider>();

    if (amount <= 0) {
      _message('Enter a valid amount.');
      return;
    }

    if (!widget.deposit && amount > savings.balance) {
      _message('Not enough savings balance.');
      return;
    }

    setState(() => _saving = true);

    final note = _noteController.text.trim();

    final success = widget.deposit
        ? await savings.deposit(amount: amount, note: note, fromMain: _useMain)
        : await savings.withdraw(amount: amount, note: note, toMain: _useMain);

    if (!mounted) return;

    if (success) {
      if (_useMain) {
        await context.read<TransactionProvider>().loadTransactions();
        if (!mounted) return;
      }
      await HapticFeedback.mediumImpact();
      if (!mounted) return;
      Navigator.pop(context, true);
    } else {
      setState(() => _saving = false);
      _message(savings.errorMessage ?? 'Could not update savings.');
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final savings = context.watch<SavingsProvider>();

    return ExpressiveSheet(
      title: widget.deposit ? 'Add to Savings' : 'Withdraw from Savings',
      subtitle: widget.deposit
          ? 'Current Savings: ${MoneyFormatter.currency(savings.balance)}'
          : 'Available in Savings: ${MoneyFormatter.currency(savings.balance)}',
      body: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SmartAmountField(
            controller: _controller,
            autofocus: true,
            labelText: 'Amount',
            compact: true,
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 14),
          Text(
            widget.deposit ? 'From' : 'To',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                const ButtonSegment(
                  value: true,
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  label: Text('Main Balance'),
                ),
                ButtonSegment(
                  value: false,
                  icon: Icon(
                    widget.deposit
                        ? Icons.add_card_outlined
                        : Icons.shopping_bag_outlined,
                  ),
                  label: Text(
                    widget.deposit ? 'Other source' : 'Spent elsewhere',
                  ),
                ),
              ],
              selected: {_useMain},
              onSelectionChanged: _saving
                  ? null
                  : (selection) => setState(() => _useMain = selection.first),
            ),
          ),
          const SizedBox(height: 8),
          if (_useMain)
            Builder(
              builder: (context) {
                final mainBalance = context
                    .watch<TransactionProvider>()
                    .balance;
                return Text(
                  widget.deposit
                      ? 'Main Balance ${MoneyFormatter.currency(mainBalance)} will go down by this amount.'
                      : 'Main Balance ${MoneyFormatter.currency(mainBalance)} will go up by this amount.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                );
              },
            )
          else
            Text(
              'Main Balance stays the same.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          const SizedBox(height: 14),
          TextField(
            controller: _noteController,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Note',
              hintText: 'Optional',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
        ],
      ),
      footer: SizedBox(
        width: double.infinity,
        height: 50,
        child: FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: Icon(
            widget.deposit ? Icons.savings_outlined : Icons.undo_rounded,
          ),
          label: Text(
            _saving
                ? 'Saving...'
                : widget.deposit
                ? 'Add to Savings'
                : 'Withdraw',
          ),
        ),
      ),
    );
  }
}
