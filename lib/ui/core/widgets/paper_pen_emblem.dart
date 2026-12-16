import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';

/// Minimal literary emblem combining an open book silhouette and a fountain-pen nib.
class PaperPenEmblem extends StatelessWidget {
  /// Creates a [PaperPenEmblem].
  const PaperPenEmblem({
    super.key,
    this.size = 40,
    this.backgroundColor = AppColors.softCream,
    this.borderColor = AppColors.borderSand,
    this.inkColor = AppColors.deepBurgundy,
  });

  final double size;
  final Color backgroundColor;
  final Color borderColor;
  final Color inkColor;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(size * 0.24),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: CustomPaint(
          painter: _PaperPenEmblemPainter(inkColor: inkColor),
        ),
      ),
    );
  }
}

class _PaperPenEmblemPainter extends CustomPainter {
  const _PaperPenEmblemPainter({required this.inkColor});

  final Color inkColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bookStroke = Paint()
      ..color = inkColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.055).clamp(1.6, 3.0)
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final leftPage = Path()
      ..moveTo(w * 0.23, h * 0.35)
      ..quadraticBezierTo(w * 0.37, h * 0.31, w * 0.50, h * 0.39)
      ..lineTo(w * 0.50, h * 0.76)
      ..quadraticBezierTo(w * 0.37, h * 0.69, w * 0.23, h * 0.73)
      ..close();

    final rightPage = Path()
      ..moveTo(w * 0.77, h * 0.35)
      ..quadraticBezierTo(w * 0.63, h * 0.31, w * 0.50, h * 0.39)
      ..lineTo(w * 0.50, h * 0.76)
      ..quadraticBezierTo(w * 0.63, h * 0.69, w * 0.77, h * 0.73)
      ..close();

    canvas.drawPath(leftPage, bookStroke);
    canvas.drawPath(rightPage, bookStroke);

    final nibFill = Paint()
      ..color = inkColor
      ..style = PaintingStyle.fill;

    final nibPath = Path()
      ..moveTo(w * 0.50, h * 0.17)
      ..lineTo(w * 0.575, h * 0.31)
      ..lineTo(w * 0.50, h * 0.385)
      ..lineTo(w * 0.425, h * 0.31)
      ..close();

    canvas.drawPath(nibPath, nibFill);

    final nibCutout = Paint()
      ..color = AppColors.softCream
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.285),
      (w * 0.02).clamp(0.8, 1.8),
      nibCutout,
    );
  }

  @override
  bool shouldRepaint(covariant _PaperPenEmblemPainter oldDelegate) =>
      oldDelegate.inkColor != inkColor;
}

/// Full official brand lockup displaying "Paper Pen Publishing House".
class BrandWordmark extends StatelessWidget {
  /// Creates a [BrandWordmark].
  const BrandWordmark({
    super.key,
    this.showSubtitle = true,
    this.lightText = false,
    this.emblemSize = 40,
    this.allowMultiLine = false,
  });

  final bool showSubtitle;
  final bool lightText;
  final double emblemSize;
  final bool allowMultiLine;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 480;
    final primaryText = lightText ? AppColors.paperWhite : AppColors.charcoal;
    final secondaryText = lightText
        ? AppColors.softCream.withValues(alpha: 0.85)
        : AppColors.warmBrown;

    return Semantics(
      excludeSemantics: true,
      label: showSubtitle
          ? 'Paper Pen Publishing House — North Bengal Book Fairs, Est. 2022'
          : 'Paper Pen Publishing House',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PaperPenEmblem(
            size: emblemSize,
            backgroundColor: lightText
                ? AppColors.paperWhite.withValues(alpha: 0.12)
                : AppColors.softCream,
            borderColor: lightText
                ? AppColors.paperWhite.withValues(alpha: 0.28)
                : AppColors.borderSand,
            inkColor: lightText ? AppColors.paperWhite : AppColors.deepBurgundy,
          ),
          SizedBox(width: isCompact ? 9 : 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Paper Pen Publishing House',
                  maxLines: allowMultiLine ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(
                    fontSize: allowMultiLine
                        ? 16
                        : isCompact
                        ? 13.8
                        : 18,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                    letterSpacing: -0.1,
                    height: 1.2,
                  ),
                ),
                if (showSubtitle)
                  Text(
                    'North Bengal Book Fairs • Est. 2022',
                    maxLines: allowMultiLine ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                      color: secondaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
