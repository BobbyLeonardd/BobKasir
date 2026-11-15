import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'bobkasir_theme.dart';

Path _buildSerratedPath(Size size, double toothHeight, double cornerRadius) {
  final path = Path();
  if (size.width <= 0 || size.height <= 0) return path;

  final w = size.width;
  final h = size.height;
  final r = math.min(cornerRadius, math.min(w / 2, h / 2));
  final th = math.min(toothHeight, h / 2);

  path.moveTo(0, r);
  if (r > 0) {
    path.arcToPoint(Offset(r, 0), radius: Radius.circular(r));
  }
  path.lineTo(w - r, 0);
  if (r > 0) {
    path.arcToPoint(Offset(w, r), radius: Radius.circular(r));
  }
  path.lineTo(w, h - th);

  const nominalToothWidth = 12.0;
  final toothCount = (w / nominalToothWidth).round().clamp(1, 500);
  final toothWidth = w / toothCount;

  for (int i = 0; i < toothCount; i++) {
    final startX = w - (i * toothWidth);
    final midX = startX - (toothWidth / 2);
    final endX = startX - toothWidth;
    path.lineTo(midX, h);
    path.lineTo(endX, h - th);
  }

  path.lineTo(0, r);
  path.close();
  return path;
}

class _SerratedReceiptClipper extends CustomClipper<Path> {
  final double toothHeight;
  final double cornerRadius;

  const _SerratedReceiptClipper({
    required this.toothHeight,
    required this.cornerRadius,
  });

  @override
  Path getClip(Size size) => _buildSerratedPath(size, toothHeight, cornerRadius);

  @override
  bool shouldReclip(_SerratedReceiptClipper oldClipper) =>
      oldClipper.toothHeight != toothHeight ||
      oldClipper.cornerRadius != cornerRadius;
}

class _SerratedReceiptPainter extends CustomPainter {
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;
  final double toothHeight;
  final double cornerRadius;

  const _SerratedReceiptPainter({
    required this.backgroundColor,
    required this.borderColor,
    this.borderWidth = 1.0,
    this.toothHeight = 8.0,
    this.cornerRadius = 12.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildSerratedPath(size, toothHeight, cornerRadius);

    final fillPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    if (borderWidth > 0) {
      final strokePaint = Paint()
        ..color = borderColor
        ..strokeWidth = borderWidth
        ..style = PaintingStyle.stroke;
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(_SerratedReceiptPainter oldDelegate) =>
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.borderColor != borderColor ||
      oldDelegate.borderWidth != borderWidth ||
      oldDelegate.toothHeight != toothHeight ||
      oldDelegate.cornerRadius != cornerRadius;
}

class ReceiptFooterStamp extends StatelessWidget {
  final TextStyle? style;
  final EdgeInsetsGeometry padding;

  const ReceiptFooterStamp({
    super.key,
    this.style,
    this.padding = const EdgeInsets.symmetric(vertical: 8.0),
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<BobKasirColors>();
    final defaultStyle = TextStyle(
      fontFamily: BobKasirTheme.fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
      color: colors?.muted ?? const Color(0xFF635145),
    );

    return Padding(
      padding: padding,
      child: Center(
        child: Text(
          'Dibuat dengan BobKasir',
          style: defaultStyle.merge(style),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class SerratedReceiptCard extends StatelessWidget {
  final Widget child;
  final bool showFooter;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double toothHeight;

  const SerratedReceiptCard({
    super.key,
    required this.child,
    this.showFooter = true,
    this.padding = const EdgeInsets.all(16.0),
    this.backgroundColor,
    this.borderColor,
    this.toothHeight = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<BobKasirColors>();
    final effectiveBg = backgroundColor ?? colors?.surface ?? Colors.white;
    final effectiveBorder = borderColor ?? colors?.border ?? const Color(0xFF806D60);

    return CustomPaint(
      painter: _SerratedReceiptPainter(
        backgroundColor: effectiveBg,
        borderColor: effectiveBorder,
        borderWidth: 1.0,
        toothHeight: toothHeight,
        cornerRadius: BobKasirRadii.card,
      ),
      child: ClipPath(
        clipper: _SerratedReceiptClipper(
          toothHeight: toothHeight,
          cornerRadius: BobKasirRadii.card,
        ),
        child: Padding(
          padding: padding.add(EdgeInsets.only(bottom: toothHeight)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              child,
              if (showFooter) ...[
                const SizedBox(height: 12),
                const ReceiptFooterStamp(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
