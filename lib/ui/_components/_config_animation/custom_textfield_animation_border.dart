import 'package:flutter/material.dart';

import 'textfield_animation_utils.dart';

class CustomTextFieldAnimateBorder extends CustomPainter {
  final double animationPercent;
  final Color borderAnimationColor;
  final double borderAnimationRadius;
  CustomTextFieldAnimateBorder(this.animationPercent, this.borderAnimationColor, this.borderAnimationRadius);

  @override
  void paint(Canvas canvas, Size size) {
    var paint = Paint();
    paint.strokeWidth = 2;
    paint.color = borderAnimationColor;
    paint.style = PaintingStyle.stroke;

    var path = Path();
    path.moveTo(0, size.height / 2);

    path.lineTo(0, borderAnimationRadius);
    path.quadraticBezierTo(0, 0, borderAnimationRadius, 0);
    path.lineTo(size.width - borderAnimationRadius, 0);
    path.quadraticBezierTo(size.width, 0, size.width, borderAnimationRadius);
    path.lineTo(size.width, size.height / 2);

    var path2 = Path();
    path2.moveTo(0, size.height / 2);

    path2.lineTo(0, size.height - borderAnimationRadius);
    path2.quadraticBezierTo(0, size.height, borderAnimationRadius, size.height);
    path2.lineTo(size.width - borderAnimationRadius, size.height);
    path2.quadraticBezierTo(
        size.width, size.height, size.width, size.height - borderAnimationRadius);
    path2.lineTo(size.width, size.height / 2);

    final p1 = TextFieldAnimationUtils.createAnimatedPath(path, animationPercent);
    final p2 = TextFieldAnimationUtils.createAnimatedPath(path2, animationPercent);

    canvas.drawPath(p1, paint);
    canvas.drawPath(p2, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
