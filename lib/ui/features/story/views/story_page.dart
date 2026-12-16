import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/site_shell.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/our_story_section.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/reader_rewards_section.dart';

/// Dedicated `/story` page sharing Paper Pen Publishing House's origin, founders & reader vision.
class StoryPage extends StatelessWidget {
  /// Creates a [StoryPage].
  const StoryPage({
    super.key,
    required this.enquiryBag,
    required this.siteConfig,
    required this.launcher,
  });

  final EnquiryBagController enquiryBag;
  final SiteConfig siteConfig;
  final ExternalLauncherService launcher;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SiteShell(
      currentPath: '/story',
      siteConfig: siteConfig,
      enquiryBag: enquiryBag,
      launcher: launcher,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OurStorySection(
            siteConfig: siteConfig,
            launcher: launcher,
            showFullPageLink: false,
          ),
          SectionSurface(
            useCreamBackground: false,
            verticalPadding: 52,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  eyebrow: 'Founders & Purpose',
                  title: 'Bringing Books Closer to the People Who Love Them.',
                  subtitle:
                      'Started by Sayan Banik (Founder) and Rahul Kumar Routh (Co-Founder) in 2022, our mission remains simple: good books belong in readers\' hands, not behind prohibitive price tags.',
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _IdentityFactCard(
                      label: 'Official Brand',
                      value: siteConfig.brandName,
                    ),
                    _IdentityFactCard(
                      label: 'Founder & Author',
                      value: '${siteConfig.founder} (${siteConfig.founderRole})',
                    ),
                    _IdentityFactCard(
                      label: 'Co-Founder',
                      value: siteConfig.coFounder,
                    ),
                    _IdentityFactCard(
                      label: 'Book Fair Journey',
                      value: 'Since ${siteConfig.establishedYear} in North Bengal',
                    ),
                    const _IdentityFactCard(
                      label: 'Operating Model',
                      value: 'Book Fair Stalls • Future Online Storefront',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Note: We currently do not operate a permanent physical shop. Every step toward online ordering and a future bookstore is guided by our North Bengal reader community.',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.warmBrown,
                  ),
                ),
              ],
            ),
          ),
          const ReaderRewardsSection(),
        ],
      ),
    );
  }
}

class _IdentityFactCard extends StatelessWidget {
  const _IdentityFactCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 220, maxWidth: 290),
      child: MergeSemantics(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.deepBurgundy,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 6),
                Text(value, style: textTheme.titleMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
