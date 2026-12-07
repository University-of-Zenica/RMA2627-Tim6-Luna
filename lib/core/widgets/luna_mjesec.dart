import 'package:flutter/material.dart';
import '../theme/luna_boje.dart';

/// Logo aplikacije: polumjesec s gradijentom i sjenom.
class LunaMjesec extends StatelessWidget {
  final double velicina;

  const LunaMjesec({super.key, this.velicina = 140});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(velicina),
      painter: _MjesecPainter(),
    );
  }
}

class _MjesecPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;

    final krug = Path()
      ..addOval(Rect.fromCircle(center: Offset(r, r), radius: r));
    final isjecak = Path()
      ..addOval(Rect.fromCircle(center: Offset(r * 1.45, r * 0.7), radius: r * 0.85));

    final mjesec = Path.combine(PathOperation.difference, krug, isjecak);

    canvas.drawShadow(mjesec, LunaBoje.ruza, 12, true);

    final boja = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [LunaBoje.breskva, LunaBoje.ruza],
      ).createShader(Offset.zero & size);

    canvas.drawPath(mjesec, boja);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}