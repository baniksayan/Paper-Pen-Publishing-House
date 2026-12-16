import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/data/repositories/events_repository.dart';
import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/site_shell.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/book_fair_experience_section.dart';

/// Dedicated `/fairs` page highlighting North Bengal book fair stalls & upcoming dates.
class FairsPage extends StatefulWidget {
  /// Creates a [FairsPage].
  const FairsPage({
    super.key,
    required this.bookFairRepository,
    required this.enquiryBag,
    required this.siteConfig,
    required this.launcher,
  });

  final BookFairRepository bookFairRepository;
  final EnquiryBagController enquiryBag;
  final SiteConfig siteConfig;
  final ExternalLauncherService launcher;

  @override
  State<FairsPage> createState() => _FairsPageState();
}

class _FairsPageState extends State<FairsPage> {
  BookFairScheduleSnapshot? _snapshot;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await widget.bookFairRepository.getSchedule();
    if (!mounted) return;
    setState(() => _snapshot = data);
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    return SiteShell(
      currentPath: '/fairs',
      siteConfig: widget.siteConfig,
      enquiryBag: widget.enquiryBag,
      launcher: widget.launcher,
      body: snapshot == null
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 120),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.deepBurgundy,
                  semanticsLabel: 'Loading book fair schedule',
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BookFairExperienceSection(
                  upcomingNotice: snapshot.upcomingNotice,
                  upcomingEvents: snapshot.upcomingEvents,
                  historyEvents: snapshot.historyEvents,
                  siteConfig: widget.siteConfig,
                  launcher: widget.launcher,
                  showFullPageLink: false,
                ),
                SectionSurface(
                  useCreamBackground: true,
                  verticalPadding: 48,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        eyebrow: 'Looking Ahead',
                        title: 'Expanding Across North Bengal — One Fair at a Time.',
                        subtitle:
                            'We operate through temporary book fair stalls today, with online book-selling facilities and an eventual permanent bookstore planned as the next milestones.',
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: () => widget.launcher.openUri(
                          widget.siteConfig.buildWhatsappUri(
                            'Hello Paper Pen Publishing House! We would love to know about or invite your stall to an upcoming book fair.',
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.whatsappGreen,
                        ),
                        icon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 18,
                        ),
                        label: const Text('Connect About Book Fairs'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
