import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_motion.dart';
import '../core/theme/app_shapes.dart';

/// Tactile flat pressable surface with subtle scale feedback, explicit ink
/// border radius, and merged accessibility semantics. Zero shadows or borders by default; set [elevated] for card surfaces that
/// should lift off the page with a soft shadow and hairline edge.
class ExpressivePressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final BorderRadius borderRadius;
  final Color? color;
  final bool haptic;
  final bool elevated;

  const ExpressivePressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.color,
    this.haptic = true,
    this.elevated = false,
  });

  @override
  State<ExpressivePressable> createState() => _ExpressivePressableState();
}

class _ExpressivePressableState extends State<ExpressivePressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value || !mounted) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.color ?? Colors.transparent;

    Widget surface = Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: widget.borderRadius,
        side: widget.elevated ? AppDepth.edgeSide(context) : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: widget.borderRadius,
        onTapDown: widget.onTap != null ? (_) => _setPressed(true) : null,
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) => _setPressed(false),
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) {
                  HapticFeedback.selectionClick();
                }
                widget.onTap!();
              },
        onLongPress: widget.onLongPress,
        child: widget.child,
      ),
    );

    if (widget.elevated) {
      surface = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          boxShadow: AppDepth.card(context),
        ),
        child: surface,
      );
    }

    return MergeSemantics(
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: AppMotion.standardCurve,
        child: surface,
      ),
    );
  }
}
