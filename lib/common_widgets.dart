import 'package:flutter/material.dart';
import 'models.dart';

class IExclamationLogo extends StatelessWidget {
  final double size;
  final bool showConfetti;

  const IExclamationLogo({
    super.key,
    this.size = 56,
    this.showConfetti = false,
  });

  @override
  Widget build(BuildContext context) {
    if (showConfetti) {
      return Image.asset(
        'assets/images/logo_confetti.png',
        width: size * 1.9,
        height: size * 1.9,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => SizedBox(
          width: size * 1.8,
          height: size * 1.6,
          child: CustomPaint(painter: _LogoPainter(showConfetti: true)),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Transform.rotate(
          angle: -0.16,
          child: Text(
            'i',
            style: TextStyle(
              color: AppColors.primaryBlue,
              fontSize: size * 1.15,
              fontWeight: FontWeight.w900,
              height: 1.0,
            ),
          ),
        ),
        const SizedBox(width: 2),
        Image.asset(
          'assets/images/exclamation_red.png',
          height: size * 1.05,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Text(
            '!',
            style: TextStyle(
              color: AppColors.accentRed,
              fontSize: size * 1.15,
              fontWeight: FontWeight.w900,
              height: 1.0,
            ),
          ),
        ),
      ],
    );
  }
}

class _LogoPainter extends CustomPainter {
  final bool showConfetti;

  _LogoPainter({required this.showConfetti});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final bluePaint = Paint()..color = AppColors.primaryBlue;
    final redPaint = Paint()..color = AppColors.accentRed;

    canvas.save();
    canvas.translate(cx - size.width * 0.14, cy);
    canvas.rotate(-0.18);
    canvas.drawCircle(
      Offset(0, -size.height * 0.22),
      size.width * 0.055,
      bluePaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, size.height * 0.06),
          width: size.width * 0.11,
          height: size.height * 0.34,
        ),
        const Radius.circular(8),
      ),
      bluePaint,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(cx + size.width * 0.14, cy);
    canvas.rotate(0.18);
    final path = Path()
      ..moveTo(-size.width * 0.075, -size.height * 0.28)
      ..lineTo(size.width * 0.075, -size.height * 0.28)
      ..lineTo(size.width * 0.045, size.height * 0.08)
      ..lineTo(-size.width * 0.045, size.height * 0.08)
      ..close();
    canvas.drawPath(path, redPaint);
    canvas.drawCircle(
      Offset(0, size.height * 0.22),
      size.width * 0.055,
      redPaint,
    );
    canvas.restore();

    if (showConfetti) {
      final lineBlue = Paint()
        ..color = AppColors.primaryBlue
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      final lineRed = Paint()
        ..color = AppColors.accentRed
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(
        Offset(cx - size.width * 0.36, cy - size.height * 0.25),
        Offset(cx - size.width * 0.26, cy - size.height * 0.18),
        lineRed,
      );
      canvas.drawLine(
        Offset(cx + size.width * 0.36, cy - size.height * 0.25),
        Offset(cx + size.width * 0.26, cy - size.height * 0.18),
        lineBlue,
      );
      canvas.drawLine(
        Offset(cx - size.width * 0.38, cy + size.height * 0.12),
        Offset(cx - size.width * 0.28, cy + size.height * 0.08),
        lineBlue,
      );
      canvas.drawLine(
        Offset(cx + size.width * 0.38, cy + size.height * 0.12),
        Offset(cx + size.width * 0.28, cy + size.height * 0.08),
        lineRed,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) =>
      oldDelegate.showConfetti != showConfetti;
}

class PrimaryPillButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final double width;

  const PrimaryPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor = AppColors.primaryBlue,
    this.width = 200,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 44,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ),
    );
  }
}

class QuadrantMapCard extends StatelessWidget {
  final IdeaPosition? position;
  final String pointLabel;

  const QuadrantMapCard({
    super.key,
    this.position,
    this.pointLabel = 'あなた',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.softBlueBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'イマジネーション',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text(
                '論理',
                style: TextStyle(fontSize: 10, color: AppColors.textDark),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1.45,
                  child: CustomPaint(
                    painter: _QuadrantAxisPainter(
                      position: position,
                      label: pointLabel,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                '直感',
                style: TextStyle(fontSize: 10, color: AppColors.textDark),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'リアル',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

class _QuadrantAxisPainter extends CustomPainter {
  final IdeaPosition? position;
  final String label;

  _QuadrantAxisPainter({this.position, required this.label});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textDark
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final cx = size.width / 2;
    final cy = size.height / 2;

    canvas.drawLine(Offset(cx, 0), Offset(cx, size.height), paint);
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), paint);

    // 上下左右の矢印
    canvas.drawLine(Offset(cx, 0), Offset(cx - 4, 5), paint);
    canvas.drawLine(Offset(cx, 0), Offset(cx + 4, 5), paint);

    canvas.drawLine(Offset(cx, size.height), Offset(cx - 4, size.height - 5), paint);
    canvas.drawLine(Offset(cx, size.height), Offset(cx + 4, size.height - 5), paint);

    canvas.drawLine(Offset(0, cy), Offset(5, cy - 4), paint);
    canvas.drawLine(Offset(0, cy), Offset(5, cy + 4), paint);

    canvas.drawLine(Offset(size.width, cy), Offset(size.width - 5, cy - 4), paint);
    canvas.drawLine(Offset(size.width, cy), Offset(size.width - 5, cy + 4), paint);

    if (position != null) {
      final px = cx + position!.x.clamp(-1.0, 1.0) * (size.width / 2 - 14);
      final py = cy - position!.y.clamp(-1.0, 1.0) * (size.height / 2 - 14);
      final dot = Offset(px, py);

      canvas.drawCircle(
        dot,
        5.5,
        Paint()
          ..color = AppColors.primaryBlue
          ..style = PaintingStyle.fill,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: AppColors.textDark,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(canvas, Offset(dot.dx - tp.width / 2, dot.dy + 7));
    }
  }

  @override
  bool shouldRepaint(covariant _QuadrantAxisPainter oldDelegate) =>
      oldDelegate.position != position || oldDelegate.label != label;
}

class CornerDecoratedScaffold extends StatelessWidget {
  final Widget child;

  const CornerDecoratedScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned(
            top: -45,
            left: -45,
            child: Container(
              width: 140,
              height: 140,
              decoration: const BoxDecoration(
                color: AppColors.primaryBlue,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -45,
            left: -45,
            child: Container(
              width: 130,
              height: 130,
              decoration: const BoxDecoration(
                color: AppColors.primaryBlue,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -40,
            right: -45,
            child: Container(
              width: 145,
              height: 145,
              decoration: const BoxDecoration(
                color: AppColors.accentRed,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(child: child),
        ],
      ),
    );
  }
}