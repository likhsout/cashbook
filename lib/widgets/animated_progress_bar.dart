import 'package:flutter/material.dart';

import '../core/theme/app_motion.dart';
import 'expressive_progress.dart';

class AnimatedProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Duration duration;
  final Color? color;
  final Color? trackColor;

  const AnimatedProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.duration = AppMotion.medium,
    this.color,
    this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    return ExpressiveProgress(
      value: value,
      height: height,
      color: color,
      trackColor: trackColor,
    );
  }
}
