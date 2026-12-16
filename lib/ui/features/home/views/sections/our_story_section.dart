import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';

/// Section 02 — Our Story since 2022 across North Bengal book fairs.
class OurStorySection extends StatelessWidget {
  /// Creates an [OurStorySection].
  const OurStorySection({
    super.key,
    required this.siteConfig,
    this.showFullPageLink = true,
  });

  final SiteConfig siteConfig;
  final bool showFullPageLink;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= AppBreakpoints.desktop;

    final imageCard = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.paperWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSand),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Image.asset(
            'assets/images/literary_reading_corner.jpg',
            fit: BoxFit.cover,
            semanticLabel:
                'Warm sunlit wooden bookshelf filled with classic books beside a cozy reading chair',
          ),
        ),
      ),
    );

    final narrative = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          eyebrow: 'Our Story',
          title: 'More Than Books. A Community of Readers.',
        ),
        const SizedBox(height: 18),
        Text(
          'Paper Pen Publishing House began its journey at the Cooch Behar Book Fair in 2022, founded by Sayan Banik and co-founded by Rahul Kumar Routh with a heartfelt conviction: people who genuinely love reading should never be priced out by steep retail MRPs.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: 14),
        Text(
          'What started as a welcoming book fair stall soon grew through word of mouth and returning readers. Encouraged by North Bengal\'s reading community, we brought our shelves to Dinhata Book Fair and expanded into Alipurduar Book Fair — meeting students, families, and lifelong book lovers face to face.',
          style: textTheme.bodyLarge?.copyWith(color: AppColors.charcoalMuted),
        ),
        const SizedBox(height: 14),
        Text(
          'Today, we operate through book fair stalls rather than a permanent physical shop, and we are thoughtfully laying the groundwork for online book ordering and an eventual permanent bookstore.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 22),
        const Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _MilestoneBadge(
              label: '2022',
              caption: 'Started at Cooch Behar Book Fair',
            ),
            _MilestoneBadge(
              label: '3 Towns',
              caption: 'Cooch Behar, Dinhata & Alipurduar',
            ),
            _MilestoneBadge(
              label: 'Reader-First',
              caption: 'Accessible prices over retail markups',
            ),
          ],
        ),
        if (showFullPageLink) ...[
          const SizedBox(height: 20),
          TextButton.icon(
            onPressed: () => context.go('/story'),
            icon: const Icon(Icons.arrow_forward_rounded, size: 17),
            label: const Text('Read Our Full Story & Vision'),
          ),
        ],
      ],
    );

    return SectionSurface(
      useCreamBackground: true,
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 10, child: imageCard),
                const SizedBox(width: 48),
                Expanded(flex: 12, child: narrative),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                narrative,
                const SizedBox(height: 28),
                imageCard,
              ],
            ),
    );
  }
}

class _MilestoneBadge extends StatelessWidget {
  const _MilestoneBadge({required this.label, required this.caption});

  final String label;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.paperWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: textTheme.titleLarge?.copyWith(
              color: AppColors.deepBurgundy,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: textTheme.bodySmall?.copyWith(fontSize: 12.5),
          ),
        ],
      ),
    ),
    );
  }
}
