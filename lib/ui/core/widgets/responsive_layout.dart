import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';

/// Shared responsive breakpoints based on window width.
abstract final class AppBreakpoints {
  static const double tablet = 680;
  static const double desktop = 1020;
  static const double maxContentWidth = 1180;
}

/// Centers content inside [AppBreakpoints.maxContentWidth] with adaptive padding.
class ResponsiveContainer extends StatelessWidget {
  /// Creates a [ResponsiveContainer].
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width >= AppBreakpoints.desktop
        ? 40.0
        : width >= AppBreakpoints.tablet
        ? 28.0
        : width < 400
        ? 14.0
        : 18.0;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: child,
        ),
      ),
    );
  }
}

/// Alternating section surface wrapper with consistent vertical breathing room.
class SectionSurface extends StatelessWidget {
  /// Creates a [SectionSurface].
  const SectionSurface({
    super.key,
    required this.child,
    this.useCreamBackground = false,
    this.verticalPadding,
  });

  final Widget child;
  final bool useCreamBackground;
  final double? verticalPadding;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final padY =
        verticalPadding ?? (width >= AppBreakpoints.tablet ? 72.0 : 48.0);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: useCreamBackground ? AppColors.softCream : AppColors.warmIvory,
        border: const Border(
          bottom: BorderSide(color: AppColors.borderSand, width: 0.75),
        ),
      ),
      padding: EdgeInsets.symmetric(vertical: padY),
      child: ResponsiveContainer(child: child),
    );
  }
}

/// Editorial section heading block with eyebrow label, serif title, and subtitle.
class SectionHeader extends StatelessWidget {
  /// Creates a [SectionHeader].
  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.centered = false,
    this.maxTextWidth = 700,
    this.headingLevel = 2,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final bool centered;
  final double maxTextWidth;
  final int headingLevel;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < AppBreakpoints.tablet;

    return Align(
      alignment: centered ? Alignment.center : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxTextWidth),
        child: Column(
          crossAxisAlignment:
              centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.mutedRoseSoft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.mutedRose.withValues(alpha: 0.45),
                ),
              ),
              child: Text(
                eyebrow.toUpperCase(),
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.deepBurgundy,
                  letterSpacing: 1.0,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Semantics(
              header: true,
              headingLevel: headingLevel,
              child: Text(
                title,
                textAlign: centered ? TextAlign.center : TextAlign.start,
                style: (isCompact
                        ? textTheme.headlineMedium
                        : textTheme.headlineLarge)
                    ?.copyWith(color: AppColors.charcoal),
              ),
            ),
            if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                subtitle!,
                textAlign: centered ? TextAlign.center : TextAlign.start,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.charcoalMuted,
                  fontSize: isCompact ? 15 : 16,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
