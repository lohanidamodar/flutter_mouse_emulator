import 'package:flutter/material.dart';

class MouseServerIcon {
  static final CustomPaint icon = CustomPaint(
    painter: MouseIconPainter(),
    size: Size(48, 48),
  );
}

class MouseIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;

    // Draw mouse body
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: size.width * 0.7,
        height: size.height * 0.9,
      ),
      paint,
    );

    // Draw mouse ears
    canvas.drawCircle(
      Offset(size.width * 0.35, size.height * 0.25),
      size.width * 0.12,
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.65, size.height * 0.25),
      size.width * 0.12,
      paint,
    );

    // Draw mouse eyes
    final eyePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.4, size.height * 0.4),
      size.width * 0.07,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.6, size.height * 0.4),
      size.width * 0.07,
      eyePaint,
    );

    // Draw mouse pupils
    final pupilPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.4, size.height * 0.4),
      size.width * 0.03,
      pupilPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.6, size.height * 0.4),
      size.width * 0.03,
      pupilPaint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
