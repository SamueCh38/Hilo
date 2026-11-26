import 'package:flutter/material.dart';

class HiloLogo extends StatelessWidget {
  final double size;
  const HiloLogo({super.key, this.size = 96});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _HiloLogoPainter(),
    );
  }
}

class _HiloLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.048
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF76C4F8), Color(0xFF4D94F6)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    // Hilo superior entrante
    final topThread = Path()
      ..moveTo(w * 0.36, h * 0.14)
      ..lineTo(w * 0.36, h * 0.30);
    canvas.drawPath(topThread, paint);

    // Contorno principal tipo burbuja de diálogo / corazón entrelazado
    final bubblePath = Path()
      ..moveTo(w * 0.25, h * 0.72)
      ..quadraticBezierTo(w * 0.14, h * 0.54, w * 0.24, h * 0.38)
      ..quadraticBezierTo(w * 0.35, h * 0.24, w * 0.50, h * 0.35)
      ..quadraticBezierTo(w * 0.63, h * 0.24, w * 0.75, h * 0.38)
      ..quadraticBezierTo(w * 0.85, h * 0.54, w * 0.72, h * 0.71)
      ..quadraticBezierTo(w * 0.56, h * 0.85, w * 0.34, h * 0.81)
      ..lineTo(w * 0.21, h * 0.85)
      ..close();
    canvas.drawPath(bubblePath, paint);

    // Lazo interior que sale hacia el destello superior derecho
    final innerLoop = Path()
      ..moveTo(w * 0.26, h * 0.65)
      ..quadraticBezierTo(w * 0.36, h * 0.44, w * 0.46, h * 0.56)
      ..quadraticBezierTo(w * 0.56, h * 0.67, w * 0.76, h * 0.31);
    canvas.drawPath(innerLoop, paint);

    // Destello principal (estrella de 4 puntas)
    final starPaint = Paint()
      ..color = const Color(0xFF56A3F7)
      ..style = PaintingStyle.fill;
    _drawSparkle(canvas, Offset(w * 0.81, h * 0.24), w * 0.08, starPaint);

    // Destello secundario dorado suave
    final miniStarPaint = Paint()
      ..color = const Color(0xFFE6C27A)
      ..style = PaintingStyle.fill;
    _drawSparkle(canvas, Offset(w * 0.89, h * 0.17), w * 0.038, miniStarPaint);
  }

  void _drawSparkle(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
