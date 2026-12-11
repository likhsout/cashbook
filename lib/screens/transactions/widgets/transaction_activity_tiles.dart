import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shapes.dart';
import '../../../models/savings_transfer_model.dart';
import '../../../utils/money_formatter.dart';
import '../../../widgets/expressive_pressable.dart';
import 'transaction_models.dart';

class SavingsActivityTile extends StatelessWidget {
  final SavingsTransfer item;
  final VoidCallback onTap;
  final BorderRadius? borderRadius;

  const SavingsActivityTile({
    super.key,
    required this.item,
    required this.onTap,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final inkColor = item.isDeposit
        ? AppSemanticColors.savings(context)
        : AppSemanticColors.warning(context);
    final pill = AppSemanticColors.pillPair(context, inkColor);
    final radius =
        borderRadius ?? BorderRadius.circular(AppShapes.groupedOuterRadius);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppShapes.groupedGap),
      child: ExpressivePressable(
        onTap: onTap,
        color: scheme.surfaceContainer,
        elevated: true,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.isDeposit
                            ? 'Added to Savings'
                            : 'Withdrawn from Savings',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.note.isEmpty ? 'Internal Transfer' : item.note,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${item.isDeposit ? '+' : '-'}${MoneyFormatter.currency(item.amount)}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: inkColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      DateFormat('dd MMM, hh:mm a').format(item.date),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class DebtActivityTile extends StatelessWidget {
  final DebtActivity activity;
  final VoidCallback onTap;
  final BorderRadius? borderRadius;

  const DebtActivityTile({
    super.key,
    required this.activity,
    required this.onTap,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isOwe = activity.debt.isYouOwe;
    final pill = isOwe
        ? (
            background: scheme.errorContainer,
            foreground: scheme.onErrorContainer,
          )
        : (
            background: scheme.primaryContainer,
            foreground: scheme.onPrimaryContainer,
          );
    final inkColor = isOwe ? scheme.error : scheme.primary;
    final radius =
        borderRadius ?? BorderRadius.circular(AppShapes.groupedOuterRadius);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppShapes.groupedGap),
      child: ExpressivePressable(
        onTap: onTap,
        color: scheme.surfaceContainer,
        elevated: true,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                    activity.isPayment
                        ? Icons.payments_outlined
                        : Icons.handshake_outlined,
                    color: pill.foreground,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        activity.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      MoneyFormatter.currency(activity.amount),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: inkColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      DateFormat('dd MMM, hh:mm a').format(activity.date),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TransactionSwipeBackground extends StatelessWidget {
  final Alignment alignment;
  final IconData icon;
  final String label;
  final bool destructive;

  const TransactionSwipeBackground({
    super.key,
    required this.alignment,
    required this.icon,
    required this.label,
    required this.destructive,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = destructive ? scheme.errorContainer : scheme.primaryContainer;
    final fg = destructive
        ? scheme.onErrorContainer
        : scheme.onPrimaryContainer;
    final left = alignment == Alignment.centerLeft;

    return Container(
      margin: const EdgeInsets.only(bottom: AppShapes.groupedGap),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: alignment,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppShapes.groupedOuterRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!left) ...[
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Icon(icon, color: fg),
          if (left) ...[
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
