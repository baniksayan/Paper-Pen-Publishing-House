import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';

/// Secondary supporting initiative section (Sections 4D & 12):
/// Independent Author stall support & publishing service starting at ₹499.
class AuthorPublishingSecondarySection extends StatelessWidget {
  /// Creates an [AuthorPublishingSecondarySection].
  const AuthorPublishingSecondarySection({
    super.key,
    required this.siteConfig,
  });

  final SiteConfig siteConfig;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= AppBreakpoints.tablet;

    return SectionSurface(
      useCreamBackground: false,
      verticalPadding: 44,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.softCream,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderSand),
        ),
        child: isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: _buildCopy(textTheme)),
                  const SizedBox(width: 24),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/publishing'),
                    icon: const Icon(Icons.edit_note_rounded, size: 19),
                    label: const Text('Supporting Author Services'),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCopy(textTheme),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/publishing'),
                    icon: const Icon(Icons.edit_note_rounded, size: 19),
                    label: const Text('Supporting Author Services'),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildCopy(TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SUPPORTING INITIATIVE FOR INDEPENDENT AUTHORS',
          style: textTheme.labelMedium?.copyWith(
            color: AppColors.warmBrown,
            letterSpacing: 0.9,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Book Fair Stall Support & Publishing Assistance',
          style: textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          'While our primary focus is bringing affordable books to readers, independent authors who already have printed copies can request stall support to reach book fair visitors. Paper Pen Publishing House also offers a publishing-related service starting at ₹${siteConfig.publishingStartingPriceInr}, subject to applicable terms and conditions.',
          style: textTheme.bodyMedium,
        ),
      ],
    );
  }
}
