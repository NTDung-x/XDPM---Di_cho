import 'package:flutter/material.dart';

class FridgeCabinetPainter extends CustomPainter {
  const FridgeCabinetPainter({
    required this.freshHeightRatio,
    required this.produceHeightRatio,
    required this.freezerHeightRatio,
  });

  final double freshHeightRatio; // e.g. 0.40
  final double produceHeightRatio; // e.g. 0.32
  final double freezerHeightRatio; // e.g. 0.28

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Outer frame dimensions
    const cornerRadius = 24.0;
    const borderThickness = 10.0;
    const depthInset = 14.0; // shallow perspective inset

    // 1. Draw outer cabinet shell with soft shadow
    final outerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, w, h),
      const Radius.circular(cornerRadius),
    );

    final shadowPaint = Paint()
      ..color = Colors.black.withAlpha(25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawRRect(outerRect.shift(const Offset(0, 4)), shadowPaint);

    final outerFramePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFE8ECE9),
          Color(0xFFD6DDD8),
          Color(0xFFE0E5E1),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRRect(outerRect, outerFramePaint);

    // 2. Interior cavity background
    final innerLeft = borderThickness;
    final innerTop = borderThickness;
    final innerRight = w - borderThickness;
    final innerBottom = h - borderThickness;
    final innerW = innerRight - innerLeft;
    final innerH = innerBottom - innerTop;

    final cavityRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(innerLeft, innerTop, innerW, innerH),
      const Radius.circular(cornerRadius - 6),
    );

    final cavityPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFF7FAF8),
          Color(0xFFEDF2EE),
        ],
      ).createShader(cavityRect.outerRect);
    canvas.drawRRect(cavityRect, cavityPaint);

    // 3. 2.5D Side walls with perspective shading
    final leftWallPath = Path()
      ..moveTo(innerLeft, innerTop)
      ..lineTo(innerLeft + depthInset, innerTop + depthInset)
      ..lineTo(innerLeft + depthInset, innerBottom - depthInset)
      ..lineTo(innerLeft, innerBottom)
      ..close();

    final leftWallPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.black.withAlpha(20),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(innerLeft, innerTop, depthInset, innerH));
    canvas.drawPath(leftWallPath, leftWallPaint);

    final rightWallPath = Path()
      ..moveTo(innerRight, innerTop)
      ..lineTo(innerRight - depthInset, innerTop + depthInset)
      ..lineTo(innerRight - depthInset, innerBottom - depthInset)
      ..lineTo(innerRight, innerBottom)
      ..close();

    final rightWallPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: [
              Colors.black.withAlpha(20),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromLTWH(
              innerRight - depthInset,
              innerTop,
              depthInset,
              innerH,
            ),
          );
    canvas.drawPath(rightWallPath, rightWallPaint);

    // 4. Shelf 1: Bottom of Fresh Zone
    final shelf1Y = innerTop + innerH * freshHeightRatio;
    _drawGlassShelf(canvas, innerLeft + 4, innerRight - 4, shelf1Y);

    // 5. Produce Drawer front (Translucent frosted panel)
    final shelf2Y = shelf1Y + innerH * produceHeightRatio;
    final produceRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        innerLeft + 6,
        shelf1Y + 6,
        innerW - 12,
        shelf2Y - shelf1Y - 10,
      ),
      const Radius.circular(12),
    );

    final produceDrawerPaint = Paint()
      ..color = const Color(0xFFC8E6C9).withAlpha(45)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(produceRect, produceDrawerPaint);

    final produceBorderPaint = Paint()
      ..color = const Color(0xFF81C784).withAlpha(90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(produceRect, produceBorderPaint);

    // Produce drawer handle indentation
    final handleRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w / 2, shelf1Y + 16),
        width: 64,
        height: 6,
      ),
      const Radius.circular(3),
    );
    final handlePaint = Paint()
      ..color = Colors.black.withAlpha(25)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(handleRect, handlePaint);

    // 6. Shelf 2: Divider to Freezer Zone
    _drawSolidShelf(canvas, innerLeft + 4, innerRight - 4, shelf2Y);

    // Freezer frosted base
    final freezerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        innerLeft + 6,
        shelf2Y + 6,
        innerW - 12,
        innerBottom - shelf2Y - 12,
      ),
      const Radius.circular(12),
    );
    final freezerPaint = Paint()
      ..color = const Color(0xFFB3E5FC).withAlpha(35)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(freezerRect, freezerPaint);

    final freezerBorderPaint = Paint()
      ..color = const Color(0xFF81D4FA).withAlpha(80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(freezerRect, freezerBorderPaint);
  }

  void _drawGlassShelf(Canvas canvas, double left, double right, double y) {
    // Drop shadow under glass shelf
    final shadowPaint = Paint()
      ..color = Colors.black.withAlpha(22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawLine(
      Offset(left + 8, y + 2),
      Offset(right - 8, y + 2),
      shadowPaint,
    );

    // Glass shelf surface
    final glassPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0x99B2DFDB),
          Color(0xCC80CBC4),
          Color(0x99B2DFDB),
        ],
      ).createShader(Rect.fromLTRB(left, y - 2, right, y + 4))
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(left, y), Offset(right, y), glassPaint);

    // White light reflection edge
    final highlightPaint = Paint()
      ..color = Colors.white.withAlpha(220)
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(left + 10, y - 1),
      Offset(right - 10, y - 1),
      highlightPaint,
    );
  }

  void _drawSolidShelf(Canvas canvas, double left, double right, double y) {
    final shadowPaint = Paint()
      ..color = Colors.black.withAlpha(30)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawLine(
      Offset(left + 8, y + 3),
      Offset(right - 8, y + 3),
      shadowPaint,
    );

    final shelfPaint = Paint()
      ..color = const Color(0xFFD3DCD6)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(left, y), Offset(right, y), shelfPaint);
  }

  @override
  bool shouldRepaint(covariant FridgeCabinetPainter oldDelegate) {
    return oldDelegate.freshHeightRatio != freshHeightRatio ||
        oldDelegate.produceHeightRatio != produceHeightRatio ||
        oldDelegate.freezerHeightRatio != freezerHeightRatio;
  }
}
