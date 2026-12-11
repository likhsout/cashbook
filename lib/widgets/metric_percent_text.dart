import 'package:flutter/material.dart';

/// Displays tabular numerical metrics with a lifted superscript `%` sign,
/// avoiding inline font overrides by deriving directly from `Theme.of(context)`.
class MetricPercentText extends StatelessWidget {
  final String value;
  final TextStyle? style;
  final bool showPercent;

  const MetricPercentText(
    this.value, {
    super.key,
    this.style,
    this.showPercent = true,
  });

  @override
  Widget build(BuildContext context) {
    final baseStyle = (style ?? Theme.of(context).textTheme.headlineMedium!)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    final fontSize = baseStyle.fontSize ?? 24.0;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: value, style: baseStyle),
          if (showPercent)
            WidgetSpan(
              alignment: PlaceholderAlignment.top,
              child: Transform.translate(
                offset: Offset(1, fontSize * 0.08),
                child: Text(
                  '%',
                  style: baseStyle.copyWith(
                    fontSize: fontSize * 0.56,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
