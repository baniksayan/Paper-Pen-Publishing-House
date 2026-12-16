import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';

/// Section 06 — Reader Rewards & thoughtful extras beyond purchasing a book.
class ReaderRewardsSection extends StatelessWidget {
  /// Creates a [ReaderRewardsSection].
  const ReaderRewardsSection({super.key});

  static const List<_RewardPerk> _perks = [
    _RewardPerk(
      icon: Icons.bookmark_border_rounded,
      title: 'Free Bookmarks with Purchases',
      description:
          'Thoughtful bookmarks tucked into your reads during active fairs and reader campaigns.',
    ),
    _RewardPerk(
      icon: Icons.auto_awesome_outlined,
      title: 'Specially Designed Literary Bookmarks',
      description:
          'Collectible literary designs crafted for readers who treasure the tactile joy of paper books.',
    ),
    _RewardPerk(
      icon: Icons.confirmation_number_outlined,
      title: 'Exclusive Discount Vouchers',
      description:
          'Event vouchers for returning stall visitors and special fair weekend promotions.',
    ),
    _RewardPerk(
      icon: Icons.sell_outlined,
      title: 'Special Book Fair Discounts',
      description:
          'Fair-exclusive markdowns announced at our Cooch Behar, Dinhata, and Alipurduar stalls.',
    ),
    _RewardPerk(
      icon: Icons.card_giftcard_outlined,
      title: 'Occasional Complimentary Books',
      description:
          'Surprise bonus titles shared during selected book fair events and milestone celebrations.',
    ),
    _RewardPerk(
      icon: Icons.loyalty_outlined,
      title: 'Literary Keepsakes & Reader Surprises',
      description:
          'Small curated extras added from time to time to make every book fair visit memorable.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= AppBreakpoints.desktop;

    final photoCard = Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.paperWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Image.asset(
                'assets/images/reader_rewards_bookmarks.jpg',
                fit: BoxFit.cover,
                semanticLabel:
                    'Artisanal cream literary bookmarks with burgundy botanical ink resting on an open book beside a fountain pen',
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              'Note: Specific gifts, bookmarks, and vouchers apply when active during selected events and offers.',
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.warmBrown,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );

    final perksGrid = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          eyebrow: 'Reader Rewards',
          title: 'Every Book Deserves a Little Something Extra.',
          subtitle:
              'Visiting a book stall should feel warm and memorable — not just transactional. Here is how we delight readers during selected fairs and active offers.',
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 520;
            const gap = 14.0;
            final cardW = twoCol
                ? (constraints.maxWidth - gap) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: _perks
                  .map(
                    (perk) => SizedBox(
                      width: cardW,
                      child: MergeSemantics(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.paperWhite,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderSand),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ExcludeSemantics(
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.mutedRoseSoft,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    perk.icon,
                                    size: 19,
                                    color: AppColors.deepBurgundy,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      perk.title,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      perk.description,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );

    return SectionSurface(
      useCreamBackground: true,
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 12, child: perksGrid),
                const SizedBox(width: 40),
                Expanded(flex: 9, child: photoCard),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                perksGrid,
                const SizedBox(height: 28),
                photoCard,
              ],
            ),
    );
  }
}

class _RewardPerk {
  const _RewardPerk({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}
