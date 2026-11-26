import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

/// Flame-powered interactive companion mascot for Kindred Path.
/// Features calm idle breathing, natural eye blinking, gentle waving,
/// and tap-to-bounce interaction with floating ice-blue sparkles.
class CompanionMascotGame extends FlameGame with TapCallbacks {
  final bool waving;
  late final MascotCharacterComponent mascotComponent;

  CompanionMascotGame({this.waving = true});

  @override
  Color backgroundColor() => Colors.transparent;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    mascotComponent = MascotCharacterComponent(waving: waving);
    await add(mascotComponent);
    await add(MascotSparkleComponent());
  }

  @override
  void onTapDown(TapDownEvent event) {
    super.onTapDown(event);
    mascotComponent.triggerHappyBounce();
  }
}

class MascotCharacterComponent extends PositionComponent
    with HasGameReference<CompanionMascotGame> {
  final bool waving;
  double _elapsed = 0.0;
  double _bounceTimer = 0.0;

  MascotCharacterComponent({required this.waving});

  void triggerHappyBounce() {
    _bounceTimer = 0.65;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_bounceTimer > 0) {
      _bounceTimer = math.max(0.0, _bounceTimer - dt);
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final s = math.min(size.x, size.y);
    if (s <= 0) return;

    final cx = size.x * 0.50;
    final idleBob = math.sin(_elapsed * 2.4) * (s * 0.022);
    final bounceOffset = _bounceTimer > 0
        ? -math.sin((_bounceTimer / 0.65) * math.pi) * (s * 0.08)
        : 0.0;
    final dy = idleBob + bounceOffset;

    // Blink every ~3.6 seconds for 0.14s
    final blinkPhase = _elapsed % 3.6;
    final isBlinking = blinkPhase > 3.46;

    // Soft ambient shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, s * 0.92),
        width: s * 0.44,
        height: s * 0.08,
      ),
      Paint()..color = const Color(0x18142336),
    );

    canvas.save();
    canvas.translate(0, dy);

    final hoodPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF569E73), Color(0xFF2D6A4F)],
      ).createShader(Rect.fromLTWH(0, 0, s, s));

    // Left & right ears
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

    final innerEarPaint = Paint()..color = const Color(0xFFDDF4D6);
    canvas.drawCircle(Offset(s * 0.31, s * 0.18), s * 0.032, innerEarPaint);
    canvas.drawCircle(Offset(s * 0.69, s * 0.18), s * 0.032, innerEarPaint);

    // Chubby body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, s * 0.68),
          width: s * 0.44,
          height: s * 0.36,
        ),
        Radius.circular(s * 0.18),
      ),
      hoodPaint,
    );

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

    // Feet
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

    // Left arm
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

    // Right arm (animated gentle wave!)
    final waveAngle = waving
        ? -0.68 + math.sin(_elapsed * 4.5) * 0.20
        : -0.45;
    canvas.save();
    canvas.translate(s * 0.74, waving ? s * 0.56 : s * 0.65);
    canvas.rotate(waveAngle);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: s * 0.10, height: s * 0.19),
        Radius.circular(s * 0.05),
      ),
      Paint()..color = Colors.white,
    );
    canvas.restore();

    // Rounded head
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

    // Visor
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

    // Eyes (blinking or open with sparkle)
    final eyePaint = Paint()..color = const Color(0xFFDDF4D6);
    if (isBlinking) {
      final blinkLinePaint = Paint()
        ..color = const Color(0xFFDDF4D6)
        ..strokeWidth = s * 0.025
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(s * 0.38, s * 0.36),
        Offset(s * 0.45, s * 0.36),
        blinkLinePaint,
      );
      canvas.drawLine(
        Offset(s * 0.55, s * 0.36),
        Offset(s * 0.62, s * 0.36),
        blinkLinePaint,
      );
    } else {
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

      final sparklePaint = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(s * 0.432, s * 0.335), s * 0.016, sparklePaint);
      canvas.drawCircle(Offset(s * 0.592, s * 0.335), s * 0.016, sparklePaint);
    }

    // Rosy cheeks
    final cheekPaint = Paint()
      ..color = const Color(0xFFFFB5C2).withValues(alpha: 0.65);
    canvas.drawCircle(Offset(s * 0.34, s * 0.425), s * 0.025, cheekPaint);
    canvas.drawCircle(Offset(s * 0.66, s * 0.425), s * 0.025, cheekPaint);

    // Friendly smile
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

    canvas.restore();
  }
}

class MascotSparkleComponent extends PositionComponent {
  double _t = 0.0;

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size = size;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _t += dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final s = math.min(size.x, size.y);
    if (s <= 0) return;

    final alpha1 = (0.35 + 0.35 * math.sin(_t * 2.2)).clamp(0.1, 0.8);
    final alpha2 = (0.35 + 0.35 * math.cos(_t * 1.9)).clamp(0.1, 0.8);

    canvas.drawCircle(
      Offset(s * 0.14, s * 0.24 + math.sin(_t * 1.8) * 3),
      s * 0.024,
      Paint()..color = const Color(0xFFF7A863).withValues(alpha: alpha1),
    );
    canvas.drawCircle(
      Offset(s * 0.87, s * 0.30 + math.cos(_t * 2.1) * 3),
      s * 0.022,
      Paint()..color = const Color(0xFFDDF4D6).withValues(alpha: alpha2),
    );
  }
}
