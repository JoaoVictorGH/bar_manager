import 'package:flutter/material.dart';
import 'package:bar_manager/core/design/design_system.dart';

class SparklineWidget extends StatelessWidget {
  final List<double> data;
  final Color? lineColor;
  final Color? fillColor;
  final double lineWidth;

  const SparklineWidget({
    super.key,
    required this.data,
    this.lineColor,
    this.fillColor,
    this.lineWidth = 1.5,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();

    return CustomPaint(
      size: const Size(double.infinity, 30),
      painter: _SparklinePainter(
        data: data,
        lineColor: lineColor ?? AppColors.textOnPrimary.withValues(alpha: 0.6),
        fillColor: fillColor ?? AppColors.textOnPrimary.withValues(alpha: 0.1),
        lineWidth: lineWidth,
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color lineColor;
  final Color fillColor;
  final double lineWidth;

  _SparklinePainter({
    required this.data,
    required this.lineColor,
    required this.fillColor,
    required this.lineWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final min = data.reduce((a, b) => a < b ? a : b);
    final max = data.reduce((a, b) => a > b ? a : b);
    final range = max - min == 0 ? 1.0 : max - min;

    final path = Path();
    final fillPath = Path();

    for (int i = 0; i < data.length; i++) {
      final x = (i / (data.length - 1)) * size.width;
      final y = size.height - ((data[i] - min) / range) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        final prevX = ((i - 1) / (data.length - 1)) * size.width;
        final prevY = size.height - ((data[i - 1] - min) / range) * size.height;
        final ctrlX = (prevX + x) / 2;

        path.cubicTo(ctrlX, prevY, ctrlX, y, x, y);
        fillPath.cubicTo(ctrlX, prevY, ctrlX, y, x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint =
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [fillColor, fillColor.withValues(alpha: 0.0)],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
          ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    final linePaint =
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = lineWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);

    // Dot at the end
    final lastX = size.width;
    final lastY = size.height - ((data.last - min) / range) * size.height;
    canvas.drawCircle(
      Offset(lastX, lastY),
      lineWidth + 1,
      Paint()..color = lineColor,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.data != data;
  }
}

