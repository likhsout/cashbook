import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shapes.dart';
import '../../../models/debt_model.dart';
import '../../../models/debt_payment_model.dart';
import '../../../providers/debt_provider.dart';
import '../../../utils/money_formatter.dart';
import '../../../widgets/expressive_pressable.dart';
import '../../../widgets/expressive_sheet.dart';
import 'debt_card.dart';
import 'debt_due_extension_sheet.dart';
import 'debt_models.dart';

class DebtDetailsSheet extends StatelessWidget {
  final DebtItem item;
  final VoidCallback onEdit;
  final VoidCallback onExtend;
  final VoidCallback onAddPayment;
  final void Function(DebtPayment payment) onEditPayment;
  final void Function(DebtPayment payment) onDeletePayment;
  final VoidCallback onDeleteDebt;

  const DebtDetailsSheet({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onExtend,
    required this.onAddPayment,
    required this.onEditPayment,
    required this.onDeletePayment,
    required this.onDeleteDebt,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<DebtProvider>(
      builder: (context, provider, _) {
        final remaining = provider.remainingFor(item);
        final paid = provider.paidFor(item);
        final progress = provider.progressFor(item);
        final payments = provider.paymentsFor(item);
        final extensions = provider.extensionsFor(item);
        final status = provider.statusFor(item);
        final scheme = Theme.of(context).colorScheme;
        final color = item.isYouOwe
            ? AppSemanticColors.expense(context)
            : AppSemanticColors.income(context);
        final pill = AppSemanticColors.pillPair(context, color);

        return ExpressiveSheet(
          title: item.person,
          subtitle: item.isYouOwe ? 'You owe' : 'Owed to you',
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: pill.background,
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.isYouOwe
                  ? Icons.call_made_rounded
                  : Icons.call_received_rounded,
              color: pill.foreground,
              size: 20,
            ),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: StatusPill(
                  label: status,
                  color: debtStatusColor(context, status),
                ),
              ),
              const SizedBox(height: 12),
              AmountSummaryCard(
                original: item.amount,
                paid: paid,
                remaining: remaining,
                progress: progress,
              ),
              const SizedBox(height: 14),
              if (item.dueDate != null)
                DueBanner(
                  dueDate: item.dueDate!,
                  isPaid: remaining <= 0,
                  extensionCount: extensions.length,
                ),
              if (item.dueDate != null) const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(
                    AppShapes.standaloneRowRadius,
                  ),
                ),
                child: Column(
                  children: [
                    InfoRowItem(
                      icon: Icons.calendar_today_outlined,
                      label: 'Created',
                      value: DateFormat('dd MMM yyyy').format(item.createdAt),
                    ),
                    InfoRowItem(
                      icon: Icons.event_outlined,
                      label: 'Due',
                      value: item.dueDate == null
                          ? 'No due date'
                          : DateFormat('dd MMM yyyy').format(item.dueDate!),
                    ),
                    if (item.note.isNotEmpty)
                      InfoRowItem(
                        icon: Icons.notes_rounded,
                        label: 'Note',
                        value: item.note,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          backgroundColor: scheme.surfaceContainerLowest,
                          foregroundColor: scheme.onSurface,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: () {
                          Navigator.pop(context);
                          onEdit();
                        },
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const FittedBox(
                          child: Text(
                            'Edit Debt',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (remaining > 0) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(
                            backgroundColor: scheme.surfaceContainerLowest,
                            foregroundColor: scheme.onSurface,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            onExtend();
                          },
                          icon: const Icon(
                            Icons.event_repeat_rounded,
                            size: 18,
                          ),
                          label: FittedBox(
                            child: Text(
                              item.dueDate == null
                                  ? 'Set Due Date'
                                  : 'Extend Date',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (remaining > 0) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      onAddPayment();
                    },
                    icon: const Icon(Icons.payments_outlined, size: 19),
                    label: Text(
                      'Add Payment • ${MoneyFormatter.currency(remaining)} remaining',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
              if (extensions.isNotEmpty) ...[
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'DUE DATE HISTORY',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                            ),
                      ),
                    ),
                    Text(
                      '${extensions.length} extension${extensions.length == 1 ? '' : 's'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...extensions.map(
                  (extension) => DueExtensionHistoryTile(extension: extension),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'PAYMENT HISTORY',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  Text(
                    '${payments.length}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (payments.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(
                      AppShapes.standaloneRowRadius,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'No payments recorded yet.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                )
              else
                ...List.generate(payments.length, (index) {
                  final payment = payments[index];
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index == payments.length - 1
                          ? 0
                          : AppShapes.groupedGap,
                    ),
                    child: ExpressivePressable(
                      color: scheme.surfaceContainerLowest,
                      borderRadius: AppShapes.groupedCornerRadius(
                        index,
                        payments.length,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: scheme.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.check_circle_outline_rounded,
                                size: 18,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    MoneyFormatter.currency(payment.amount),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    [
                                      DateFormat(
                                        'dd MMM yyyy',
                                      ).format(payment.date),
                                      payment.source == 'savings'
                                          ? (item.isYouOwe
                                                ? 'Paid from Savings'
                                                : 'Received to Savings')
                                          : (item.isYouOwe
                                                ? 'Paid from Main Balance'
                                                : 'Received to Main Balance'),
                                      if (payment.note.isNotEmpty) payment.note,
                                    ].join(' • '),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Edit payment',
                              onPressed: () {
                                Navigator.pop(context);
                                onEditPayment(payment);
                              },
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Delete payment',
                              onPressed: () {
                                Navigator.pop(context);
                                onDeletePayment(payment);
                              },
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    onDeleteDebt();
                  },
                  icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
                  label: Text(
                    'Delete Debt',
                    style: TextStyle(color: scheme.error),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
