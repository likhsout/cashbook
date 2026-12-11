import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_shapes.dart';
import '../utils/category_icon.dart';
import '../utils/money_formatter.dart';
import 'expressive_pressable.dart';

class TransactionTile extends StatelessWidget {
  final String title;
  final String category;
  final int amount;
  final bool isIncome;
  final String? dateLabel;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? margin;

  const TransactionTile({
    super.key,
    required this.title,
    required this.category,
    required this.amount,
    required this.isIncome,
    this.dateLabel,
    this.onTap,
    this.borderRadius,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final inkColor = isIncome
        ? AppSemanticColors.income(context)
        : AppSemanticColors.expense(context);
    final pill = AppSemanticColors.pillPair(context, inkColor);
    final radius =
        borderRadius ?? BorderRadius.circular(AppShapes.groupedOuterRadius);

    return Padding(
      padding: margin ?? const EdgeInsets.only(bottom: AppShapes.groupedGap),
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
                    CategoryIcon.forName(category, isIncome: isIncome),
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
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        dateLabel == null ? category : '$category • $dateLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${isIncome ? '+' : '-'}${MoneyFormatter.currency(amount)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: inkColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
