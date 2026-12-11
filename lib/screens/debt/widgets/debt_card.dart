import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shapes.dart';
import '../../../models/debt_model.dart';
import '../../../utils/money_formatter.dart';
import '../../../widgets/expressive_pressable.dart';
import '../../../widgets/expressive_progress.dart';
import '../../../widgets/metric_percent_text.dart';
import 'debt_models.dart';

class DebtTile extends StatelessWidget {
  final DebtItem item;
  final int remaining;
  final int paid;
  final double progress;
  final String status;
  final int extensionCount;
  final VoidCallback onTap;
  final VoidCallback? onPayment;
  final BorderRadius? borderRadius;

  const DebtTile({
    super.key,
    required this.item,
    required this.remaining,
    required this.paid,
    required this.progress,
    required this.status,
    required this.extensionCount,
    required this.onTap,
    required this.onPayment,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = item.isYouOwe
        ? AppSemanticColors.expense(context)
        : AppSemanticColors.income(context);
    final pill = AppSemanticColors.pillPair(context, color);
    final statusColor = debtStatusColor(context, status);
    final paidOut = status == 'Paid';
    final effectiveRadius =
        borderRadius ?? BorderRadius.circular(AppShapes.standaloneRowRadius);

    return ExpressivePressable(
      onTap: onTap,
      color: scheme.surfaceContainer,
      elevated: true,
      borderRadius: effectiveRadius,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          14,
          paidOut ? 11 : 12,
          14,
          paidOut ? 11 : 12,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: pill.background,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item.isYouOwe
                        ? Icons.call_made_rounded
                        : Icons.call_received_rounded,
                    color: pill.foreground,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.person,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusPill(label: status, color: statusColor),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.isYouOwe ? 'You owe' : 'Owed to you',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                FittedBox(
                  child: Text(
                    MoneyFormatter.currency(remaining),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
            if (!paidOut) ...[
              const SizedBox(height: 10),
              ExpressiveProgress(
                value: progress,
                height: 6,
                color: statusColor,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.dueDate == null
                          ? paid <= 0
                                ? 'No due date'
                                : '${(progress * 100).toStringAsFixed(0)}% paid'
                          : '${debtDueText(item.dueDate!, false)}'
                                '${extensionCount > 0 ? ' • Extended ${extensionCount}x' : ''}'
                                '${paid > 0 ? ' • ${(progress * 100).toStringAsFixed(0)}% paid' : ''}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: item.dueDate == null ? null : statusColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  if (onPayment != null) ...[
                    const SizedBox(width: 10),
                    RecordPaymentButton(onPressed: onPayment!),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class RecordPaymentButton extends StatelessWidget {
  final VoidCallback onPressed;

  const RecordPaymentButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: ExpressivePressable(
        onTap: onPressed,
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.payments_outlined,
                size: 16,
                color: scheme.onSecondaryContainer,
              ),
              const SizedBox(width: 6),
              Text(
                'Pay',
                maxLines: 1,
                style: TextStyle(
                  color: scheme.onSecondaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AmountSummaryCard extends StatelessWidget {
  final int original;
  final int paid;
  final int remaining;
  final double progress;

  const AmountSummaryCard({
    super.key,
    required this.original,
    required this.paid,
    required this.remaining,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppShapes.heroCardRadius),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: MiniAmount(label: 'Original', amount: original),
              ),
              Expanded(
                child: MiniAmount(label: 'Paid', amount: paid),
              ),
              Expanded(
                child: MiniAmount(label: 'Remaining', amount: remaining),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ExpressiveProgress(value: progress, height: 8),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MetricPercentText(
                  (progress * 100).toStringAsFixed(0),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(' paid', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MiniAmount extends StatelessWidget {
  final String label;
  final int amount;

  const MiniAmount({super.key, required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 5),
        FittedBox(
          child: Text(
            MoneyFormatter.currency(amount),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

class DueBanner extends StatelessWidget {
  final DateTime dueDate;
  final bool isPaid;
  final int extensionCount;

  const DueBanner({
    super.key,
    required this.dueDate,
    required this.isPaid,
    this.extensionCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final text = debtDueText(dueDate, isPaid);
    final overdue = text.contains('overdue');
    final color = overdue
        ? AppSemanticColors.expense(context)
        : Theme.of(context).colorScheme.primary;
    final pill = AppSemanticColors.pillPair(context, color);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: pill.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            overdue ? Icons.warning_amber_rounded : Icons.schedule_rounded,
            color: pill.foreground,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              extensionCount > 0 ? '$text • Extended ${extensionCount}x' : text,
              style: TextStyle(
                color: pill.foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class InfoRowItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const InfoRowItem({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          SizedBox(
            width: 66,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const StatusPill({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    final pill = AppSemanticColors.pillPair(context, color);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: pill.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: pill.foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class DebtCustomFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const DebtCustomFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: ExpressivePressable(
        onTap: onTap,
        color: selected ? scheme.primaryContainer : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
