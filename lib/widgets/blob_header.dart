import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class BlobHeader extends StatelessWidget {
  /// Fraction of screen height for the header area (default matches login/home).
  final double heightFactor;

  const BlobHeader({
    super.key,
    this.heightFactor = 0.36,
  });

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * heightFactor;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _BlobPainter()),
    );
  }
}

class _BlobPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Figma ellipse dimensions: 1101.84 × 526 dp (aspect ratio ≈ 2.094 : 1)
    final double eW = w * 1.55;
    final double eH = eW * (526.0 / 1101.84);

    // ── Layer 1: Dark navy ellipse (behind) ───────────────────────────────
    final paintDark = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.18, h * 0.38),
        width: eW,
        height: eH,
      ),
      paintDark,
    );

    // ── Layer 2: Light blue ellipse (in front) ────────────────────────────
    final paintLight = Paint()
      ..color = AppColors.primaryLight
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.78, h * 0.12),
        width: eW,
        height: eH,
      ),
      paintLight,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
