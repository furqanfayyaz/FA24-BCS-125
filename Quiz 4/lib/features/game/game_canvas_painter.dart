import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/models/ball_model.dart';
import '../../core/models/brick_model.dart';

class GameCanvasPainter extends CustomPainter {
  final List<BrickModel> bricks;
  final List<BallModel> balls;
  final Offset? aimStart;
  final Offset? aimTarget;
  final Offset launchPosition;
  final double brickWidth;
  final double brickHeight;
  final double topOffset;
  final double bottomBoundary;
  final List<ParticleEffect> particles;

  GameCanvasPainter({
    required this.bricks,
    required this.balls,
    required this.aimStart,
    required this.aimTarget,
    required this.launchPosition,
    required this.brickWidth,
    required this.brickHeight,
    required this.topOffset,
    required this.bottomBoundary,
    required this.particles,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Field Background Gradient
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // 2. Draw Bottom Limit Line
    final linePaint = Paint()
      ..color = Colors.redAccent.withValues(alpha: 0.6)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, bottomBoundary),
      Offset(size.width, bottomBoundary),
      linePaint,
    );

    // 3. Draw Aiming Line
    if (aimStart != null && aimTarget != null) {
      _drawAimingLine(canvas, size);
    }

    // 4. Draw Bricks
    for (final brick in bricks) {
      if (brick.isDestroyed || brick.hp <= 0) continue;
      _drawBrick(canvas, brick);
    }

    // 5. Draw Particles
    for (final particle in particles) {
      final pPaint = Paint()
        ..color = particle.color.withValues(alpha: particle.opacity)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(particle.position, particle.radius, pPaint);
    }

    // 6. Draw Balls
    final ballPaint = Paint()
      ..color = const Color(0xFF00E676)
      ..style = PaintingStyle.fill;

    final glowPaint = Paint()
      ..color = const Color(0xFF00E676).withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    for (final ball in balls) {
      if (ball.isActive || ball.isReturning) {
        canvas.drawCircle(ball.position, ball.radius + 3, glowPaint);
        canvas.drawCircle(ball.position, ball.radius, ballPaint);
      }
    }

    // 7. Draw Launch Origin Marker
    final launcherPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(launchPosition, 7, launcherPaint);
  }

  void _drawAimingLine(Canvas canvas, Size size) {
    final start = launchPosition;
    final dir = (aimTarget! - aimStart!);
    if (dir.dy >= -10) return; // Only allow shooting upwards

    final normDir = dir / dir.distance;
    final end = start + normDir * 400;

    final paint = Paint()
      ..color = const Color(0xFF00E676)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    double dashWidth = 8, dashSpace = 6, distance = 0;
    while (distance < 350) {
      final p1 = start + normDir * distance;
      final p2 = start + normDir * min(distance + dashWidth, 350.0);

      // Bounce check off side walls
      if (p2.dx <= 10 || p2.dx >= size.width - 10) break;
      if (p2.dy <= topOffset) break;

      canvas.drawLine(p1, p2, paint);
      distance += dashWidth + dashSpace;
    }
  }

  void _drawBrick(Canvas canvas, BrickModel brick) {
    final x = brick.col * brickWidth + 4;
    final y = brick.row * brickHeight + topOffset + 4;
    final width = brickWidth - 8;
    final height = brickHeight - 8;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, width, height),
      const Radius.circular(8),
    );

    // Brick Shadow & Gradient
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          brick.color,
          brick.color.withValues(alpha: 0.75),
        ],
      ).createShader(rect.outerRect);

    canvas.drawRRect(rect, paint);

    // Inner Highlight Border
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(rect, borderPaint);

    // Text Label / Icon
    final textPainter = TextPainter(
      text: TextSpan(
        text: _getBrickText(brick),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          shadows: [Shadow(color: Colors.black45, blurRadius: 4)],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        x + (width - textPainter.width) / 2,
        y + (height - textPainter.height) / 2,
      ),
    );
  }

  String _getBrickText(BrickModel brick) {
    switch (brick.type) {
      case BrickType.bomb:
        return "💣 ${brick.hp}";
      case BrickType.laserRow:
        return "↔ ${brick.hp}";
      case BrickType.laserCol:
        return "↕ ${brick.hp}";
      case BrickType.extraBall:
        return "+1";
      case BrickType.normal:
      default:
        return "${brick.hp}";
    }
  }

  @override
  bool shouldRepaint(covariant GameCanvasPainter oldDelegate) => true;
}

class ParticleEffect {
  Offset position;
  Offset velocity;
  Color color;
  double radius;
  double opacity;

  ParticleEffect({
    required this.position,
    required this.velocity,
    required this.color,
    required this.radius,
    this.opacity = 1.0,
  });

  void update() {
    position += velocity;
    opacity = max(0, opacity - 0.04);
  }
}
