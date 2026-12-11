import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_shapes.dart';
import '../../../utils/money_formatter.dart';

class MonthlyCashflowData {
  final String monthLabel;
  final int income;
  final int expense;
  final DateTime date;

  const MonthlyCashflowData({
    required this.monthLabel,
    required this.income,
    required this.expense,
    required this.date,
  });

  int get net => income - expense;
}

class CashflowBarChart extends StatefulWidget {
  final List<MonthlyCashflowData> months;
  final ValueChanged<MonthlyCashflowData?>? onMonthSelected;

  const CashflowBarChart({
    super.key,
    required this.months,
    this.onMonthSelected,
  });

  @override
  State<CashflowBarChart> createState() => _CashflowBarChartState();
}

class _CashflowBarChartState extends State<CashflowBarChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: AppMotion.standardCurve,
    );
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant CashflowBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.months != widget.months) {
      _controller.forward(from: 0.0);
      _selectedIndex = null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (widget.months.isEmpty) {
      return const SizedBox.shrink();
    }

    final maxVal = widget.months.fold<int>(
      1000,
      (max, m) => math.max(max, math.max(m.income, m.expense)),
    );

    final selected =
        _selectedIndex != null && _selectedIndex! < widget.months.length
        ? widget.months[_selectedIndex!]
        : null;

    final avgExpense =
        widget.months.fold<int>(0, (s, m) => s + m.expense) /
        widget.months.length;
    final avgFraction = maxVal > 0
        ? (avgExpense / maxVal).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        boxShadow: AppDepth.card(context),
        border: AppDepth.edge(context),
        borderRadius: BorderRadius.circular(AppShapes.chartCardRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cashflow Trend',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Income vs Expense history',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  _LegendPill(
                    label: 'In',
                    color: AppSemanticColors.incomeAccent(context),
                  ),
                  const SizedBox(width: 8),
                  _LegendPill(
                    label: 'Out',
                    color: AppSemanticColors.expenseAccent(context),
                  ),
                ],
              ),
            ],
          ),
          if (selected != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    selected.monthLabel,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Row(
                    children: [
                      Text('Net: ', style: theme.textTheme.bodySmall),
                      Text(
                        '${selected.net >= 0 ? '+' : ''}${MoneyFormatter.currency(selected.net)}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: selected.net >= 0
                              ? AppSemanticColors.income(context)
                              : AppSemanticColors.expense(context),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            height: 140,
            child: Stack(
              children: [
                if (avgFraction > 0.02)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 12 + (100.0 * (1.0 - avgFraction)),
                    child: CustomPaint(
                      size: const Size(double.infinity, 1),
                      painter: _DashedGuidelinePainter(
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final itemWidth =
                            constraints.maxWidth / widget.months.length;

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (var i = 0; i < widget.months.length; i++) ...[
                              _MonthBarColumn(
                                data: widget.months[i],
                                maxValue: maxVal,
                                progress: _animation.value,
                                isSelected: _selectedIndex == i,
                                width: itemWidth,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _selectedIndex = (_selectedIndex == i)
                                        ? null
                                        : i;
                                  });
                                  widget.onMonthSelected?.call(
                                    _selectedIndex != null
                                        ? widget.months[i]
                                        : null,
                                  );
                                },
                              ),
                            ],
                          ],
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthBarColumn extends StatelessWidget {
  final MonthlyCashflowData data;
  final int maxValue;
  final double progress;
  final bool isSelected;
  final double width;
  final VoidCallback onTap;

  const _MonthBarColumn({
    required this.data,
    required this.maxValue,
    required this.progress,
    required this.isSelected,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const barMaxHeight = 100.0;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final barWidth = math.max(5.0, math.min(12.0, (width - 18) / 2));
    final trackColor = Color.alphaBlend(
      scheme.onSurface.withValues(alpha: 0.06),
      scheme.surfaceContainerHighest,
    );

    final incomeHeight =
        (maxValue > 0 ? (data.income / maxValue) : 0.0) *
        barMaxHeight *
        progress;
    final expenseHeight =
        (maxValue > 0 ? (data.expense / maxValue) : 0.0) *
        barMaxHeight *
        progress;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: isSelected
              ? scheme.primaryContainer.withValues(alpha: 0.45)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            SizedBox(
              height: barMaxHeight,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _CapsuleBar(
                    width: barWidth,
                    height: barMaxHeight,
                    fillHeight: incomeHeight,
                    trackColor: trackColor,
                    fillColor: AppSemanticColors.incomeAccent(context),
                  ),
                  const SizedBox(width: 4),
                  _CapsuleBar(
                    width: barWidth,
                    height: barMaxHeight,
                    fillHeight: expenseHeight,
                    trackColor: trackColor,
                    fillColor: AppSemanticColors.expenseAccent(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              data.monthLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CapsuleBar extends StatelessWidget {
  final double width;
  final double height;
  final double fillHeight;
  final Color trackColor;
  final Color fillColor;

  const _CapsuleBar({
    required this.width,
    required this.height,
    required this.fillHeight,
    required this.trackColor,
    required this.fillColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.bottomCenter,
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Container(
        width: width,
        height: fillHeight <= 0 ? 0 : math.max(width, fillHeight),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _DashedGuidelinePainter extends CustomPainter {
  final Color color;

  _DashedGuidelinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(math.min(x + dashWidth, size.width), 0),
        paint,
      );
      x += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedGuidelinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _LegendPill extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
