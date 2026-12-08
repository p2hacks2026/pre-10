import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'setting.dart';

class IExclamationLogo extends StatelessWidget {
  final double scale;
  final bool withAccentLines;
  final bool withConfetti;

  const IExclamationLogo({
    super.key,
    this.scale = 1.0,
    this.withAccentLines = false,
    this.withConfetti = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140 * scale,
      height: 140 * scale,
      child: CustomPaint(
        painter: _LogoPainter(
          withAccentLines: withAccentLines,
          withConfetti: withConfetti,
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  final bool withAccentLines;
  final bool withConfetti;

  _LogoPainter({
    required this.withAccentLines,
    required this.withConfetti,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final s = size.width / 140.0;

    final bluePaint = Paint()..color = AppColors.royalBlue;
    final redPaint = Paint()..color = AppColors.crimsonRed;

    // 左の青い「i」
    canvas.save();
    canvas.translate(cx - 20 * s, cy);
    canvas.rotate(-10 * math.pi / 180);
    canvas.drawCircle(Offset(0, -34 * s), 9.5 * s, bluePaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(0, 12 * s), width: 19 * s, height: 62 * s),
        Radius.circular(9.5 * s),
      ),
      bluePaint,
    );
    canvas.restore();

    // 右の赤い「!」
    canvas.save();
    canvas.translate(cx + 20 * s, cy);
    canvas.rotate(10 * math.pi / 180);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(0, -12 * s), width: 19 * s, height: 62 * s),
        Radius.circular(9.5 * s),
      ),
      redPaint,
    );
    canvas.drawCircle(Offset(0, 34 * s), 9.5 * s, redPaint);
    canvas.restore();

    if (withAccentLines) {
      final lineRed = Paint()
        ..color = AppColors.crimsonRed
        ..strokeWidth = 3.2 * s
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(18 * s, 32 * s), Offset(8 * s, 24 * s), lineRed);
      canvas.drawLine(Offset(26 * s, 22 * s), Offset(20 * s, 12 * s), lineRed);

      final lineBlue = Paint()
        ..color = AppColors.royalBlue
        ..strokeWidth = 3.2 * s
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(114 * s, 22 * s), Offset(120 * s, 12 * s), lineBlue);
      canvas.drawLine(Offset(122 * s, 32 * s), Offset(132 * s, 24 * s), lineBlue);
    }

    if (withConfetti) {
      final confettiBlue = Paint()
        ..color = AppColors.royalBlue
        ..strokeWidth = 4.0 * s
        ..strokeCap = StrokeCap.round;
      final confettiRed = Paint()
        ..color = AppColors.crimsonRed
        ..strokeWidth = 4.0 * s
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(Offset(32 * s, 28 * s), Offset(22 * s, 14 * s), confettiRed);
      canvas.drawLine(Offset(54 * s, 18 * s), Offset(50 * s, 6 * s), confettiBlue);
      canvas.drawLine(Offset(86 * s, 18 * s), Offset(92 * s, 6 * s), confettiRed);
      canvas.drawLine(Offset(112 * s, 32 * s), Offset(124 * s, 22 * s), confettiBlue);
      canvas.drawLine(Offset(22 * s, 64 * s), Offset(8 * s, 60 * s), confettiBlue);
      canvas.drawLine(Offset(118 * s, 72 * s), Offset(132 * s, 76 * s), confettiRed);
    }
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) => false;
}

class SmallRedAccentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.crimsonRed
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(14, 14), const Offset(2, 8), p);
    canvas.drawLine(const Offset(20, 8), const Offset(14, 0), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class PrimaryPillButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color color;
  final double width;
  final double height;

  const PrimaryPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = AppColors.royalBlue,
    this.width = 160,
    this.height = 42,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}