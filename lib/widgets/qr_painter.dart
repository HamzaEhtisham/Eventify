import 'dart:math';
import 'package:flutter/material.dart';

class QRPainter extends CustomPainter {
  final String data;
  final Color color;

  QRPainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // We will draw simulated QR code corners and random blocks using the data hash
    final double blockSize = size.width / 15;
    final int hash = data.hashCode;
    final Random random = Random(hash);

    // 1. Draw 3 corner finder patterns (top-left, top-right, bottom-left)
    _drawFinderPattern(canvas, 0, 0, blockSize, paint);
    _drawFinderPattern(canvas, size.width - 7 * blockSize, 0, blockSize, paint);
    _drawFinderPattern(canvas, 0, size.height - 7 * blockSize, blockSize, paint);

    // 2. Draw random data blocks inside the remaining area
    for (int r = 0; r < 15; r++) {
      for (int c = 0; c < 15; c++) {
        // Exclude finder pattern zones
        if ((r < 8 && c < 8) || (r < 8 && c > 7) || (r > 7 && c < 8)) {
          continue;
        }
        
        // Pseudo-random bit based on data hash seed
        if (random.nextBool()) {
          canvas.drawRect(
            Rect.fromLTWH(c * blockSize, r * blockSize, blockSize - 0.5, blockSize - 0.5),
            paint,
          );
        }
      }
    }
  }

  void _drawFinderPattern(Canvas canvas, double x, double y, double blockSize, Paint paint) {
    // Outer square: 7x7 blocks
    canvas.drawRect(Rect.fromLTWH(x, y, 7 * blockSize, 7 * blockSize), paint);
    
    // Middle white square: 5x5 blocks
    final clearPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(x + blockSize, y + blockSize, 5 * blockSize, 5 * blockSize), clearPaint);
    
    // Inner square: 3x3 blocks
    canvas.drawRect(Rect.fromLTWH(x + 2 * blockSize, y + 2 * blockSize, 3 * blockSize, 3 * blockSize), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
