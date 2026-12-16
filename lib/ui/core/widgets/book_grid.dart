import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/book_card.dart';

/// Responsive multi-column grid of [BookCard]s adapting cleanly from
/// 1 column on narrow phones up to 4 columns on wide desktop viewports.
class ResponsiveBookGrid extends StatelessWidget {
  /// Creates a [ResponsiveBookGrid].
  const ResponsiveBookGrid({
    super.key,
    required this.books,
    required this.enquiryBag,
    required this.onTapBook,
    required this.onEnquireBook,
  });

  final List<Book> books;
  final EnquiryBagController enquiryBag;
  final ValueChanged<Book> onTapBook;
  final ValueChanged<Book> onEnquireBook;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final columns = maxW >= 1040
            ? 4
            : maxW >= 740
            ? 3
            : maxW >= 480
            ? 2
            : 1;
        const spacing = 18.0;
        final cardWidth = (maxW - spacing * (columns - 1)) / columns;
        final cardHeight = columns == 1 ? 392.0 : 418.0;
        final aspectRatio = (cardWidth / cardHeight).clamp(0.54, 1.15);

        return ListenableBuilder(
          listenable: enquiryBag,
          builder: (context, _) {
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: books.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: aspectRatio,
              ),
              itemBuilder: (context, index) {
                final book = books[index];
                return BookCard(
                  book: book,
                  inEnquiryBag: enquiryBag.contains(book.id),
                  onTapDetail: () => onTapBook(book),
                  onEnquireWhatsapp: () => onEnquireBook(book),
                  onToggleBag: () => enquiryBag.toggleBook(book),
                );
              },
            );
          },
        );
      },
    );
  }
}
