import 'package:flutter/material.dart';

class SettingsWallpaperPainter extends CustomPainter {
  final Color lineColor;

  const SettingsWallpaperPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const lineCount = 4;
    for (int i = 0; i < lineCount; i++) {
      final yOffset = size.height * (0.2 + i * 0.22);
      final path = Path()
        ..moveTo(0, yOffset)
        ..cubicTo(
          size.width * 0.28,
          yOffset - 18,
          size.width * 0.62,
          yOffset + 18,
          size.width,
          yOffset - 6,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SettingsWallpaperPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor;
  }
}
