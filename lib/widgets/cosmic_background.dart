import 'package:flutter/material.dart';

/// Full-screen cosmic background (purple/blue glow + particles) for admin sub-pages.
class CosmicBackground extends StatelessWidget {
  const CosmicBackground({super.key});

  static const Color accentPurple = Color(0xFF7C4DFF);

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(
        painter: _CosmicPageBackgroundPainter(),
      ),
    );
  }
}

class _CosmicPageBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF0A0A0F),
          const Color(0xFF0D0D18),
          const Color(0xFF0A0A12),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgGradient);

    final nebula1 = Paint()
      ..shader = RadialGradient(
        colors: [
          CosmicBackground.accentPurple.withOpacity(0.15),
          CosmicBackground.accentPurple.withOpacity(0.04),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.2, h * 0.2), radius: w * 0.7));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), nebula1);

    final nebula2 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF448AFF).withOpacity(0.08),
          Colors.transparent,
        ],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.85, h * 0.6), radius: w * 0.5));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), nebula2);

    final dotPaint = Paint()..color = Colors.white.withOpacity(0.12);
    for (var i = 0; i < 50; i++) {
      final x = (i * 41.3 + 7) % w;
      final y = (i * 19.7 + 13) % h;
      canvas.drawCircle(Offset(x, y), 1.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
