import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

/// Serene, non-cartoon organic horizon illustration for headers & auth banners.
class CalmHorizonIllustration extends StatelessWidget {
  final double height;

  const CalmHorizonIllustration({super.key, this.height = 110});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: CustomPaint(
          painter: _CalmHorizonPainter(),
        ),
      ),
    );
  }
}

class _CalmHorizonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Warm cream sky base
    final bgPaint = Paint()..color = AppColors.warmCream;
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Warm sun circle
    final sunPaint = Paint()..color = AppColors.warmYellow.withValues(alpha: 0.72);
    canvas.drawCircle(
      Offset(size.width * 0.80, size.height * 0.34),
      size.height * 0.24,
      sunPaint,
    );

    // Soft coral subtle accent circle
    final coralPaint = Paint()..color = AppColors.softCoral.withValues(alpha: 0.22);
    canvas.drawCircle(
      Offset(size.width * 0.16, size.height * 0.26),
      size.height * 0.18,
      coralPaint,
    );

    // Back hill (Soft Sage)
    final backHill = Path()
      ..moveTo(0, size.height * 0.65)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.38,
        size.width * 0.58,
        size.height * 0.58,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height * 0.72,
        size.width,
        size.height * 0.48,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(backHill, Paint()..color = AppColors.softSage);

    // Front hill (Primary Teal Light)
    final frontHill = Path()
      ..moveTo(0, size.height * 0.82)
      ..quadraticBezierTo(
        size.width * 0.36,
        size.height * 0.55,
        size.width * 0.72,
        size.height * 0.76,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height * 0.85,
        size.width,
        size.height * 0.70,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      frontHill,
      Paint()..color = AppColors.primaryTeal.withValues(alpha: 0.22),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Abstract, warm parent-and-child organic emblem for dashboard & profile cards.
class ParentChildEmblem extends StatelessWidget {
  final double size;

  const ParentChildEmblem({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ParentChildEmblemPainter()),
    );
  }
}

class _ParentChildEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;

    // Soft organic pebble background
    canvas.drawCircle(
      Offset(s * 0.5, s * 0.5),
      s * 0.48,
      Paint()..color = AppColors.primaryTealLight,
    );

    // Parent arc
    final parentPaint = Paint()
      ..color = AppColors.primaryTealDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.085
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(s * 0.44, s * 0.58),
        width: s * 0.52,
        height: s * 0.52,
      ),
      3.4,
      2.6,
      false,
      parentPaint,
    );

    // Parent head
    canvas.drawCircle(
      Offset(s * 0.36, s * 0.32),
      s * 0.095,
      Paint()..color = AppColors.deepNavy,
    );

    // Child head (warm coral)
    canvas.drawCircle(
      Offset(s * 0.64, s * 0.45),
      s * 0.075,
      Paint()..color = AppColors.softCoral,
    );

    // Child arc
    final childPaint = Paint()
      ..color = AppColors.softCoral
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.075
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(s * 0.64, s * 0.66),
        width: s * 0.30,
        height: s * 0.30,
      ),
      3.5,
      2.4,
      false,
      childPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Subtle stepping-stone developmental path graphic for Assessment Intro / Completion.
class MilestonePathGraphic extends StatelessWidget {
  final double height;

  const MilestonePathGraphic({super.key, this.height = 76});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(painter: _MilestonePathPainter()),
    );
  }
}

class _MilestonePathPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.08, size.height * 0.65)
      ..cubicTo(
        size.width * 0.30,
        size.height * 0.15,
        size.width * 0.65,
        size.height * 0.90,
        size.width * 0.92,
        size.height * 0.35,
      );

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primaryTeal.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    final nodes = [
      (Offset(size.width * 0.08, size.height * 0.65), AppColors.softSageDark, 7.0),
      (Offset(size.width * 0.36, size.height * 0.43), AppColors.warmYellow, 8.0),
      (Offset(size.width * 0.64, size.height * 0.61), AppColors.softCoral, 8.0),
      (Offset(size.width * 0.92, size.height * 0.35), AppColors.primaryTeal, 9.5),
    ];

    for (final (center, color, radius) in nodes) {
      canvas.drawCircle(center, radius + 4, Paint()..color = AppColors.white);
      canvas.drawCircle(center, radius, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
