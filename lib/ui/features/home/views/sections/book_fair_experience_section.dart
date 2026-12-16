import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/book_fair_event.dart';
import 'package:paper_pen_publishing_house/domain/models/gallery_photo.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/book_fair_gallery.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/tilt_3d_card.dart';

/// Section 05 — Physical book fair journey, photo gallery & reusable upcoming schedule.
class BookFairExperienceSection extends StatelessWidget {
  /// Creates a [BookFairExperienceSection].
  const BookFairExperienceSection({
    super.key,
    required this.upcomingNotice,
    required this.upcomingEvents,
    required this.historyEvents,
    required this.galleryPhotos,
    required this.siteConfig,
    required this.launcher,
    this.showFullPageLink = true,
    this.showAllGalleryInitially = false,
  });

  final String upcomingNotice;
  final List<BookFairEvent> upcomingEvents;
  final List<BookFairEvent> historyEvents;
  final List<GalleryPhoto> galleryPhotos;
  final SiteConfig siteConfig;
  final ExternalLauncherService launcher;
  final bool showFullPageLink;
  final bool showAllGalleryInitially;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= AppBreakpoints.desktop;

    return SectionSurface(
      useCreamBackground: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Expanded(
                child: SectionHeader(
                  eyebrow: 'Book Fair Experience',
                  title: 'Meet Us Where Stories Come Alive.',
                  subtitle:
                      'Paper Pen Publishing House is built around physical book fairs across North Bengal — warm, lively stalls where readers discover books they love.',
                ),
              ),
              if (showFullPageLink && width >= AppBreakpoints.tablet)
                OutlinedButton.icon(
                  onPressed: () => context.go('/fairs'),
                  icon: const Icon(Icons.event_outlined, size: 17),
                  label: const Text('View Book Fairs Page'),
                ),
            ],
          ),
          const SizedBox(height: 26),
          Tilt3DCard(
            maxTiltRadians: 0.03,
            hoverScale: 1.008,
            borderRadius: 18,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.paperWhite,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderSand),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: isWide ? 21 / 9 : 16 / 9,
                  child: Image.asset(
                    'assets/images/book_fair_stall_atmosphere.jpg',
                    fit: BoxFit.cover,
                    semanticLabel:
                        'Readers browsing neatly arranged paperbacks under warm evening lights at a North Bengal book fair stall',
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 26),
          _buildUpcomingSchedulePanel(textTheme),
          const SizedBox(height: 26),
          Semantics(
            header: true,
            headingLevel: 3,
            child: Text(
              'Our North Bengal Book Fair Footprint',
              style: textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 14),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < historyEvents.length; i++) ...[
                  Expanded(
                    child: BookFairEventCard(event: historyEvents[i]),
                  ),
                  if (i < historyEvents.length - 1) const SizedBox(width: 18),
                ],
              ],
            )
          else
            Column(
              children: [
                for (var i = 0; i < historyEvents.length; i++) ...[
                  BookFairEventCard(event: historyEvents[i]),
                  if (i < historyEvents.length - 1) const SizedBox(height: 14),
                ],
              ],
            ),
          if (galleryPhotos.isNotEmpty) ...[
            const SizedBox(height: 36),
            BookFairGalleryGrid(
              photos: galleryPhotos,
              initialPreviewCount: 8,
              showAllInitially: showAllGalleryInitially,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUpcomingSchedulePanel(TextTheme textTheme) {
    if (upcomingEvents.isNotEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            headingLevel: 3,
            child: Text(
              'Confirmed Upcoming Book Fairs',
              style: textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 12),
          for (final event in upcomingEvents) ...[
            BookFairEventCard(event: event),
            const SizedBox(height: 12),
          ],
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.softCream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSand),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 14,
        spacing: 20,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: AppColors.deepBurgundy,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Upcoming Book Fair Schedule',
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.deepBurgundy,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  upcomingNotice.isNotEmpty
                      ? upcomingNotice
                      : 'Confirmed upcoming dates and stall locations will be listed here once finalized.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.charcoal,
                  ),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: () => launcher.openUri(
              siteConfig.buildWhatsappUri(
                'Hello Paper Pen Publishing House! Please let me know when your next book fair stall in North Bengal is confirmed.',
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.whatsappGreen,
            ),
            icon: const Icon(Icons.notifications_active_outlined, size: 17),
            label: const Text('Ask Next Stall Dates'),
          ),
        ],
      ),
    );
  }
}

/// Reusable event card supporting both past footprint milestones and confirmed upcoming fairs.
class BookFairEventCard extends StatelessWidget {
  /// Creates a [BookFairEventCard].
  const BookFairEventCard({super.key, required this.event});

  final BookFairEvent event;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isUpcoming = event.status == BookFairStatus.confirmedUpcoming;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 6,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isUpcoming
                        ? AppColors.mutedSageSoft
                        : AppColors.mutedRoseSoft,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    event.sinceLabel ?? event.status.label,
                    style: textTheme.labelMedium?.copyWith(
                      color: isUpcoming
                          ? AppColors.mutedSage
                          : AppColors.deepBurgundy,
                      fontSize: 11,
                    ),
                  ),
                ),
                Text(
                  event.city,
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.warmBrown,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(event.name, style: textTheme.titleLarge),
            if (event.dateRange != null || event.stallLocation != null) ...[
              const SizedBox(height: 6),
              Text(
                [
                  if (event.dateRange != null) event.dateRange!,
                  if (event.stallLocation != null) event.stallLocation!,
                ].join('  •  '),
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.deepBurgundy,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(event.summary, style: textTheme.bodyMedium),
            if (event.highlights.isNotEmpty) ...[
              const SizedBox(height: 12),
              for (final point in event.highlights)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: ExcludeSemantics(
                          child: Icon(
                            Icons.circle,
                            size: 5,
                            color: AppColors.deepBurgundy,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          point,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.charcoal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
