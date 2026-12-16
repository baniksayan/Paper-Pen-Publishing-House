import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/data/repositories/community_repository.dart';
import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/community_models.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/literary_loading_view.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/site_shell.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/contact_section.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/faq_section.dart';

/// Dedicated `/contact` page combining direct contact, enquiry form & reader FAQs.
class ContactPage extends StatefulWidget {
  /// Creates a [ContactPage].
  const ContactPage({
    super.key,
    required this.communityRepository,
    required this.enquiryBag,
    required this.siteConfig,
    required this.launcher,
  });

  final CommunityRepository communityRepository;
  final EnquiryBagController enquiryBag;
  final SiteConfig siteConfig;
  final ExternalLauncherService launcher;

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  List<FaqItem> _faqs = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final cached = widget.communityRepository.cachedCommunityData;
    if (cached != null) {
      _faqs = cached.faqs;
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    final data = await widget.communityRepository.getCommunityData();
    if (!mounted) return;
    setState(() {
      _faqs = data.faqs;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      currentPath: '/contact',
      siteConfig: widget.siteConfig,
      enquiryBag: widget.enquiryBag,
      launcher: widget.launcher,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ContactSection(
            siteConfig: widget.siteConfig,
            launcher: widget.launcher,
            useCreamBackground: true,
          ),
          if (_loading)
            const LiteraryLoadingView(
              message: 'Loading frequently asked questions...',
              variant: LiteraryLoadingVariant.editorialPage,
            )
          else
            FaqSection(faqs: _faqs, useCreamBackground: false),
        ],
      ),
    );
  }
}
