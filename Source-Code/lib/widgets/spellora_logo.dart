import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Custom vector logo mark for Spellora: a layered botanical-teal rounded badge
/// framing an open book whose spine forms a fountain-pen nib, topped by a warm
/// amber spark. Crisp at any screen density without bundled raster assets.
class SpelloraLogo extends StatelessWidget {
  final double size;

  const SpelloraLogo({super.key, this.size = 112});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SpelloraLogoPainter(isDark: isDark),
      ),
    );
  }
}

class _SpelloraLogoPainter extends CustomPainter {
  final bool isDark;

  _SpelloraLogoPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Outer rounded squircle gradient badge
    final badgeRect = Rect.fromLTWH(0, 0, w, h);
    final badgeRRect = RRect.fromRectAndRadius(
      badgeRect,
      Radius.circular(w * 0.28),
    );

    final badgePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF1E7E71), Color(0xFF134F4A)]
            : const [Color(0xFF219687), Color(0xFF13645B)],
      ).createShader(badgeRect);

    // Subtle soft drop shadow under the badge
    final shadowPaint = Paint()
      ..color = (isDark ? Colors.black : const Color(0xFF13645B))
          .withValues(alpha: isDark ? 0.45 : 0.26)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.12);
    canvas.drawRRect(badgeRRect.shift(Offset(0, w * 0.05)), shadowPaint);
    canvas.drawRRect(badgeRRect, badgePaint);

    // Inner hairline highlight frame
    final innerFrame = RRect.fromRectAndRadius(
      badgeRect.deflate(w * 0.06),
      Radius.circular(w * 0.23),
    );
    final framePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.015;
    canvas.drawRRect(innerFrame, framePaint);

    // Open book pages (left & right curving wings)
    final pageColor = isDark ? const Color(0xFFF6F1E7) : Colors.white;
    final pagePaint = Paint()
      ..color = pageColor
      ..style = PaintingStyle.fill;

    final leftPage = Path()
      ..moveTo(w * 0.5, h * 0.72)
      ..quadraticBezierTo(w * 0.36, h * 0.65, w * 0.21, h * 0.69)
      ..lineTo(w * 0.21, h * 0.40)
      ..quadraticBezierTo(w * 0.36, h * 0.35, w * 0.5, h * 0.43)
      ..close();

    final rightPage = Path()
      ..moveTo(w * 0.5, h * 0.72)
      ..quadraticBezierTo(w * 0.64, h * 0.65, w * 0.79, h * 0.69)
      ..lineTo(w * 0.79, h * 0.40)
      ..quadraticBezierTo(w * 0.64, h * 0.35, w * 0.5, h * 0.43)
      ..close();

    // Soft stacked back page ribbon
    final backRibbon = Paint()
      ..color = pageColor.withValues(alpha: 0.32)
      ..style = PaintingStyle.fill;
    final backLeft = Path()
      ..moveTo(w * 0.5, h * 0.76)
      ..quadraticBezierTo(w * 0.35, h * 0.70, w * 0.19, h * 0.73)
      ..lineTo(w * 0.19, h * 0.69)
      ..quadraticBezierTo(w * 0.36, h * 0.65, w * 0.5, h * 0.72)
      ..close();
    final backRight = Path()
      ..moveTo(w * 0.5, h * 0.76)
      ..quadraticBezierTo(w * 0.65, h * 0.70, w * 0.81, h * 0.73)
      ..lineTo(w * 0.81, h * 0.69)
      ..quadraticBezierTo(w * 0.64, h * 0.65, w * 0.5, h * 0.72)
      ..close();
    canvas.drawPath(backLeft, backRibbon);
    canvas.drawPath(backRight, backRibbon);

    canvas.drawPath(leftPage, pagePaint);
    canvas.drawPath(rightPage, pagePaint);

    // Subtle ruled text lines inside pages
    final linePaint = Paint()
      ..color = (isDark ? const Color(0xFF1A7F72) : SpelloraColors.primaryLight)
          .withValues(alpha: 0.25)
      ..strokeWidth = w * 0.022
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.27, h * 0.48),
      Offset(w * 0.43, h * 0.485),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.27, h * 0.555),
      Offset(w * 0.41, h * 0.56),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.57, h * 0.485),
      Offset(w * 0.73, h * 0.48),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.59, h * 0.56),
      Offset(w * 0.73, h * 0.555),
      linePaint,
    );

    // Subtle center spine divider
    final spinePaint = Paint()
      ..color = (isDark ? const Color(0xFF134F4A) : const Color(0xFF13645B))
          .withValues(alpha: 0.35)
      ..strokeWidth = w * 0.02;
    canvas.drawLine(
      Offset(w * 0.5, h * 0.43),
      Offset(w * 0.5, h * 0.72),
      spinePaint,
    );

    // Fountain-pen nib rising cleanly above the center spine
    final nibPaint = Paint()
      ..color = isDark ? SpelloraColors.accentAmberDark : const Color(0xFFF29A4E)
      ..style = PaintingStyle.fill;
    final nib = Path()
      ..moveTo(w * 0.5, h * 0.16)
      ..lineTo(w * 0.585, h * 0.31)
      ..lineTo(w * 0.5, h * 0.42)
      ..lineTo(w * 0.415, h * 0.31)
      ..close();
    canvas.drawPath(nib, nibPaint);

    // Nib ink slit + eyelet dot
    final slitPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..strokeWidth = w * 0.018
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.5, h * 0.18),
      Offset(w * 0.5, h * 0.285),
      slitPaint,
    );
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.295),
      w * 0.024,
      Paint()..color = Colors.white,
    );

    // Small decorative 4-point sparkle beside the nib
    final sparkPaint = Paint()..color = const Color(0xFFFFD599);
    _drawSpark(canvas, Offset(w * 0.69, h * 0.22), w * 0.055, sparkPaint);
    _drawSpark(canvas, Offset(w * 0.30, h * 0.27), w * 0.032, sparkPaint);
  }

  void _drawSpark(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - radius)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SpelloraLogoPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
