import 'package:flutter/material.dart';
import 'package:scan_osago_anpr/src/core/constants/app_border_radius.dart';

class PlateOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rectWidth = size.width * 0.8;
    final rectHeight = 80.0;
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: rectWidth,
      height: rectHeight,
    );

    // Создаем Path для всего экрана
    final fullScreenPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // Создаем Path для прямоугольника (вырез)
    final rectPath = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, AppBorderRadius.radius9));

    // Вычитаем прямоугольник из полного экрана
    final maskedPath = Path.combine(
      PathOperation.difference,
      fullScreenPath,
      rectPath,
    );

    // Рисуем затемнение вокруг
    final darkPaint = Paint()..color = Colors.black.withValues(alpha: 0.7);
    canvas.drawPath(maskedPath, darkPaint);

    // Углы для прицела
    final cornerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    const cornerLength = 20;

    // Верхний левый угол
    canvas.drawLine(
      Offset(rect.left, rect.top + cornerLength),
      Offset(rect.left, rect.top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.top),
      Offset(rect.left + cornerLength, rect.top),
      cornerPaint,
    );

    // Верхний правый угол
    canvas.drawLine(
      Offset(rect.right - cornerLength, rect.top),
      Offset(rect.right, rect.top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(rect.right, rect.top),
      Offset(rect.right, rect.top + cornerLength),
      cornerPaint,
    );

    // Нижний левый угол
    canvas.drawLine(
      Offset(rect.left, rect.bottom - cornerLength),
      Offset(rect.left, rect.bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.bottom),
      Offset(rect.left + cornerLength, rect.bottom),
      cornerPaint,
    );

    // Нижний правый угол
    canvas.drawLine(
      Offset(rect.right - cornerLength, rect.bottom),
      Offset(rect.right, rect.bottom),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(rect.right, rect.bottom),
      Offset(rect.right, rect.bottom - cornerLength),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}