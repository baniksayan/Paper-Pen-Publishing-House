import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/book_cover_plate.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/tilt_3d_card.dart';

/// Editorial book card displaying verified pricing/stock transparently and
/// keeping detail preview & action buttons as non-nested accessible siblings.
class BookCard extends StatelessWidget {
  /// Creates a [BookCard].
  const BookCard({
    super.key,
    required this.book,
    required this.inEnquiryBag,
    required this.onTapDetail,
    required this.onEnquireWhatsapp,
    required this.onToggleBag,
  });

  final Book book;
  final bool inEnquiryBag;
  final VoidCallback onTapDetail;
  final VoidCallback onEnquireWhatsapp;
  final VoidCallback onToggleBag;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final discount = book.verifiedDiscountPercent;

    return Tilt3DCard(
      maxTiltRadians: 0.04,
      hoverScale: 1.012,
      borderRadius: 14,
      child: Card(
        clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Semantics(
              button: true,
              label: 'View details for ${book.title}',
              child: InkWell(
                onTap: onTapDetail,
                borderRadius: BorderRadius.circular(10),
                hoverColor: AppColors.softCream.withValues(alpha: 0.45),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        BookCoverPlate(
                          book: book,
                          minHeight: 152,
                          decorativeOnly: true,
                        ),
                        if (discount != null)
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.deepBurgundy,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '$discount% OFF',
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.paperWhite,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _MetaPill(
                          label: book.primaryGenre.label,
                          background: AppColors.softCream,
                          textColor: AppColors.warmBrown,
                        ),
                        _MetaPill(
                          label: book.language,
                          background: AppColors.mutedSageSoft,
                          textColor: AppColors.mutedSage,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        height: 1.24,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author ?? 'Edition-specific • Ask via WhatsApp',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.charcoalMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildPricingAndStockBlock(textTheme),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    button: true,
                    excludeSemantics: true,
                    label: 'Enquire about ${book.title} on WhatsApp',
                    child: FilledButton.icon(
                      onPressed: onEnquireWhatsapp,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.whatsappGreen,
                        foregroundColor: AppColors.paperWhite,
                        minimumSize: const Size(0, 46),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 11,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 15,
                      ),
                      label: const Text('Enquire'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  toggled: inEnquiryBag,
                  excludeSemantics: true,
                  label: inEnquiryBag
                      ? 'Remove ${book.title} from Enquiry List'
                      : 'Save ${book.title} to Enquiry List',
                  child: Tooltip(
                    message: inEnquiryBag
                        ? 'Remove from Enquiry List'
                        : 'Save to Enquiry List',
                    child: OutlinedButton(
                      onPressed: onToggleBag,
                      style: OutlinedButton.styleFrom(
                        backgroundColor: inEnquiryBag
                            ? AppColors.mutedRoseSoft
                            : Colors.transparent,
                        foregroundColor: AppColors.deepBurgundy,
                        side: BorderSide(
                          color: inEnquiryBag
                              ? AppColors.deepBurgundy
                              : AppColors.borderInteractive,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 11,
                        ),
                        minimumSize: const Size(48, 46),
                      ),
                      child: Icon(
                        inEnquiryBag
                            ? Icons.bookmark_added_rounded
                            : Icons.bookmark_add_outlined,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildPricingAndStockBlock(TextTheme textTheme) {
    final mrp = book.originalMrp;
    final price = book.sellingPrice;

    return MergeSemantics(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.warmIvory,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.borderSand),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (book.hasVerifiedPricing)
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '₹${price!.toStringAsFixed(0)}',
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.deepBurgundy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Semantics(
                    label: 'Original MRP ₹${mrp!.toStringAsFixed(0)}',
                    excludeSemantics: true,
                    child: Text(
                      'MRP ₹${mrp.toStringAsFixed(0)}',
                      style: textTheme.bodySmall?.copyWith(
                        decoration: TextDecoration.lineThrough,
                        color: AppColors.charcoalMuted,
                      ),
                    ),
                  ),
                ],
              )
            else
              Text(
                'Fair Price on Enquiry',
                style: textTheme.labelLarge?.copyWith(
                  fontSize: 12.5,
                  color: AppColors.charcoal,
                ),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                ExcludeSemantics(
                  child: Icon(
                    book.isConfirmedAvailable
                        ? Icons.check_circle_outline_rounded
                        : Icons.schedule_rounded,
                    size: 14,
                    color: book.isConfirmedAvailable
                        ? AppColors.mutedSage
                        : AppColors.warmBrown,
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    book.availabilityStatus.displayLabel,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: book.isConfirmedAvailable
                          ? AppColors.mutedSage
                          : AppColors.warmBrown,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.label,
    required this.background,
    required this.textColor,
  });

  final String label;
  final Color background;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
