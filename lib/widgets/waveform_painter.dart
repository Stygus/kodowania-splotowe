import 'package:flutter/material.dart';

/// Rysuje cyfrowy przebieg schodkowy (0/1) oraz opcjonalne markery błędów BSC.
class WaveformPainter extends CustomPainter {
  WaveformPainter({
    required this.bits,
    required this.waveColor,
    this.errorIndices = const {},
    this.gridColor = const Color(0xFF1E2A38),
    this.highLevel = 0.85,
    this.lowLevel = 0.15,
  });

  final List<int> bits;
  final Color waveColor;
  final Set<int> errorIndices;
  final Color gridColor;
  final double highLevel;
  final double lowLevel;

  @override
  void paint(Canvas canvas, Size size) {
    if (bits.isEmpty) return;

    final n = bits.length;
    final bitW = size.width / n;
    final h = size.height;
    final yHigh = h * (1 - highLevel);
    final yLow = h * (1 - lowLevel);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.5;

    for (var i = 0; i <= n; i++) {
      final x = i * bitW;
      canvas.drawLine(Offset(x, 0), Offset(x, h), gridPaint);
    }
    canvas.drawLine(Offset(0, yHigh), Offset(size.width, yHigh), gridPaint);
    canvas.drawLine(Offset(0, yLow), Offset(size.width, yLow), gridPaint);

    final wavePaint = Paint()
      ..color = waveColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final stepPath = Path();
    var y = bits[0] == 1 ? yHigh : yLow;
    stepPath.moveTo(0, y);
    for (var i = 0; i < n; i++) {
      final xEnd = (i + 1) * bitW;
      final yi = bits[i] == 1 ? yHigh : yLow;
      stepPath.lineTo(xEnd, yi);
      if (i < n - 1) {
        final yNext = bits[i + 1] == 1 ? yHigh : yLow;
        stepPath.lineTo(xEnd, yNext);
      }
    }
    canvas.drawPath(stepPath, wavePaint);

    if (errorIndices.isNotEmpty) {
      final dotPaint = Paint()..color = Colors.redAccent;
      for (final idx in errorIndices) {
        if (idx < 0 || idx >= n) continue;
        final cx = (idx + 0.5) * bitW;
        final cy = bits[idx] == 1 ? yHigh : yLow;
        canvas.drawCircle(Offset(cx, cy), 4, dotPaint);
        canvas.drawCircle(
          Offset(cx, cy),
          7,
          Paint()
            ..color = Colors.redAccent.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant WaveformPainter oldDelegate) {
    return oldDelegate.bits != bits ||
        oldDelegate.waveColor != waveColor ||
        oldDelegate.errorIndices != errorIndices;
  }
}