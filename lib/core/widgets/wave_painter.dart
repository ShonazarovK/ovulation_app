import 'dart:math';
import 'package:flutter/material.dart';

class WavePainter extends CustomPainter {
  final double animationValue;

  WavePainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final height = size.height * 0.5;
    final width = size.width;

    final shift = animationValue * 50;

    final amplitudes = [
      0.5 + sin(animationValue * 2 * pi) * 0.3,
      1.7 + cos(animationValue * 2 * pi) * 0.3,
      1.4 + sin(animationValue * 2 * pi + pi/3) * 0.3,
      1.3 + cos(animationValue * 2 * pi + pi/3) * 0.3,
      1.4 + sin(animationValue * 2 * pi + pi/1.5) * 0.3,
      1.3 + cos(animationValue * 2 * pi + pi/1.5) * 0.3,
      1.4 + sin(animationValue * 2 * pi + pi/2) * 0.3,
    ];

    final scale = 25.0;

    final paint = Paint()
      ..color = const Color(0xFFE91E63)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, height);

    for (int i = 0; i < amplitudes.length; i++) {
      final x = width * i / (amplitudes.length - 1) + shift;
      final y = height - amplitudes[i] * scale;

      if (i == 0) {
        path.lineTo(x, y);
      } else {
        final prevX = width * (i - 1) / (amplitudes.length - 1) + shift;
        final prevY = height - amplitudes[i - 1] * scale;
        final ctrlX = (prevX + x) / 2;
        path.quadraticBezierTo(ctrlX, prevY, x, y);
      }
    }

    path.lineTo(width, height);
    path.lineTo(width, 0);
    path.lineTo(0, 0);
    path.close();

    canvas.drawPath(path, paint);

    final shadowPath = Path()
      ..addPath(path, Offset.zero)
      ..close();

    canvas.drawShadow(
      shadowPath,
      Colors.pink.shade600.withOpacity(0.3),
      20,
      true,
    );
  }

  @override
  bool shouldRepaint(covariant WavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}