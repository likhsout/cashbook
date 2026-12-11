import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_shapes.dart';
import '../../../utils/money_formatter.dart';
import '../../../widgets/expressive_polygon.dart';

class DebtSummaryCard extends StatelessWidget {
  final String title;
  final int amount;
  final IconData icon;
  final Color color;

  const DebtSummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pill = AppSemanticColors.pillPair(context, color);

    return Container(
      padding: const EdgeInsets.all(14),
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
            child: Icon(icon, color: pill.foreground, size: 18),
          ),
          const SizedBox(height: 10),
          Text(title, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              MoneyFormatter.currency(amount),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: color,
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

class DebtNetPositionCard extends StatelessWidget {
  final int netPosition;
  final int openCount;
  final int overdueCount;
  final int dueSoonCount;

  const DebtNetPositionCard({
    super.key,
    required this.netPosition,
    required this.openCount,
    required this.overdueCount,
    required this.dueSoonCount,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final positive = netPosition >= 0;
    final containerColor = positive
        ? scheme.primaryContainer
        : scheme.errorContainer;
    final onContainerColor = positive
        ? scheme.onPrimaryContainer
        : scheme.onErrorContainer;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppShapes.heroCardRadius),
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: containerColor,
              borderRadius: BorderRadius.circular(AppShapes.heroCardRadius),
            ),
            child: Row(
              children: [
                ExpressivePolygonBadge(
                  icon: Icons.account_balance_wallet_outlined,
                  shape: positive
                      ? ExpressivePolygonShape.cookie7
                      : ExpressivePolygonShape.pentagon,
                  backgroundColor: positive ? scheme.primary : scheme.error,
                  iconColor: positive ? scheme.onPrimary : scheme.onError,
                  size: 38,
                  iconSize: 18,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        netPosition == 0
                            ? 'Balanced debt position'
                            : positive
                            ? 'Net owed to you'
                            : 'Net you owe',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: onContainerColor.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        MoneyFormatter.currency(netPosition.abs()),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: onContainerColor,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ],
                  ),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    DebtMiniPill(
                      icon: Icons.pending_actions_outlined,
                      label: '$openCount open',
                    ),
                    if (overdueCount > 0)
                      DebtMiniPill(
                        icon: Icons.warning_amber_rounded,
                        label: '$overdueCount late',
                      )
                    else if (dueSoonCount > 0)
                      DebtMiniPill(
                        icon: Icons.schedule_rounded,
                        label: '$dueSoonCount soon',
                      ),
                  ],
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: ExpressiveWatermark(
                shape: positive
                    ? ExpressivePolygonShape.cookie7
                    : ExpressivePolygonShape.pentagon,
                color: onContainerColor,
                watermarkSize: 96,
                offset: const Offset(18, -18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DebtMiniPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const DebtMiniPill({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: scheme.onSurface),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
