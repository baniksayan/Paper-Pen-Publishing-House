import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/domain/models/community_models.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';

/// Section 09 — Honest Frequently Asked Questions accordion with balanced
/// two-column desktop layout.
class FaqSection extends StatelessWidget {
  /// Creates a [FaqSection].
  const FaqSection({
    super.key,
    required this.faqs,
    this.useCreamBackground = false,
  });

  final List<FaqItem> faqs;
  final bool useCreamBackground;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= AppBreakpoints.desktop;

    final introColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          eyebrow: 'Frequently Asked Questions',
          title: 'Clear Answers for Every Reader.',
          subtitle:
              'Everything you might wonder about our stalls, fair discounts, Bengali books, online ordering plans, and availability checks.',
        ),
        const SizedBox(height: 20),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: useCreamBackground
                ? AppColors.paperWhite
                : AppColors.softCream,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderSand),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Honest Policies First',
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.deepBurgundy,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'We keep our promises straightforward: real stall availability confirmed directly, clear original MRP vs. fair price, and no permanent storefront claimed until one opens.',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.charcoalMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final accordionList = Column(
      children: [
        for (var i = 0; i < faqs.length; i++) ...[
          Card(
            child: Theme(
              data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent,
              ),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 6,
                ),
                childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                iconColor: AppColors.deepBurgundy,
                collapsedIconColor: AppColors.warmBrown,
                title: Text(
                  faqs[i].question,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 15.5,
                    color: AppColors.charcoal,
                  ),
                ),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      faqs[i].answer,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (i < faqs.length - 1) const SizedBox(height: 10),
        ],
      ],
    );

    return SectionSurface(
      useCreamBackground: useCreamBackground,
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: introColumn),
                const SizedBox(width: 40),
                Expanded(flex: 7, child: accordionList),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                introColumn,
                const SizedBox(height: 24),
                accordionList,
              ],
            ),
    );
  }
}
