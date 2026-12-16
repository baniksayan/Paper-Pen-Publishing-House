import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';

/// Section 04 — Transparent affordability philosophy & up to 60–70% selected offers.
class AffordableReadingSection extends StatelessWidget {
  /// Creates an [AffordableReadingSection].
  const AffordableReadingSection({
    super.key,
    required this.siteConfig,
    required this.launcher,
  });

  final SiteConfig siteConfig;
  final ExternalLauncherService launcher;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= AppBreakpoints.desktop;

    final cards = [
      const _OfferPhilosophyCard(
        badge: 'SELECTED TITLES',
        title: 'Up to 60–70% Off at Book Fairs',
        body:
            'Depending on the title, edition, available stock, and active fair promotion, selected books carry deep discounts of up to 60–70% off printed MRP.',
        note: 'Not every book carries a 60–70% discount — savings vary honestly by title.',
        accentColor: AppColors.deepBurgundy,
      ),
      const _OfferPhilosophyCard(
        badge: 'ZERO GUESSWORK',
        title: 'Original MRP vs. Fair Price',
        body:
            'Every confirmed copy shows its printed original MRP alongside the actual selling price, so readers always see verified savings clearly.',
        note: 'We never inflate MRPs or display unverified percentage badges.',
        accentColor: AppColors.warmBrown,
      ),
      const _OfferPhilosophyCard(
        badge: 'FAIR EXCLUSIVES',
        title: 'Seasonal Offers & Event Vouchers',
        body:
            'Special book fair promotions, limited-period vouchers, and reader rewards are shared during active fairs and seasonal announcements.',
        note: 'Message us on WhatsApp to know active offers before visiting.',
        accentColor: AppColors.mutedSage,
      ),
    ];

    return SectionSurface(
      useCreamBackground: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: SectionHeader(
                  eyebrow: 'Affordable Reading',
                  title: 'Read More. Spend Less.',
                  subtitle:
                      'Reading should never feel reserved only for those who can afford full retail prices. We keep pricing fair, human, and completely transparent.',
                ),
              ),
              if (width >= AppBreakpoints.tablet)
                FilledButton.icon(
                  onPressed: () => launcher.openUri(
                    siteConfig.buildWhatsappUri(
                      'Hello Paper Pen Publishing House! Could you share which books currently have book fair discounts?',
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.whatsappGreen,
                  ),
                  icon: const Icon(Icons.local_offer_outlined, size: 17),
                  label: const Text('Ask About Active Offers'),
                ),
            ],
          ),
          const SizedBox(height: 28),
          if (isWide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    Expanded(child: cards[i]),
                    if (i < cards.length - 1) const SizedBox(width: 20),
                  ],
                ],
              ),
            )
          else
            Column(
              children: [
                for (var i = 0; i < cards.length; i++) ...[
                  cards[i],
                  if (i < cards.length - 1) const SizedBox(height: 16),
                ],
              ],
            ),
          if (width < AppBreakpoints.tablet) ...[
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => launcher.openUri(
                  siteConfig.buildWhatsappUri(
                    'Hello Paper Pen Publishing House! Could you share which books currently have book fair discounts?',
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.whatsappGreen,
                ),
                icon: const Icon(Icons.local_offer_outlined, size: 17),
                label: const Text('Ask About Active Offers'),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.paperWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderSand),
            ),
            child: Text(
              '"More stories. More knowledge. More affordable reading." — Discounts vary by book, edition, and fair stock; confirmed prices are shared transparently before purchase.',
              style: textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: AppColors.warmBrown,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OfferPhilosophyCard extends StatelessWidget {
  const _OfferPhilosophyCard({
    required this.badge,
    required this.title,
    required this.body,
    required this.note,
    required this.accentColor,
  });

  final String badge;
  final String title;
  final String body;
  final String note;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                badge,
                style: textTheme.labelMedium?.copyWith(
                  color: accentColor,
                  fontSize: 11,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Text(
              body,
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warmIvory,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                note,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.charcoal,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
