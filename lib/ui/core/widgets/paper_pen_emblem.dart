import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';

/// Official Paper Pen Publishing House book emblem rendered in proper
/// Deep Burgundy / Warm Brown (light mode) or Warm Ivory / Muted Rose (dark mode).
class PaperPenEmblem extends StatelessWidget {
  /// Creates a [PaperPenEmblem].
  const PaperPenEmblem({
    super.key,
    this.size = 40,
    this.lightOnDark = false,
    this.backgroundColor = AppColors.softCream,
    this.borderColor = AppColors.borderSand,
  });

  final double size;
  final bool lightOnDark;
  final Color backgroundColor;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    final assetPath = lightOnDark
        ? 'assets/images/brand_book_logo_light.png'
        : 'assets/images/brand_book_logo.png';

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.14),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(size * 0.24),
          border: Border.all(color: borderColor, width: 1.2),
        ),
        child: Image.asset(
          assetPath,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

/// Full official brand lockup displaying "Paper Pen Publishing House"
/// paired with the brand-colored standing book emblem.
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
    final isUltraCompact = width < 420;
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
            lightOnDark: lightText,
            backgroundColor: lightText
                ? AppColors.paperWhite.withValues(alpha: 0.12)
                : AppColors.softCream,
            borderColor: lightText
                ? AppColors.paperWhite.withValues(alpha: 0.28)
                : AppColors.borderSand,
          ),
          SizedBox(width: isUltraCompact ? 7 : isCompact ? 9 : 12),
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
                        : isUltraCompact
                        ? 13.0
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
