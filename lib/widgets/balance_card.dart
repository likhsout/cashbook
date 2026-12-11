import 'package:flutter/material.dart';

import '../core/theme/app_shapes.dart';
import '../utils/money_formatter.dart';
import 'expressive_polygon.dart';

class BalanceCard extends StatelessWidget {
  final int balance;
  final bool isHidden;
  final VoidCallback onToggleVisibility;

  const BalanceCard({
    super.key,
    required this.balance,
    required this.isHidden,
    required this.onToggleVisibility,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = scheme.primaryContainer;
    final fg = scheme.onPrimaryContainer;
    final chipBg = scheme.surfaceContainerLowest;

    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppShapes.heroCardRadius),
        boxShadow: AppDepth.hero(context, bg),
      ),
      child: Stack(
        children: [
          ExpressiveWatermark(
            shape: ExpressivePolygonShape.sunny,
            color: fg,
            watermarkSize: 130,
            alignment: Alignment.topRight,
            offset: const Offset(24, -24),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'CURRENT BALANCE',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: fg.withValues(alpha: 0.78),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: isHidden ? 'Show balance' : 'Hide balance',
                      onPressed: onToggleVisibility,
                      style: IconButton.styleFrom(
                        foregroundColor: fg,
                        backgroundColor: chipBg,
                        minimumSize: const Size(40, 40),
                      ),
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          isHidden
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          key: ValueKey(isHidden),
                          size: 19,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) =>
                      FadeTransition(opacity: animation, child: child),
                  child: FittedBox(
                    key: ValueKey(isHidden),
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      isHidden
                          ? '${MoneyFormatter.currencySymbol} ••••••'
                          : MoneyFormatter.currency(balance),
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: fg,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        balance >= 0
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        color: fg,
                        size: 17,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          balance >= 0
                              ? 'You are in a positive balance.'
                              : 'Cash out is higher than cash in.',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
