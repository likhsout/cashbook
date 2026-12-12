import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../models/savings_transfer_model.dart';
import '../../providers/savings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/amount_expression.dart';
import '../../utils/money_formatter.dart';
import '../../widgets/expressive_polygon.dart';
import '../../widgets/expressive_pressable.dart';
import '../../widgets/savings_transfer_sheet.dart';
import '../../widgets/section_header.dart';
import '../../widgets/smart_amount_field.dart';

class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key});

  Future<void> _edit(BuildContext context, SavingsTransfer item) async {
    final controller = TextEditingController(text: item.amount.toString());

    final amount = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(
          item.isDeposit ? 'Edit Savings Deposit' : 'Edit Withdrawal',
        ),
        content: SmartAmountField(
          controller: controller,
          autofocus: true,
          labelText: 'Amount',
          compact: true,
          onSubmitted: (_) {
            Navigator.pop(
              dialogContext,
              AmountExpression.evaluate(controller.text),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(
                dialogContext,
                AmountExpression.evaluate(controller.text),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (!context.mounted || amount == null || amount <= 0) return;

    final provider = context.read<SavingsProvider>();
    final success = await provider.updateTransfer(
      original: item,
      amount: amount,
    );

    if (!context.mounted) return;
    if (success) await _refreshMain(context, item);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Savings entry updated.'
              : provider.errorMessage ?? 'Could not update entry.',
        ),
      ),
    );
  }

  /// A transfer made against the main balance carries a ledger entry, so the
  /// main balance has to be re-read whenever such a transfer changes.
  static Future<void> _refreshMain(
    BuildContext context,
    SavingsTransfer item,
  ) async {
    if (!item.isLinkedToMain) return;
    await context.read<TransactionProvider>().loadTransactions();
  }

  Future<void> _delete(BuildContext context, SavingsTransfer item) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Delete savings entry?'),
            content: Text(
              item.isLinkedToMain
                  ? 'This changes your savings balance and reverses the matching Main Balance entry.'
                  : 'This changes your savings balance.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;

    if (!context.mounted || !confirmed) return;

    final provider = context.read<SavingsProvider>();
    final success = await provider.deleteTransfer(item);

    if (!context.mounted) return;

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Could not delete entry.'),
        ),
      );
      return;
    }

    await _refreshMain(context, item);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Savings entry deleted.'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              final restored = await provider.restoreTransfer(item);
              if (!context.mounted) return;
              if (restored) {
                await _refreshMain(context, item);
                return;
              }

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Could not restore savings entry.'),
                ),
              );
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final savings = context.watch<SavingsProvider>();
    final now = DateTime.now();

    final addedThisMonth = savings.items
        .where(
          (item) =>
              item.isDeposit &&
              item.date.year == now.year &&
              item.date.month == now.month,
        )
        .fold<int>(0, (sum, item) => sum + item.amount);

    final withdrawnThisMonth = savings.items
        .where(
          (item) =>
              !item.isDeposit &&
              item.date.year == now.year &&
              item.date.month == now.month,
        )
        .fold<int>(0, (sum, item) => sum + item.amount);

    final netThisMonth = addedThisMonth - withdrawnThisMonth;

    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Savings',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: savings.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppShapes.heroCardRadius),
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(
                        AppShapes.heroCardRadius,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ExpressivePolygonBadge(
                              icon: Icons.savings_outlined,
                              shape: ExpressivePolygonShape.clover4,
                              backgroundColor: scheme.primary,
                              iconColor: scheme.onPrimary,
                              size: 40,
                              iconSize: 20,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Savings Balance',
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(color: scheme.onPrimaryContainer),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          MoneyFormatter.currency(savings.balance),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: FilledButton.icon(
                                  onPressed: () => showSavingsTransferSheet(
                                    context,
                                    deposit: true,
                                  ),
                                  icon: const Icon(Icons.add_rounded),
                                  label: const Text('Add'),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SizedBox(
                                height: 48,
                                child: FilledButton.tonalIcon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor:
                                        scheme.surfaceContainerLowest,
                                    foregroundColor: scheme.onSurface,
                                  ),
                                  onPressed: savings.balance <= 0
                                      ? null
                                      : () => showSavingsTransferSheet(
                                          context,
                                          deposit: false,
                                        ),
                                  icon: const Icon(Icons.undo_rounded),
                                  label: const Text('Withdraw'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ExpressiveWatermark(
                        shape: ExpressivePolygonShape.clover4,
                        color: scheme.onPrimaryContainer,
                        watermarkSize: 120,
                        offset: const Offset(20, -20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SavingsMetric(
                    label: 'Added',
                    value: MoneyFormatter.currency(addedThisMonth),
                    icon: Icons.add_circle_outline_rounded,
                    color: AppSemanticColors.savings(context),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SavingsMetric(
                    label: 'Withdrawn',
                    value: MoneyFormatter.currency(withdrawnThisMonth),
                    icon: Icons.remove_circle_outline_rounded,
                    color: AppSemanticColors.warning(context),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SavingsMetric(
                    label: 'Net',
                    value: MoneyFormatter.currency(netThisMonth),
                    icon: Icons.swap_vert_rounded,
                    color: netThisMonth >= 0
                        ? AppSemanticColors.savings(context)
                        : AppSemanticColors.warning(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const SectionHeader(title: 'History'),
            const SizedBox(height: 10),
            if (savings.items.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  boxShadow: AppDepth.card(context),
                  border: AppDepth.edge(context),
                  borderRadius: BorderRadius.circular(
                    AppShapes.chartCardRadius,
                  ),
                ),
                child: Column(
                  children: [
                    ExpressivePolygonBadge(
                      icon: Icons.savings_outlined,
                      shape: ExpressivePolygonShape.clover4,
                      backgroundColor: scheme.secondaryContainer,
                      iconColor: scheme.onSecondaryContainer,
                      size: 56,
                      iconSize: 26,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No savings activity yet.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              )
            else
              ...List.generate(savings.items.length, (index) {
                final item = savings.items[index];
                final color = item.isDeposit
                    ? AppSemanticColors.savings(context)
                    : AppSemanticColors.warning(context);
                final pill = AppSemanticColors.pillPair(context, color);
                final radius = AppShapes.groupedCornerRadius(
                  index,
                  savings.items.length,
                );

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == savings.items.length - 1
                        ? 0
                        : AppShapes.groupedGap,
                  ),
                  child: ExpressivePressable(
                    onTap: () => _edit(context, item),
                    onLongPress: () => _delete(context, item),
                    color: scheme.surfaceContainer,
                    elevated: true,
                    borderRadius: radius,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: pill.background,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              item.isDeposit
                                  ? Icons.savings_outlined
                                  : Icons.undo_rounded,
                              color: pill.foreground,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.isDeposit
                                      ? (item.isLinkedToMain
                                            ? 'Added from Main Balance'
                                            : 'Added to Savings')
                                      : (item.isLinkedToMain
                                            ? 'Withdrawn to Main Balance'
                                            : 'Withdrawn from Savings'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.note.isEmpty
                                      ? DateFormat(
                                          'dd MMM yyyy, hh:mm a',
                                        ).format(item.date)
                                      : '${DateFormat('dd MMM yyyy, hh:mm a').format(item.date)}\n${item.note}',
                                  maxLines: item.note.isEmpty ? 1 : 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 118),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                '${item.isDeposit ? '+' : '-'}${MoneyFormatter.currency(item.amount)}',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      color: color,
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            if (savings.items.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Tap an entry to edit. Long-press to delete.',
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SavingsMetric extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SavingsMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pill = AppSemanticColors.pillPair(context, color);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        boxShadow: AppDepth.card(context),
        border: AppDepth.edge(context),
        borderRadius: BorderRadius.circular(AppShapes.standaloneRowRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: pill.background,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: pill.foreground),
          ),
          const SizedBox(height: 10),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
