import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shapes.dart';
import '../../../widgets/expressive_pressable.dart';
import '../../../widgets/expressive_sheet.dart';
import 'transaction_models.dart';

class TransactionQuickSheet extends StatelessWidget {
  const TransactionQuickSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        icon: Icons.south_west_rounded,
        title: 'Cash In',
        color: AppSemanticColors.income(context),
        action: TransactionQuickAction.cashIn,
      ),
      (
        icon: Icons.north_east_rounded,
        title: 'Cash Out',
        color: AppSemanticColors.expense(context),
        action: TransactionQuickAction.cashOut,
      ),
      (
        icon: Icons.savings_outlined,
        title: 'Add to Savings',
        color: AppSemanticColors.savings(context),
        action: TransactionQuickAction.savings,
      ),
      (
        icon: Icons.handshake_outlined,
        title: 'Add Debt',
        color: Theme.of(context).colorScheme.primary,
        action: TransactionQuickAction.debt,
      ),
    ];

    return ExpressiveSheet(
      title: 'Quick Add',
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(items.length, (index) {
          final item = items[index];
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == items.length - 1 ? 0 : AppShapes.groupedGap,
            ),
            child: TransactionQuickTile(
              icon: item.icon,
              title: item.title,
              color: item.color,
              borderRadius: AppShapes.groupedCornerRadius(index, items.length),
              onTap: () => Navigator.pop(context, item.action),
            ),
          );
        }),
      ),
    );
  }
}

class TransactionQuickTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;
  final BorderRadius? borderRadius;

  const TransactionQuickTile({
    super.key,
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pill = AppSemanticColors.pillPair(context, color);

    return ExpressivePressable(
      onTap: onTap,
      color: scheme.surfaceContainerLowest,
      borderRadius:
          borderRadius ?? BorderRadius.circular(AppShapes.standaloneRowRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: pill.background,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: pill.foreground),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
