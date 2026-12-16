import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/site_shell.dart';

/// Privacy Policy route (`/privacy`).
class PrivacyPolicyPage extends StatelessWidget {
  /// Creates a [PrivacyPolicyPage].
  const PrivacyPolicyPage({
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
      currentPath: '/privacy',
      siteConfig: siteConfig,
      enquiryBag: enquiryBag,
      launcher: launcher,
      body: SectionSurface(
        useCreamBackground: false,
        verticalPadding: 48,
        child: Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                eyebrow: 'Legal',
                title: 'Privacy Policy',
                headingLevel: 1,
              ),
              const SizedBox(height: 22),
              _LegalBlock(
                heading: '1. Information You Share Directly',
                body:
                    '${siteConfig.brandName} operates an informational and enquiry-based website. We do not process online payments or require customer login accounts on this website right now. When you choose to message us via WhatsApp (${siteConfig.phoneDisplay}) or email (${siteConfig.email}), any details you share (such as your name, town, or requested book title) are used solely to respond to your enquiry.',
                textTheme: textTheme,
              ),
              _LegalBlock(
                heading: '2. Enquiry List Storage',
                body:
                    'Your Enquiry List selections are kept locally in your current browser session solely to help you compose a WhatsApp availability message. We do not sell or share reader information with third-party advertisers.',
                textTheme: textTheme,
              ),
              _LegalBlock(
                heading: '3. Reader Photographs & Reviews',
                body:
                    'We only feature genuine reader quotes or book fair photographs with explicit permission from the individuals involved.',
                textTheme: textTheme,
              ),
              _LegalBlock(
                heading: '4. Contact for Privacy Questions',
                body:
                    'For any questions regarding your privacy, please contact ${siteConfig.founder} at ${siteConfig.email} or ${siteConfig.phoneDisplay}.',
                textTheme: textTheme,
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

/// Terms and Conditions route (`/terms`).
class TermsConditionsPage extends StatelessWidget {
  /// Creates a [TermsConditionsPage].
  const TermsConditionsPage({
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
      currentPath: '/terms',
      siteConfig: siteConfig,
      enquiryBag: enquiryBag,
      launcher: launcher,
      body: SectionSurface(
        useCreamBackground: false,
        verticalPadding: 48,
        child: Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                eyebrow: 'Legal',
                title: 'Terms and Conditions',
                headingLevel: 1,
              ),
              const SizedBox(height: 22),
              _LegalBlock(
                heading: '1. Book Catalogue & Stock Availability',
                body:
                    'Titles displayed on the ${siteConfig.brandName} website reflect examples from our existing and previously handled collection. Listing a book does not guarantee immediate stock unless explicitly confirmed by our team via WhatsApp or at an active book fair stall.',
                textTheme: textTheme,
              ),
              _LegalBlock(
                heading: '2. Pricing, Discounts & Reader Rewards',
                body:
                    'Book discounts — including selected offers reaching up to 60–70% — depend on the specific title, edition, available stock, and active book fair promotion. Free bookmarks, vouchers, and complimentary gifts apply only during active promotions and while supplies last.',
                textTheme: textTheme,
              ),
              _LegalBlock(
                heading: '3. Operating Footprint',
                body:
                    'Paper Pen Publishing House currently operates through temporary book fair stalls in ${siteConfig.operatingRegion} and does not claim to operate a permanent physical shop.',
                textTheme: textTheme,
              ),
              _LegalBlock(
                heading: '4. Supporting Publishing Services',
                body:
                    'Any publishing-related service offered by Paper Pen Publishing House starting at ₹${siteConfig.publishingStartingPriceInr} is subject to applicable terms and conditions confirmed directly at the time of enquiry.',
                textTheme: textTheme,
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _LegalBlock extends StatelessWidget {
  const _LegalBlock({
    required this.heading,
    required this.body,
    required this.textTheme,
  });

  final String heading;
  final String body;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            headingLevel: 2,
            child: Text(heading, style: textTheme.titleLarge),
          ),
          const SizedBox(height: 6),
          Text(body, style: textTheme.bodyLarge),
        ],
      ),
    );
  }
}
