import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/site_shell.dart';

/// Dedicated `/publishing` secondary page for independent author stall support
/// and publishing-related service starting at ₹499 (subject to T&C).
class PublishingPage extends StatelessWidget {
  /// Creates a [PublishingPage].
  const PublishingPage({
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
      currentPath: '/publishing',
      siteConfig: siteConfig,
      enquiryBag: enquiryBag,
      launcher: launcher,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionSurface(
            useCreamBackground: true,
            verticalPadding: 48,
            child: SectionHeader(
              eyebrow: 'Supporting Initiative',
              title: 'Support for Independent Authors.',
              headingLevel: 1,
              subtitle:
                  'While Paper Pen Publishing House focuses primarily on making affordable books accessible to readers at book fairs, we also support independent authors.',
            ),
          ),
          SectionSurface(
            useCreamBackground: false,
            verticalPadding: 48,
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          headingLevel: 2,
                          child: Text(
                            '1. Book Fair Stall Display Support',
                            style: textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Independent authors who already have their own published copies can reach out or visit our stall to discuss making their books available to readers across our North Bengal book fair stalls.',
                          style: textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          headingLevel: 2,
                          child: Text(
                            '2. Publishing-Related Service Starting at ₹${siteConfig.publishingStartingPriceInr}',
                            style: textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Paper Pen Publishing House offers a publishing-related service starting at ₹${siteConfig.publishingStartingPriceInr}, subject to applicable terms and conditions. Specific details, scope, and eligibility are discussed directly during enquiry without fixed blanket claims.',
                          style: textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            FilledButton.icon(
                              onPressed: () => launcher.openUri(
                                siteConfig.buildWhatsappUri(
                                  'Hello Paper Pen Publishing House! I am an independent author and would like to enquire about stall support or publishing-related services.',
                                ),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.whatsappGreen,
                              ),
                              icon: const Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 18,
                              ),
                              label: const Text('Enquire via WhatsApp'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => launcher.openUri(
                                siteConfig.buildEmailUri(
                                  subject:
                                      'Independent Author Enquiry — Paper Pen Publishing House',
                                ),
                              ),
                              icon: const Icon(
                                Icons.mail_outline_rounded,
                                size: 18,
                              ),
                              label: Text('Email ${siteConfig.email}'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
