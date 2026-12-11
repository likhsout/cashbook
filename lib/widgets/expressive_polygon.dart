import 'dart:math' as math;

import 'package:flutter/material.dart';

enum ExpressivePolygonShape { sunny, cookie7, cookie9, clover4, pentagon }

Path buildExpressivePolygonPath(Size size, ExpressivePolygonShape shape) {
  final path = Path();
  final cx = size.width / 2;
  final cy = size.height / 2;
  final maxR = math.min(cx, cy);

  switch (shape) {
    case ExpressivePolygonShape.sunny:
      return _buildLobedPath(cx, cy, maxR, lobes: 12, ampFraction: 0.09);
    case ExpressivePolygonShape.cookie7:
      return _buildLobedPath(cx, cy, maxR, lobes: 7, ampFraction: 0.11);
    case ExpressivePolygonShape.cookie9:
      return _buildLobedPath(cx, cy, maxR, lobes: 9, ampFraction: 0.10);
    case ExpressivePolygonShape.clover4:
      return _buildLobedPath(
        cx,
        cy,
        maxR,
        lobes: 4,
        ampFraction: 0.14,
        phaseOffset: math.pi / 4,
      );
    case ExpressivePolygonShape.pentagon:
      const sides = 5;
      const stepsPerSide = 14;
      final points = List<Offset>.generate(sides, (i) {
        final angle = -math.pi / 2 + (2 * math.pi * i) / sides;
        return Offset(
          cx + maxR * 0.94 * math.cos(angle),
          cy + maxR * 0.94 * math.sin(angle),
        );
      });
      final roundRadius = maxR * 0.24;
      for (var i = 0; i < sides; i++) {
        final prev = points[(i - 1 + sides) % sides];
        final curr = points[i];
        final next = points[(i + 1) % sides];
        final toPrev = prev - curr;
        final toNext = next - curr;
        final lenPrev = toPrev.distance;
        final lenNext = toNext.distance;
        final p1 = curr + toPrev * (roundRadius / lenPrev);
        final p2 = curr + toNext * (roundRadius / lenNext);
        if (i == 0) {
          path.moveTo(p1.dx, p1.dy);
        } else {
          path.lineTo(p1.dx, p1.dy);
        }
        for (var s = 1; s <= stepsPerSide; s++) {
          final t = s / stepsPerSide;
          final x =
              (1 - t) * (1 - t) * p1.dx +
              2 * (1 - t) * t * curr.dx +
              t * t * p2.dx;
          final y =
              (1 - t) * (1 - t) * p1.dy +
              2 * (1 - t) * t * curr.dy +
              t * t * p2.dy;
          path.lineTo(x, y);
        }
      }
      path.close();
      return path;
  }
}

Path _buildLobedPath(
  double cx,
  double cy,
  double maxR, {
  required int lobes,
  required double ampFraction,
  double phaseOffset = 0.0,
}) {
  final path = Path();
  final baseR = maxR * (1.0 - ampFraction);
  final amp = maxR * ampFraction;
  const steps = 96;

  for (var i = 0; i <= steps; i++) {
    final theta = (2 * math.pi * i) / steps;
    final r = baseR + amp * math.cos(lobes * (theta + phaseOffset));
    final x = cx + r * math.cos(theta);
    final y = cy + r * math.sin(theta);
    if (i == 0) {
      path.moveTo(x, y);
    } else {
      path.lineTo(x, y);
    }
  }
  path.close();
  return path;
}

class ExpressivePolygonClipper extends CustomClipper<Path> {
  final ExpressivePolygonShape shape;

  const ExpressivePolygonClipper({this.shape = ExpressivePolygonShape.cookie9});

  @override
  Path getClip(Size size) => buildExpressivePolygonPath(size, shape);

  @override
  bool shouldReclip(covariant ExpressivePolygonClipper oldClipper) {
    return oldClipper.shape != shape;
  }
}

/// Expressive geometric polygon icon badge with solid tonal fill (`>= 4.5:1`
/// accessible container/onContainer pairing—no washed-out translucent rings).
class ExpressivePolygonBadge extends StatelessWidget {
  final IconData icon;
  final ExpressivePolygonShape shape;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;
  final double iconSize;

  const ExpressivePolygonBadge({
    super.key,
    required this.icon,
    this.shape = ExpressivePolygonShape.cookie9,
    this.backgroundColor,
    this.iconColor,
    this.size = 44,
    this.iconSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = backgroundColor ?? scheme.primaryContainer;
    final fg = iconColor ?? scheme.onPrimaryContainer;

    return SizedBox(
      width: size,
      height: size,
      child: ClipPath(
        clipper: ExpressivePolygonClipper(shape: shape),
        child: ColoredBox(
          color: bg,
          child: Center(
            child: Icon(icon, color: fg, size: iconSize),
          ),
        ),
      ),
    );
  }
}

/// Draws a subtle cached geometric polygon watermark at 6.5% alpha behind
/// hero metrics or feature cards without allocating paths on repaint.
class ExpressiveWatermark extends StatelessWidget {
  final ExpressivePolygonShape shape;
  final Color color;
  final double watermarkSize;
  final AlignmentGeometry alignment;
  final Offset offset;

  const ExpressiveWatermark({
    super.key,
    this.shape = ExpressivePolygonShape.sunny,
    this.color = Colors.white,
    this.watermarkSize = 110,
    this.alignment = Alignment.topRight,
    this.offset = const Offset(18, -18),
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: alignment,
        child: Transform.translate(
          offset: offset,
          child: CustomPaint(
            size: Size.square(watermarkSize),
            painter: _CachedWatermarkPainter(
              shape: shape,
              color: color.withValues(alpha: 0.065),
            ),
          ),
        ),
      ),
    );
  }
}

class _CachedWatermarkPainter extends CustomPainter {
  final ExpressivePolygonShape shape;
  final Color color;

  Size? _cachedSize;
  Path? _cachedPath;

  _CachedWatermarkPainter({required this.shape, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (_cachedPath == null || _cachedSize != size) {
      _cachedSize = size;
      _cachedPath = buildExpressivePolygonPath(size, shape);
    }
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(_cachedPath!, paint);
  }

  @override
  bool shouldRepaint(covariant _CachedWatermarkPainter oldDelegate) {
    return oldDelegate.shape != shape || oldDelegate.color != color;
  }
}
