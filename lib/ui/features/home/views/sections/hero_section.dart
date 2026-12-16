import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/tilt_3d_card.dart';

/// Section 01 — Editorial Homepage Hero with interactive 3D studio showcase.
class HeroSection extends StatelessWidget {
  /// Creates a [HeroSection].
  const HeroSection({
    super.key,
    required this.siteConfig,
    required this.onExploreBooks,
    required this.onDiscoverFairs,
  });

  final SiteConfig siteConfig;
  final VoidCallback onExploreBooks;
  final VoidCallback onDiscoverFairs;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= AppBreakpoints.desktop;
    final isTablet = width >= AppBreakpoints.tablet;

    final copyColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.softCream,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderSand),
          ),
          child: Text(
            width < 420
                ? '${siteConfig.brandName}  •  Est. ${siteConfig.establishedYear}'
                : '${siteConfig.brandName}  •  North Bengal  •  Est. ${siteConfig.establishedYear}',
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.deepBurgundy,
              fontSize: 12,
              letterSpacing: 0.3,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Semantics(
          header: true,
          headingLevel: 1,
          child: Text(
            'Good Books Shouldn\'t Be a Luxury.',
            style: (isDesktop
                    ? textTheme.displayLarge
                    : isTablet
                    ? textTheme.displayMedium
                    : textTheme.headlineLarge)
                ?.copyWith(color: AppColors.charcoal),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'A World of Books. A Place for Every Reader.',
          style: textTheme.titleLarge?.copyWith(
            color: AppColors.deepBurgundy,
            fontStyle: FontStyle.italic,
            fontSize: isDesktop ? 22 : 19,
          ),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Text(
            'From bestselling novels and timeless literature to self-help, psychology and Bengali books, discover a world of stories and knowledge at prices that bring reading closer to everyone.',
            style: textTheme.bodyLarge?.copyWith(
              color: AppColors.charcoalMuted,
              fontSize: isDesktop ? 16.5 : 15.5,
            ),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: onExploreBooks,
              icon: const Icon(Icons.auto_stories_outlined, size: 18),
              label: const Text('Explore Books'),
            ),
            OutlinedButton.icon(
              onPressed: onDiscoverFairs,
              icon: const Icon(Icons.storefront_outlined, size: 18),
              label: const Text('Discover Our Book Fairs'),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Wrap(
          spacing: 20,
          runSpacing: 10,
          children: [
            _TrustNote(
              icon: Icons.location_on_outlined,
              label: 'Cooch Behar • Dinhata • Alipurduar',
            ),
            _TrustNote(
              icon: Icons.verified_outlined,
              label: 'Transparent MRP & Fair Prices',
            ),
            _TrustNote(
              icon: Icons.chat_bubble_outline_rounded,
              label: 'WhatsApp Availability Check',
            ),
          ],
        ),
      ],
    );

    final visualColumn = _Hero3DShowcaseCard();

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.warmIvory,
        border: Border(
          bottom: BorderSide(color: AppColors.borderSand, width: 0.75),
        ),
      ),
      padding: EdgeInsets.symmetric(vertical: isDesktop ? 76 : 44),
      child: ResponsiveContainer(
        child: isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 11, child: copyColumn),
                  const SizedBox(width: 48),
                  Expanded(flex: 10, child: visualColumn),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  copyColumn,
                  const SizedBox(height: 32),
                  visualColumn,
                ],
              ),
      ),
    );
  }
}

class _Hero3DShowcaseCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Tilt3DCard(
      maxTiltRadians: 0.055,
      hoverScale: 1.018,
      borderRadius: 20,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.paperWhite,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderSand),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.asset(
                  'assets/images/hero_3d_books_showcase.jpg',
                  fit: BoxFit.cover,
                  semanticLabel:
                      '3D studio render of three floating linen hardcover books in deep burgundy, ivory, and sage beside a brass fountain pen',
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  const ExcludeSemantics(
                    child: Icon(
                      Icons.auto_awesome_outlined,
                      size: 16,
                      color: AppColors.deepBurgundy,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'A book is not a luxury. It\'s a world waiting to be discovered.',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.warmBrown,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrustNote extends StatelessWidget {
  const _TrustNote({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Icon(icon, size: 15, color: AppColors.deepBurgundy),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.charcoalMuted,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ],
    );
  }
}
