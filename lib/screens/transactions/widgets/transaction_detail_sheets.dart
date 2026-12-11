import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shapes.dart';
import '../../../models/savings_transfer_model.dart';
import '../../../models/transaction_model.dart';
import '../../../utils/money_formatter.dart';
import '../../../widgets/expressive_polygon.dart';
import '../../../widgets/expressive_sheet.dart';
import 'transaction_models.dart';

class CashDetailSheet extends StatelessWidget {
  final CashTransaction item;

  const CashDetailSheet({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = item.isIncome
        ? AppSemanticColors.income(context)
        : AppSemanticColors.expense(context);

    return ExpressiveSheet(
      title: 'Entry Details',
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DetailHero(
            icon: item.isIncome
                ? Icons.south_west_rounded
                : Icons.north_east_rounded,
            color: color,
            amount:
                '${item.isIncome ? '+' : '-'}${MoneyFormatter.currency(item.amount)}',
            title: item.cleanNote.isEmpty ? item.category : item.cleanNote,
            badge: item.isIncome ? 'Cash In' : 'Cash Out',
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(
                AppShapes.standaloneRowRadius,
              ),
            ),
            child: Column(
              children: [
                if (item.customBook != null)
                  DetailRow(
                    icon: Icons.folder_special_outlined,
                    label: 'Book',
                    value: item.customBook!,
                  ),
                DetailRow(
                  icon: Icons.category_outlined,
                  label: 'Category',
                  value: item.category,
                ),
                DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: DateFormat('dd MMMM yyyy').format(item.date),
                ),
                DetailRow(
                  icon: Icons.schedule_rounded,
                  label: 'Time',
                  value: DateFormat('hh:mm a').format(item.date),
                ),
                if (item.cleanNote.isNotEmpty)
                  DetailRow(
                    icon: Icons.notes_rounded,
                    label: 'Note',
                    value: item.cleanNote,
                  ),
              ],
            ),
          ),
        ],
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: scheme.surfaceContainerLowest,
                    foregroundColor: scheme.onSurface,
                  ),
                  onPressed: () => Navigator.pop(context, CashAction.duplicate),
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Duplicate'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(context, CashAction.edit),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => Navigator.pop(context, CashAction.delete),
              icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
              label: Text(
                'Delete Transaction',
                style: TextStyle(color: scheme.error),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SavingsDetailSheet extends StatelessWidget {
  final SavingsTransfer item;

  const SavingsDetailSheet({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = item.isDeposit
        ? AppSemanticColors.savings(context)
        : AppSemanticColors.warning(context);

    return ExpressiveSheet(
      title: 'Savings Transfer',
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DetailHero(
            icon: item.isDeposit ? Icons.savings_outlined : Icons.undo_rounded,
            color: color,
            amount:
                '${item.isDeposit ? '+' : '-'}${MoneyFormatter.currency(item.amount)}',
            title: item.isDeposit
                ? 'Added to Savings'
                : 'Withdrawn from Savings',
            badge: 'Savings',
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(
                AppShapes.standaloneRowRadius,
              ),
            ),
            child: Column(
              children: [
                DetailRow(
                  icon: Icons.swap_horiz_rounded,
                  label: 'Type',
                  value: item.isDeposit ? 'Deposit' : 'Withdrawal',
                ),
                DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: DateFormat('dd MMMM yyyy').format(item.date),
                ),
                DetailRow(
                  icon: Icons.schedule_rounded,
                  label: 'Time',
                  value: DateFormat('hh:mm a').format(item.date),
                ),
                if (item.note.isNotEmpty)
                  DetailRow(
                    icon: Icons.notes_rounded,
                    label: 'Note',
                    value: item.note,
                  ),
              ],
            ),
          ),
        ],
      ),
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.savings_outlined),
              label: const Text('Manage Savings'),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Savings transfers do not count as income or expense.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class DetailHero extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String amount;
  final String title;
  final String badge;

  const DetailHero({
    super.key,
    required this.icon,
    required this.color,
    required this.amount,
    required this.title,
    required this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final pill = AppSemanticColors.pillPair(context, color);

    return Column(
      children: [
        ExpressivePolygonBadge(
          icon: icon,
          shape: ExpressivePolygonShape.cookie9,
          backgroundColor: pill.background,
          iconColor: pill.foreground,
          size: 62,
          iconSize: 28,
        ),
        const SizedBox(height: 12),
        Text(
          amount,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: pill.background,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            badge,
            style: TextStyle(
              color: pill.foreground,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const DetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 72,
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
