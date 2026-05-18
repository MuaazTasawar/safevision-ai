import 'package:flutter/material.dart';
import '../../domain/entities/detection.dart';
import '../../../../core/constants/app_colors.dart';

class BoundingBoxPainter extends CustomPainter {
  final List<DetectionEntity> detections;
  final Size imageSize;
  final Size displaySize;

  BoundingBoxPainter({
    required this.detections,
    required this.imageSize,
    required this.displaySize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = displaySize.width / imageSize.width;
    final scaleY = displaySize.height / imageSize.height;

    for (final detection in detections) {
      final box = detection.boundingBox;
      final color = AppColors.fromHex(detection.color);

      final rect = Rect.fromLTRB(
        box.x1 * scaleX,
        box.y1 * scaleY,
        box.x2 * scaleX,
        box.y2 * scaleY,
      );

      final boxPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = detection.isViolation ? 3.0 : 2.0;

      canvas.drawRect(rect, boxPaint);

      if (detection.isViolation) {
        final fillPaint = Paint()
          ..color = color.withAlpha(38) // 0.15 * 255 = 38
          ..style = PaintingStyle.fill;
        canvas.drawRect(rect, fillPaint);
      }

      final label =
          '${detection.className} ${(detection.confidence * 100).toStringAsFixed(0)}%';
      final textPainter = TextPainter(
        text: TextSpan(
          text: ' $label ',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            backgroundColor: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final labelY = (rect.top - textPainter.height).clamp(0.0, displaySize.height);
      textPainter.paint(canvas, Offset(rect.left, labelY));

      _drawCornerAccents(canvas, rect, color);
    }
  }

  void _drawCornerAccents(Canvas canvas, Rect rect, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    const cornerLength = 12.0;

    canvas.drawLine(rect.topLeft, rect.topLeft + const Offset(cornerLength, 0), paint);
    canvas.drawLine(rect.topLeft, rect.topLeft + const Offset(0, cornerLength), paint);

    canvas.drawLine(rect.topRight, rect.topRight + const Offset(-cornerLength, 0), paint);
    canvas.drawLine(rect.topRight, rect.topRight + const Offset(0, cornerLength), paint);

    canvas.drawLine(rect.bottomLeft, rect.bottomLeft + const Offset(cornerLength, 0), paint);
    canvas.drawLine(rect.bottomLeft, rect.bottomLeft + const Offset(0, -cornerLength), paint);

    canvas.drawLine(rect.bottomRight, rect.bottomRight + const Offset(-cornerLength, 0), paint);
    canvas.drawLine(rect.bottomRight, rect.bottomRight + const Offset(0, -cornerLength), paint);
  }

  @override
  bool shouldRepaint(BoundingBoxPainter oldDelegate) {
    return oldDelegate.detections != detections ||
        oldDelegate.displaySize != displaySize;
  }
}