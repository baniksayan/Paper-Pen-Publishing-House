import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:paper_pen_publishing_house/data/repositories/catalog_repository.dart';
import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/book_detail_sheet.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/literary_loading_view.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/site_shell.dart';

/// Dedicated `/books/:id` detail route for future-ready book catalogue pages.
class BookDetailPage extends StatefulWidget {
  /// Creates a [BookDetailPage].
  const BookDetailPage({
    super.key,
    required this.bookId,
    required this.catalogRepository,
    required this.enquiryBag,
    required this.siteConfig,
    required this.launcher,
  });

  final String bookId;
  final BookCatalogRepository catalogRepository;
  final EnquiryBagController enquiryBag;
  final SiteConfig siteConfig;
  final ExternalLauncherService launcher;

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  Book? _book;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final cached = widget.catalogRepository.findCachedById(widget.bookId);
    if (cached != null) {
      _book = cached;
      _loading = false;
    } else {
      _loadBook();
    }
  }

  Future<void> _loadBook() async {
    final found = await widget.catalogRepository.findById(widget.bookId);
    if (!mounted) return;
    setState(() {
      _book = found;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      currentPath: '/books/${widget.bookId}',
      siteConfig: widget.siteConfig,
      enquiryBag: widget.enquiryBag,
      launcher: widget.launcher,
      body: SectionSurface(
        useCreamBackground: false,
        verticalPadding: 44,
        child: _loading
            ? const LiteraryLoadingView(
                message: 'Loading book details...',
                variant: LiteraryLoadingVariant.editorialPage,
              )
            : _book == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    headingLevel: 1,
                    child: Text(
                      'Book Not Found',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'This title may have been updated or moved. Browse the full curated collection or message us directly on WhatsApp.',
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () => context.go('/books'),
                    child: const Text('Back to Catalogue'),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextButton.icon(
                    onPressed: () => context.go('/books'),
                    icon: const Icon(Icons.arrow_back_rounded, size: 17),
                    label: const Text('Back to All Books'),
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: BookDetailContent(
                        book: _book!,
                        enquiryBag: widget.enquiryBag,
                        siteConfig: widget.siteConfig,
                        launcher: widget.launcher,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
