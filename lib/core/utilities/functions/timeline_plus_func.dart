import 'dart:math';

import 'package:flutter/material.dart';

import '../theme_configs/themecolors.dart';

class BezierPainter extends CustomPainter {
  final Color color;
  final bool drawStart;
  final bool drawEnd;

  const BezierPainter({required this.color, this.drawStart = true, this.drawEnd = true});

  Offset _offset(double radius, double angle) => Offset(radius * cos(angle) + radius, radius * sin(angle) + radius);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill..color = color;
    final radius = size.width / 2;

    double angle;
    Offset offset1;
    Offset offset2;
    Path path;

    if (drawStart) {
      angle = 3 * pi / 4;
      offset1 = _offset(radius, angle);
      offset2 = _offset(radius, -angle);
      path = Path()
        ..moveTo(offset1.dx, offset1.dy)
        ..quadraticBezierTo(0.0, size.height / 2, -radius, radius)
        ..quadraticBezierTo(0.0, size.height / 2, offset2.dx, offset2.dy)
        ..close();

      canvas.drawPath(path, paint);
    }
    if (drawEnd) {
      angle = -pi / 4;
      offset1 = _offset(radius, angle);
      offset2 = _offset(radius, -angle);

      path = Path()
        ..moveTo(offset1.dx, offset1.dy)
        ..quadraticBezierTo(size.width, size.height / 2, size.width + radius, radius)
        ..quadraticBezierTo(size.width, size.height / 2, offset2.dx, offset2.dy)
        ..close();

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(BezierPainter oldDelegate) => oldDelegate.color != color || oldDelegate.drawStart != drawStart || oldDelegate.drawEnd != drawEnd;
}

class TimelineProgressColor {
  final BuildContext context;

  Color get incompleteColor => ThemeColors.primaryLowFillTransparent(context);
  Color get incompleteColor2a => ThemeColors.timelineTextColor(context).withValues(alpha: .1);
  Color get incompleteColor2b => ThemeColors.timelineTextColor(context).withValues(alpha: .6);
  Color get incompleteColor3 => ThemeColors.primary(context).withValues(alpha: .6);
  Color get progressColor => ThemeColors.primary(context);
  Color get completeColor => ThemeColors.primary(context);

  TimelineProgressColor(this.context);
}