import 'dart:math';

import 'package:flutter/material.dart';

class WavePainter extends CustomPainter {
  final double animation;

  WavePainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final height = size.height * 0.4;
    final width = size.width;

    final paint = Paint()
      ..color = const Color(0xFFE91E63)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, height);

    for (int i = 0; i < 7; i++) {
      final x = width * i / 6;
      final amplitude = 25.0 * (1 + 0.3 * sin(animation * 2 * pi + i * pi / 3));
      final y = height - amplitude;

      if (i == 0) {
        path.lineTo(x, y);
      } else {
        final prevX = width * (i - 1) / 6;
        final prevY = height - 25.0 * (1 + 0.3 * sin(animation * 2 * pi + (i - 1) * pi / 3));
        final ctrlX = (prevX + x) / 2;
        path.quadraticBezierTo(ctrlX, prevY, x, y);
      }
    }

    path.lineTo(width, height);
    path.lineTo(width, 0);
    path.lineTo(0, 0);
    path.close();

    canvas.drawPath(path, paint);

    final secondaryPath = Path();
    secondaryPath.moveTo(0, height - 10);

    for (int i = 0; i < 7; i++) {
      final x = width * i / 6;
      final amplitude = 18.0 * (1 + 0.2 * sin(animation * 2 * pi + i * pi / 3 + pi/2));
      final y = height - amplitude;

      if (i == 0) {
        secondaryPath.lineTo(x, y);
      } else {
        final prevX = width * (i - 1) / 6;
        final prevY = height - 18.0 * (1 + 0.2 * sin(animation * 2 * pi + (i - 1) * pi / 3 + pi/2));
        final ctrlX = (prevX + x) / 2;
        secondaryPath.quadraticBezierTo(ctrlX, prevY, x, y);
      }
    }

    secondaryPath.lineTo(width, height - 10);
    secondaryPath.lineTo(width, 0);
    secondaryPath.lineTo(0, 0);
    secondaryPath.close();

    canvas.drawPath(
      secondaryPath,
      Paint()
        ..color = const Color(0x66E91E63)
        ..style = PaintingStyle.fill,
    );

    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0x00E91E63),
        const Color(0x66E91E63),
      ],
      stops: const [0.2, 1.0],
    );

    final rect = Rect.fromPoints(Offset(0, height * 0.7), Offset(width, height));
    canvas.drawRect(
      rect,
      Paint()..shader = gradient.createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}