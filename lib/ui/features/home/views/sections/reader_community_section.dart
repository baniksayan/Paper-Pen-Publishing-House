import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/community_models.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';

/// Section 08 — Authentic Reader Community (zero fabricated names, reviews, or ratings).
class ReaderCommunitySection extends StatelessWidget {
  /// Creates a [ReaderCommunitySection].
  const ReaderCommunitySection({
    super.key,
    required this.testimonials,
    required this.highlights,
    required this.siteConfig,
    required this.launcher,
  });

  final List<CommunityTestimonial> testimonials;
  final List<CommunityHighlight> highlights;
  final SiteConfig siteConfig;
  final ExternalLauncherService launcher;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= AppBreakpoints.desktop;

    return SectionSurface(
      useCreamBackground: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'Reader Community',
            title: 'Built Around Readers, Inspired by Stories.',
            subtitle:
                'Paper Pen Publishing House exists because readers in Cooch Behar, Dinhata, and Alipurduar kept returning to our tables, sharing recommendations, and inviting friends.',
          ),
          const SizedBox(height: 28),
          if (isWide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < highlights.length; i++) ...[
                    Expanded(child: _HighlightCard(highlight: highlights[i])),
                    if (i < highlights.length - 1) const SizedBox(width: 18),
                  ],
                ],
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < highlights.length; i++) ...[
                  _HighlightCard(highlight: highlights[i]),
                  if (i < highlights.length - 1) const SizedBox(height: 14),
                ],
              ],
            ),
          const SizedBox(height: 24),
          if (testimonials.isNotEmpty)
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: testimonials
                  .map((t) => _TestimonialCard(testimonial: t))
                  .toList(),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.paperWhite,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderSand),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 20,
                runSpacing: 14,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.photo_library_outlined,
                              size: 18,
                              color: AppColors.deepBurgundy,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Reader Voices & Book Fair Moments',
                                style: textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'We only publish genuine reader reviews and fair photographs shared with permission. Follow our official Instagram (${siteConfig.instagramHandle ?? "@paper_pen_publishing_house"}) for book fair updates, stall moments, and new arrivals.',
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      if (siteConfig.hasConfirmedInstagram)
                        FilledButton(
                          onPressed: () => launcher.openUri(
                            Uri.parse(siteConfig.instagramUrl!),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.camera_alt_outlined, size: 17),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  siteConfig.instagramHandle ??
                                      'Official Instagram',
                                ),
                              ),
                            ],
                          ),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => launcher.openUri(
                          siteConfig.buildWhatsappUri(
                            'Hello Paper Pen Publishing House! I visited your stall and would love to share a reader review or book fair moment.',
                          ),
                        ),
                        icon: const Icon(Icons.rate_review_outlined, size: 17),
                        label: const Text('Share Your Stall Story'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({required this.highlight});

  final CommunityHighlight highlight;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              highlight.subtitle.toUpperCase(),
              style: textTheme.labelMedium?.copyWith(
                color: AppColors.deepBurgundy,
                fontSize: 11,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 8),
            Text(highlight.title, style: textTheme.titleLarge),
            const SizedBox(height: 10),
            Text(highlight.body, style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  const _TestimonialCard({required this.testimonial});

  final CommunityTestimonial testimonial;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '"${testimonial.quote}"',
                style: textTheme.bodyLarge?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                testimonial.readerName,
                style: textTheme.titleMedium,
              ),
              Text(
                [
                  testimonial.city,
                  if (testimonial.fairVisited != null) testimonial.fairVisited!,
                ].join(' • '),
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
