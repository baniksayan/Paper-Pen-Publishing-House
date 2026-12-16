import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/book_card.dart';

/// Responsive multi-column grid of [BookCard]s that grows organically with
/// text scaling and adapts cleanly from 1 column on narrow phones to 4 on desktop.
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

        final rows = <List<Book>>[];
        for (var i = 0; i < books.length; i += columns) {
          rows.add(
            books.sublist(i, (i + columns).clamp(0, books.length)),
          );
        }

        return ListenableBuilder(
          listenable: enquiryBag,
          builder: (context, _) {
            return Column(
              children: [
                for (var r = 0; r < rows.length; r++) ...[
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var c = 0; c < columns; c++) ...[
                          if (c < rows[r].length)
                            Expanded(
                              child: BookCard(
                                book: rows[r][c],
                                inEnquiryBag: enquiryBag.contains(rows[r][c].id),
                                onTapDetail: () => onTapBook(rows[r][c]),
                                onEnquireWhatsapp: () =>
                                    onEnquireBook(rows[r][c]),
                                onToggleBag: () =>
                                    enquiryBag.toggleBook(rows[r][c]),
                              ),
                            )
                          else
                            const Expanded(child: SizedBox.shrink()),
                          if (c < columns - 1) const SizedBox(width: spacing),
                        ],
                      ],
                    ),
                  ),
                  if (r < rows.length - 1) const SizedBox(height: spacing),
                ],
              ],
            );
          },
        );
      },
    );
  }
}
