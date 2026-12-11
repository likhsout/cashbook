import 'package:flutter/material.dart';

class AppMotion {
  AppMotion._();

  static const Cubic standardCurve = Cubic(0.4, 0.0, 0.2, 1.0);
  static const Cubic emphasizedCurve = Cubic(0.2, 0.0, 0.0, 1.0);

  /// Non-bouncy critically damped spring (DampingRatioNoBouncy, StiffnessLow).
  static const SpringDescription expressiveSpring = SpringDescription(
    mass: 1.0,
    stiffness: 200.0,
    damping: 28.0,
  );

  static const Duration quick = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 280);
  static const Duration chart = Duration(milliseconds: 650);
}
