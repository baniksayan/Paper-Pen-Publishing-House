import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';

import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/book_cover_plate.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';

/// Displays detailed metadata, transparent pricing/availability, and WhatsApp enquiry
/// controls for a single [Book] inside a modal dialog.
Future<void> showBookDetailModal({
  required BuildContext context,
  required Book book,
  required EnquiryBagController enquiryBag,
  required SiteConfig siteConfig,
  required ExternalLauncherService launcher,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: true,
      role: SemanticsRole.dialog,
      label: 'Book details for ${book.title}',
      child: Dialog(
        backgroundColor: AppColors.paperWhite,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: BookDetailContent(
              book: book,
              enquiryBag: enquiryBag,
              siteConfig: siteConfig,
              launcher: launcher,
              onClose: () => Navigator.of(dialogContext).pop(),
              onOpenFullPage: () {
                Navigator.of(dialogContext).pop();
                context.go('/books/${book.id}');
              },
            ),
          ),
        ),
      ),
    ),
  );
}

/// Reusable book detail view shared between the quick modal and `/books/:id` route.
class BookDetailContent extends StatelessWidget {
  /// Creates [BookDetailContent].
  const BookDetailContent({
    super.key,
    required this.book,
    required this.enquiryBag,
    required this.siteConfig,
    required this.launcher,
    this.onClose,
    this.onOpenFullPage,
  });

  final Book book;
  final EnquiryBagController enquiryBag;
  final SiteConfig siteConfig;
  final ExternalLauncherService launcher;
  final VoidCallback? onClose;
  final VoidCallback? onOpenFullPage;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= AppBreakpoints.tablet;

    final cover = SizedBox(
      width: isWide ? 220 : double.infinity,
      child: BookCoverPlate(
        book: book,
        minHeight: isWide ? 290 : 210,
      ),
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final genre in book.genres)
                    Chip(
                      label: Text(genre.label),
                      backgroundColor: AppColors.softCream,
                      side: const BorderSide(color: AppColors.borderSand),
                      visualDensity: VisualDensity.compact,
                    ),
                  Chip(
                    label: Text(book.language),
                    backgroundColor: AppColors.mutedSageSoft,
                    side: BorderSide.none,
                    labelStyle: const TextStyle(color: AppColors.mutedSage),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ),
            if (onClose != null)
              IconButton(
                tooltip: 'Close book details',
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          headingLevel: 2,
          child: Text(
            book.title,
            style: textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          book.author != null
              ? 'By ${book.author}'
              : 'Author / edition details verified upon WhatsApp enquiry',
          style: textTheme.titleMedium?.copyWith(color: AppColors.warmBrown),
        ),
        const SizedBox(height: 16),
        _buildDetailsTable(textTheme),
        if (book.editionNote != null && book.editionNote!.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            book.editionNote!,
            style: textTheme.bodyMedium,
          ),
        ],
        const SizedBox(height: 18),
        ListenableBuilder(
          listenable: enquiryBag,
          builder: (context, _) {
            final inBag = enquiryBag.contains(book.id);
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () => launcher.openUri(
                    siteConfig.buildWhatsappUri(
                      book.buildWhatsappEnquiryMessage(),
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.whatsappGreen,
                  ),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                  label: const Text('Enquire on WhatsApp'),
                ),
                OutlinedButton.icon(
                  onPressed: () => enquiryBag.toggleBook(book),
                  icon: Icon(
                    inBag
                        ? Icons.bookmark_added_rounded
                        : Icons.bookmark_add_outlined,
                    size: 18,
                  ),
                  label: Text(
                    inBag ? 'Saved in Enquiry List' : 'Add to Enquiry List',
                  ),
                ),
                if (onOpenFullPage != null)
                  Semantics(
                    link: true,
                    child: TextButton(
                      onPressed: onOpenFullPage,
                      child: const Text('Open Book Page →'),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          'Online ordering is not yet enabled. WhatsApp enquiries confirm live book fair stock and exact selling prices without guesswork.',
          style: textTheme.bodySmall,
        ),
      ],
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          cover,
          const SizedBox(width: 24),
          Expanded(child: details),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        cover,
        const SizedBox(height: 18),
        details,
      ],
    );
  }

  Widget _buildDetailsTable(TextTheme textTheme) {
    final discount = book.verifiedDiscountPercent;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warmIvory,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSand),
      ),
      child: Column(
        children: [
          _specRow(
            textTheme,
            'Availability',
            book.availabilityStatus.displayLabel,
            highlight: book.isConfirmedAvailable
                ? AppColors.mutedSage
                : AppColors.warmBrown,
          ),
          const Divider(height: 16),
          _specRow(
            textTheme,
            'Original MRP',
            book.originalMrp != null
                ? '₹${book.originalMrp!.toStringAsFixed(0)}'
                : 'Shared upon enquiry (depends on edition)',
          ),
          const Divider(height: 16),
          _specRow(
            textTheme,
            'Selling Price',
            book.sellingPrice != null
                ? '₹${book.sellingPrice!.toStringAsFixed(0)}${discount != null ? ' ($discount% verified discount)' : ''}'
                : 'Fair stall price shared via WhatsApp',
            highlight: book.sellingPrice != null ? AppColors.deepBurgundy : null,
          ),
          const Divider(height: 16),
          _specRow(
            textTheme,
            'ISBN',
            (book.isbn != null && book.isbn!.isNotEmpty)
                ? book.isbn!
                : 'Verified per edition on enquiry',
          ),
        ],
      ),
    );
  }

  Widget _specRow(
    TextTheme textTheme,
    String label,
    String value, {
    Color? highlight,
  }) {
    return Builder(
      builder: (context) {
        final scaled = MediaQuery.textScalerOf(context).scale(1.0) >= 1.45;
        final labelWidget = Text(
          label,
          style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
        );
        final valueWidget = Text(
          value,
          style: textTheme.bodyMedium?.copyWith(
            color: highlight ?? AppColors.charcoal,
            fontWeight: highlight != null ? FontWeight.w600 : FontWeight.w400,
          ),
        );

        return MergeSemantics(
          child: scaled
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    labelWidget,
                    const SizedBox(height: 3),
                    valueWidget,
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 112, child: labelWidget),
                    const SizedBox(width: 12),
                    Expanded(child: valueWidget),
                  ],
                ),
        );
      },
    );
  }
}
