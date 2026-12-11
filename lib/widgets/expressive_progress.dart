import 'package:flutter/material.dart';

import '../core/theme/app_motion.dart';

/// Thick `8.dp` full-pill progress bar that enforces explicit outer bounds so
/// unconstrained `Column`s never collapse it to `0 x 0`, supports nullable
/// indeterminate animation, and uses `6%` `onSurface` blended onto
/// `surfaceContainerHighest` for clear track contrast.
class ExpressiveProgress extends StatefulWidget {
  final double? value;
  final double height;
  final Color? color;
  final Color? trackColor;

  const ExpressiveProgress({
    super.key,
    required this.value,
    this.height = 8.0,
    this.color,
    this.trackColor,
  });

  @override
  State<ExpressiveProgress> createState() => _ExpressiveProgressState();
}

class _ExpressiveProgressState extends State<ExpressiveProgress>
    with SingleTickerProviderStateMixin {
  AnimationController? _indeterminateController;

  @override
  void initState() {
    super.initState();
    _syncController();
  }

  @override
  void didUpdateWidget(covariant ExpressiveProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.value == null) != (widget.value == null)) {
      _syncController();
    }
  }

  void _syncController() {
    if (widget.value == null) {
      _indeterminateController ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1200),
      )..repeat();
    } else {
      _indeterminateController?.dispose();
      _indeterminateController = null;
    }
  }

  @override
  void dispose() {
    _indeterminateController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fillColor = widget.color ?? scheme.primary;
    final bgColor =
        widget.trackColor ??
        Color.alphaBlend(
          scheme.onSurface.withValues(alpha: 0.06),
          scheme.surfaceContainerHighest,
        );

    return SizedBox(
      width: double.infinity,
      height: widget.height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: ColoredBox(
          color: bgColor,
          child: widget.value != null
              ? _buildDeterminate(widget.value!.clamp(0.0, 1.0), fillColor)
              : _buildIndeterminate(fillColor),
        ),
      ),
    );
  }

  Widget _buildDeterminate(double clamped, Color fillColor) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: clamped),
      duration: AppMotion.medium,
      curve: AppMotion.standardCurve,
      builder: (context, animatedValue, _) {
        return Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: animatedValue,
            heightFactor: 1.0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIndeterminate(Color fillColor) {
    return AnimatedBuilder(
      animation: _indeterminateController!,
      builder: (context, _) {
        final t = AppMotion.standardCurve.transform(
          _indeterminateController!.value,
        );
        return FractionallySizedBox(
          widthFactor: 0.38,
          heightFactor: 1.0,
          alignment: Alignment(-1.6 + (t * 3.2), 0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}
