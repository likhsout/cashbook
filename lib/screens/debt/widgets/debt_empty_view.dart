import 'package:flutter/material.dart';

import '../../../core/theme/app_shapes.dart';
import '../../../widgets/expressive_polygon.dart';

class DebtEmptyView extends StatelessWidget {
  final bool hasFilters;
  final VoidCallback onAdd;
  final VoidCallback onReset;

  const DebtEmptyView({
    super.key,
    required this.hasFilters,
    required this.onAdd,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        boxShadow: AppDepth.card(context),
        border: AppDepth.edge(context),
        borderRadius: BorderRadius.circular(AppShapes.chartCardRadius),
      ),
      child: Column(
        children: [
          ExpressivePolygonBadge(
            icon: hasFilters
                ? Icons.search_off_rounded
                : Icons.handshake_outlined,
            shape: hasFilters
                ? ExpressivePolygonShape.pentagon
                : ExpressivePolygonShape.clover4,
            backgroundColor: hasFilters
                ? scheme.errorContainer
                : scheme.secondaryContainer,
            iconColor: hasFilters
                ? scheme.onErrorContainer
                : scheme.onSecondaryContainer,
            size: 56,
            iconSize: 26,
          ),
          const SizedBox(height: 14),
          Text(
            hasFilters ? 'No matching debt' : 'No debt records',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          Text(
            hasFilters
                ? 'Try resetting search or filters.'
                : 'Track money you owe or money others owe you.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          if (hasFilters)
            FilledButton.tonalIcon(
              onPressed: onReset,
              icon: const Icon(Icons.restart_alt_rounded),
              label: const Text('Reset'),
            )
          else
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Debt'),
            ),
        ],
      ),
    );
  }
}
