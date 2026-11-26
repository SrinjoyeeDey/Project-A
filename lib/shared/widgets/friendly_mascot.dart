import 'package:flutter/material.dart';

/// Cute, friendly companion mascot matching the Frosted Slate-Blue & Ice-White aesthetic.
class FriendlyCompanionMascot extends StatelessWidget {
  final double size;
  final bool waving;

  const FriendlyCompanionMascot({
    super.key,
    this.size = 96,
    this.waving = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FriendlyMascotPainter(waving: waving),
      ),
    );
  }
}

class _FriendlyMascotPainter extends CustomPainter {
  final bool waving;

  _FriendlyMascotPainter({required this.waving});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final cx = s * 0.50;

    // Soft ambient shadow under mascot
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, s * 0.92),
        width: s * 0.44,
        height: s * 0.08,
      ),
      Paint()..color = const Color(0x18142336),
    );

    // Cute rounded ear-hoods (left & right)
    final hoodPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF4B8CD9), Color(0xFF28598A)],
      ).createShader(Rect.fromLTWH(0, 0, s, s));

    final leftEar = Path()
      ..moveTo(s * 0.27, s * 0.26)
      ..quadraticBezierTo(s * 0.22, s * 0.07, s * 0.37, s * 0.16)
      ..close();
    canvas.drawPath(leftEar, hoodPaint);

    final rightEar = Path()
      ..moveTo(s * 0.73, s * 0.26)
      ..quadraticBezierTo(s * 0.78, s * 0.07, s * 0.63, s * 0.16)
      ..close();
    canvas.drawPath(rightEar, hoodPaint);

    // Inner ear highlights (soft ice-blue)
    final innerEarPaint = Paint()..color = const Color(0xFFD6E9FA);
    canvas.drawCircle(Offset(s * 0.31, s * 0.18), s * 0.032, innerEarPaint);
    canvas.drawCircle(Offset(s * 0.69, s * 0.18), s * 0.032, innerEarPaint);

    // Chubby body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, s * 0.68),
        width: s * 0.44,
        height: s * 0.36,
      ),
      Radius.circular(s * 0.18),
    );
    canvas.drawRRect(bodyRect, hoodPaint);

    // White belly patch
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, s * 0.70),
          width: s * 0.26,
          height: s * 0.22,
        ),
        Radius.circular(s * 0.12),
      ),
      Paint()..color = Colors.white,
    );

    // Little feet
    final footPaint = Paint()..color = const Color(0xFF1C304A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(s * 0.41, s * 0.87),
          width: s * 0.12,
          height: s * 0.07,
        ),
        Radius.circular(s * 0.035),
      ),
      footPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(s * 0.59, s * 0.87),
          width: s * 0.12,
          height: s * 0.07,
        ),
        Radius.circular(s * 0.035),
      ),
      footPaint,
    );

    // Left arm (resting)
    canvas.save();
    canvas.translate(s * 0.27, s * 0.65);
    canvas.rotate(0.45);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: s * 0.10, height: s * 0.18),
        Radius.circular(s * 0.05),
      ),
      Paint()..color = Colors.white,
    );
    canvas.restore();

    // Right arm (waving up!)
    canvas.save();
    canvas.translate(s * 0.74, waving ? s * 0.56 : s * 0.65);
    canvas.rotate(waving ? -0.65 : -0.45);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: s * 0.10, height: s * 0.19),
        Radius.circular(s * 0.05),
      ),
      Paint()..color = Colors.white,
    );
    canvas.restore();

    // Rounded head (blue hood outer)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, s * 0.36),
          width: s * 0.54,
          height: s * 0.42,
        ),
        Radius.circular(s * 0.21),
      ),
      hoodPaint,
    );

    // White face inner
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, s * 0.37),
          width: s * 0.44,
          height: s * 0.32,
        ),
        Radius.circular(s * 0.16),
      ),
      Paint()..color = Colors.white,
    );

    // Dark slate visor/eye backdrop
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, s * 0.36),
          width: s * 0.36,
          height: s * 0.19,
        ),
        Radius.circular(s * 0.095),
      ),
      Paint()..color = const Color(0xFF142336),
    );

    // Friendly glowing sky-blue eyes
    final eyePaint = Paint()..color = const Color(0xFF6EC8FF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(s * 0.42, s * 0.355),
          width: s * 0.065,
          height: s * 0.09,
        ),
        Radius.circular(s * 0.032),
      ),
      eyePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(s * 0.58, s * 0.355),
          width: s * 0.065,
          height: s * 0.09,
        ),
        Radius.circular(s * 0.032),
      ),
      eyePaint,
    );

    // Eye sparkles (makes it look super cute & friendly!)
    final sparklePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(s * 0.432, s * 0.335), s * 0.016, sparklePaint);
    canvas.drawCircle(Offset(s * 0.592, s * 0.335), s * 0.016, sparklePaint);

    // Subtle rosy cheeks
    final cheekPaint = Paint()..color = const Color(0xFFFFB5C2).withValues(alpha: 0.65);
    canvas.drawCircle(Offset(s * 0.34, s * 0.425), s * 0.025, cheekPaint);
    canvas.drawCircle(Offset(s * 0.66, s * 0.425), s * 0.025, cheekPaint);

    // Tiny friendly smile
    final smilePath = Path()
      ..moveTo(s * 0.47, s * 0.47)
      ..quadraticBezierTo(cx, s * 0.50, s * 0.53, s * 0.47);
    canvas.drawPath(
      smilePath,
      Paint()
        ..color = const Color(0xFF28598A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.02
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _FriendlyMascotPainter oldDelegate) =>
      oldDelegate.waving != waving;
}
