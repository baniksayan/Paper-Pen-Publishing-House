import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/tilt_3d_card.dart';

/// Section 02 — Our Story since 2022 & Founder Sayan Banik (Software Engineer & Author).
class OurStorySection extends StatelessWidget {
  /// Creates an [OurStorySection].
  const OurStorySection({
    super.key,
    required this.siteConfig,
    required this.launcher,
    this.showFullPageLink = true,
  });

  final SiteConfig siteConfig;
  final ExternalLauncherService launcher;
  final bool showFullPageLink;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= AppBreakpoints.desktop;

    final imageCard = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tilt3DCard(
          maxTiltRadians: 0.04,
          hoverScale: 1.01,
          borderRadius: 16,
          child: Container(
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
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.paperWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderSand),
          ),
          child: Text(
            '"For the love of stories, knowledge and every reader — bringing books closer to the people who love them across North Bengal."',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.warmBrown,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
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
          'Paper Pen Publishing House began its journey at the Cooch Behar Book Fair in ${siteConfig.establishedYear}, founded by ${siteConfig.founder} and co-founded by ${siteConfig.coFounder} with a heartfelt conviction: people who genuinely love reading should never be priced out by steep retail MRPs.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: 14),
        Text(
          'What started as a welcoming book fair stall soon grew through word of mouth and returning readers. Encouraged by North Bengal\'s reading community, we brought our shelves to Dinhata Book Fair and expanded into Alipurduar Book Fair — meeting students, families, and lifelong book lovers face to face.',
          style: textTheme.bodyLarge?.copyWith(color: AppColors.charcoalMuted),
        ),
        const SizedBox(height: 16),
        // Founder's Story Spotlight Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.paperWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderSand),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.mutedRoseSoft,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'FOUNDER\'S NOTE',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.deepBurgundy,
                        fontSize: 10.5,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  Text(
                    '${siteConfig.founder} • ${siteConfig.founderRole}',
                    style: textTheme.labelLarge?.copyWith(
                      color: AppColors.warmBrown,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                siteConfig.founderStory,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.charcoal,
                ),
              ),
              if (siteConfig.hasConfirmedFounderInstagram) ...[
                const SizedBox(height: 10),
                Semantics(
                  link: true,
                  child: TextButton(
                    onPressed: () => launcher.openUri(
                      Uri.parse(siteConfig.founderInstagramUrl!),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.camera_alt_outlined, size: 17),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Founder Instagram (${siteConfig.founderInstagramHandle ?? "@sayanbanikauthor"})',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            const badges = [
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
            ];
            if (constraints.maxWidth >= 500) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: badges[0]),
                    const SizedBox(width: 10),
                    Expanded(child: badges[1]),
                    const SizedBox(width: 10),
                    Expanded(child: badges[2]),
                  ],
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                badges[0],
                const SizedBox(height: 10),
                badges[1],
                const SizedBox(height: 10),
                badges[2],
              ],
            );
          },
        ),
        if (showFullPageLink) ...[
          const SizedBox(height: 18),
          Semantics(
            link: true,
            child: TextButton.icon(
              onPressed: () => context.go('/story'),
              icon: const Icon(Icons.arrow_forward_rounded, size: 17),
              label: const Text('Read Our Full Story & Vision'),
            ),
          ),
        ],
      ],
    );

    return SectionSurface(
      useCreamBackground: true,
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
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
