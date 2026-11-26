import 'package:flutter/material.dart';

// A gold pirate coin with a skull and crossbones, drawn with code.
class PirateTokenIcon extends StatelessWidget {
  final double size;

  const PirateTokenIcon({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _TokenPainter(),
    );
  }
}

class _TokenPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final center = Offset(s / 2, s / 2);
    const dark = Color(0xFF3E2410);

    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.04
      ..color = const Color(0xFF8D6E00);

    // Coin and its inner ring
    canvas.drawCircle(center, s / 2 - s * 0.02, fill..color = const Color(0xFFFFC107));
    canvas.drawCircle(center, s / 2 - s * 0.02, stroke);
    canvas.drawCircle(
      center,
      s * 0.38,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02
        ..color = const Color(0xFFB8860B),
    );

    // Crossbones behind the skull
    final bone = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * 0.07
      ..color = dark;
    canvas.drawLine(Offset(s * 0.28, s * 0.58), Offset(s * 0.72, s * 0.84), bone);
    canvas.drawLine(Offset(s * 0.72, s * 0.58), Offset(s * 0.28, s * 0.84), bone);

    // Skull: head + jaw
    final skullPaint = Paint()..style = PaintingStyle.fill..color = const Color(0xFFFFF8E1);
    final skullOutline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.025
      ..color = dark;
    final jaw = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.40, s * 0.50, s * 0.20, s * 0.13),
      Radius.circular(s * 0.03),
    );
    canvas.drawCircle(Offset(s * 0.5, s * 0.40), s * 0.19, skullPaint);
    canvas.drawCircle(Offset(s * 0.5, s * 0.40), s * 0.19, skullOutline);
    canvas.drawRRect(jaw, skullPaint);
    canvas.drawRRect(jaw, skullOutline);
    canvas.drawCircle(Offset(s * 0.5, s * 0.40), s * 0.185, skullPaint); // hide the seam

    // Eyes and nose
    final dot = Paint()..style = PaintingStyle.fill..color = dark;
    canvas.drawCircle(Offset(s * 0.43, s * 0.40), s * 0.045, dot);
    canvas.drawCircle(Offset(s * 0.57, s * 0.40), s * 0.045, dot);
    canvas.drawCircle(Offset(s * 0.5, s * 0.49), s * 0.02, dot);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
