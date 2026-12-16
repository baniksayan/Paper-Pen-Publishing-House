import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/book_detail_sheet.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/book_grid.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';
import 'package:paper_pen_publishing_house/ui/features/home/view_models/home_view_model.dart';

/// Section 07 — Dynamic curated shelves (New Arrivals, Bestsellers, Bengali Editions, etc.).
class BookCollectionsSection extends StatelessWidget {
  /// Creates a [BookCollectionsSection].
  const BookCollectionsSection({
    super.key,
    required this.viewModel,
    required this.enquiryBag,
    required this.siteConfig,
    required this.launcher,
  });

  final HomeViewModel viewModel;
  final EnquiryBagController enquiryBag;
  final SiteConfig siteConfig;
  final ExternalLauncherService launcher;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SectionSurface(
      useCreamBackground: false,
      child: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final activeTag = viewModel.activeCollectionTag;
          final books = viewModel.activeCollectionBooks;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                eyebrow: 'Curated Collections',
                title: 'Shelves Arranged Around What Readers Love.',
                subtitle:
                    'Switch between curated reading lists — backed by manageable catalog data that updates cleanly as new editions and verified fair offers go live.',
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: BookCollectionTag.values.map((tag) {
                  final selected = tag == activeTag;
                  return ChoiceChip(
                    label: Text(tag.label),
                    selected: selected,
                    onSelected: (_) => viewModel.selectCollectionTag(tag),
                    selectedColor: AppColors.deepBurgundy,
                    checkmarkColor: AppColors.paperWhite,
                    backgroundColor: AppColors.softCream,
                    side: BorderSide(
                      color: selected
                          ? AppColors.deepBurgundy
                          : AppColors.borderSand,
                    ),
                    labelStyle: TextStyle(
                      color: selected
                          ? AppColors.paperWhite
                          : AppColors.charcoal,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 22),
              if (books.isEmpty)
                _buildEmptyShelfState(activeTag, textTheme)
              else
                ResponsiveBookGrid(
                  books: books.take(4).toList(growable: false),
                  enquiryBag: enquiryBag,
                  onTapBook: (book) => showBookDetailModal(
                    context: context,
                    book: book,
                    enquiryBag: enquiryBag,
                    siteConfig: siteConfig,
                    launcher: launcher,
                  ),
                  onEnquireBook: (book) => launcher.openUri(
                    siteConfig.buildWhatsappUri(
                      book.buildWhatsappEnquiryMessage(),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyShelfState(
    BookCollectionTag tag,
    TextTheme textTheme,
  ) {
    final isDiscountShelf = tag == BookCollectionTag.specialDiscounted;
    final title = isDiscountShelf
        ? 'Verified Special Discounts Listed Per Active Fair'
        : 'Fresh Arrivals Updated Before Each Fair';
    final description = isDiscountShelf
        ? 'Selected books carry verified discounts of up to 60–70% depending on title, edition, and active fair stock. Rather than showing unverified placeholder markdowns, confirmed discounted copies appear here as stock is verified.'
        : 'Newly unpacked stall titles are added here as fresh shipments arrive for upcoming North Bengal book fairs. Message us on WhatsApp if you would like to know what arrived most recently.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.softCream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSand),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 20,
        runSpacing: 14,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(description, style: textTheme.bodyMedium),
              ],
            ),
          ),
          FilledButton.icon(
            onPressed: () => launcher.openUri(
              siteConfig.buildWhatsappUri(
                'Hello Paper Pen Publishing House! Could you share details about ${tag.label.toLowerCase()} currently available?',
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.whatsappGreen,
            ),
            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
            label: Text('Ask About ${tag.label}'),
          ),
        ],
      ),
    );
  }
}
