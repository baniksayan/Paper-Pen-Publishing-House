import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/data/repositories/catalog_repository.dart';
import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/book_detail_sheet.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/book_grid.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/literary_loading_view.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/platform_adaptive_dropdown.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/site_shell.dart';
import 'package:paper_pen_publishing_house/ui/features/books/view_models/books_view_model.dart';

/// Dedicated `/books` full catalogue explorer page.
class BooksPage extends StatefulWidget {
  /// Creates a [BooksPage].
  const BooksPage({
    super.key,
    required this.catalogRepository,
    required this.enquiryBag,
    required this.siteConfig,
    required this.launcher,
    this.initialGenreLabel,
  });

  final BookCatalogRepository catalogRepository;
  final EnquiryBagController enquiryBag;
  final SiteConfig siteConfig;
  final ExternalLauncherService launcher;
  final String? initialGenreLabel;

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  late final BooksViewModel _viewModel;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _viewModel = BooksViewModel(
      catalogRepository: widget.catalogRepository,
      initialGenreLabel: widget.initialGenreLabel,
    );
    if (_viewModel.isLoading) {
      _viewModel.load(initialGenreLabel: widget.initialGenreLabel);
    }
  }

  @override
  void didUpdateWidget(covariant BooksPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialGenreLabel != widget.initialGenreLabel &&
        widget.initialGenreLabel != null) {
      _viewModel.selectGenre(
        BookGenre.tryParse(widget.initialGenreLabel!),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SiteShell(
      currentPath: '/books',
      siteConfig: widget.siteConfig,
      enquiryBag: widget.enquiryBag,
      launcher: widget.launcher,
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final vm = _viewModel;
          final books = vm.filteredBooks;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionSurface(
                useCreamBackground: true,
                verticalPadding: 44,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      eyebrow: 'Full Catalogue',
                      title: 'Explore Books Across Every Genre.',
                      headingLevel: 1,
                      subtitle:
                          'Search titles we have carried across our North Bengal book fairs, save favourites to your Enquiry List, and check current availability directly via WhatsApp.',
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.paperWhite,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.borderSand),
                      ),
                      child: Text(
                        vm.catalogNotice.isNotEmpty
                            ? vm.catalogNotice
                            : 'Stock and edition prices vary by book fair stall and are confirmed via WhatsApp before ordering.',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.charcoal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SectionSurface(
                useCreamBackground: false,
                verticalPadding: 40,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOut,
                  child: vm.isLoading
                      ? const LiteraryLoadingView(
                          key: ValueKey('loading-books'),
                          message: 'Arranging curated shelves across 10 genres...',
                          variant: LiteraryLoadingVariant.catalogGrid,
                        )
                      : Column(
                          key: const ValueKey('loaded-books'),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                          _buildControls(vm, textTheme),
                          const SizedBox(height: 18),
                          Semantics(
                            container: true,
                            liveRegion: true,
                            child: Text(
                              'Showing ${books.length} curated ${books.length == 1 ? 'title' : 'titles'}',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.warmBrown,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (books.isEmpty)
                            _buildEmptyState(vm, textTheme)
                          else
                            ResponsiveBookGrid(
                              books: books,
                              enquiryBag: widget.enquiryBag,
                              onTapBook: (book) => showBookDetailModal(
                                context: context,
                                book: book,
                                enquiryBag: widget.enquiryBag,
                                siteConfig: widget.siteConfig,
                                launcher: widget.launcher,
                              ),
                              onEnquireBook: (book) =>
                                  widget.launcher.openUri(
                                    widget.siteConfig.buildWhatsappUri(
                                      book.buildWhatsappEnquiryMessage(),
                                    ),
                                  ),
                            ),
                        ],
                      ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildControls(BooksViewModel vm, TextTheme textTheme) {
    final isWide = MediaQuery.sizeOf(context).width >= AppBreakpoints.tablet;
    final searchField = TextField(
      controller: _searchController,
      onChanged: vm.setSearchQuery,
      decoration: InputDecoration(
        hintText: 'Search title, author, or genre...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: vm.searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();
                  vm.setSearchQuery('');
                },
                icon: const Icon(Icons.close_rounded),
              )
            : null,
      ),
    );

    final sortField = PlatformAdaptiveDropdown<BookSortOption>(
      label: 'Sort by',
      value: vm.sortOption,
      options: BookSortOption.values
          .map(
            (opt) => AdaptiveDropdownOption<BookSortOption>(
              value: opt,
              label: opt.label,
            ),
          )
          .toList(),
      onChanged: vm.setSortOption,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isWide)
          Row(
            children: [
              Expanded(flex: 7, child: searchField),
              const SizedBox(width: 14),
              Expanded(flex: 3, child: sortField),
            ],
          )
        else ...[
          searchField,
          const SizedBox(height: 12),
          sortField,
        ],
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final lang in const ['All', 'English', 'Bengali'])
              ChoiceChip(
                label: Text(lang == 'All' ? 'All Languages' : lang),
                selected: vm.selectedLanguage == lang,
                onSelected: (_) => vm.selectLanguage(lang),
                selectedColor: AppColors.mutedSageSoft,
                checkmarkColor: AppColors.mutedSage,
                labelStyle: TextStyle(
                  color: vm.selectedLanguage == lang
                      ? AppColors.charcoal
                      : AppColors.charcoalMuted,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            FilterChip(
              label: const Text('Confirmed In-Stock Only'),
              selected: vm.confirmedOnly,
              onSelected: vm.setConfirmedOnly,
              selectedColor: AppColors.mutedSageSoft,
              checkmarkColor: AppColors.mutedSage,
              labelStyle: TextStyle(
                color: vm.confirmedOnly
                    ? AppColors.charcoal
                    : AppColors.charcoalMuted,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All Genres'),
              selected: vm.selectedGenre == null,
              onSelected: (_) => vm.selectGenre(null),
              selectedColor: AppColors.deepBurgundy,
              checkmarkColor: AppColors.paperWhite,
              labelStyle: TextStyle(
                color: vm.selectedGenre == null
                    ? AppColors.paperWhite
                    : AppColors.charcoal,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            for (final genre in BookGenre.values)
              ChoiceChip(
                label: Text(genre.label),
                selected: vm.selectedGenre == genre,
                onSelected: (_) => vm.selectGenre(
                  vm.selectedGenre == genre ? null : genre,
                ),
                selectedColor: AppColors.deepBurgundy,
                checkmarkColor: AppColors.paperWhite,
                labelStyle: TextStyle(
                  color: vm.selectedGenre == genre
                      ? AppColors.paperWhite
                      : AppColors.charcoal,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
          ],
        ),
        if (vm.searchQuery.isNotEmpty ||
            vm.selectedGenre != null ||
            vm.selectedLanguage != 'All' ||
            vm.confirmedOnly ||
            vm.selectedCollection != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: TextButton.icon(
              onPressed: () {
                _searchController.clear();
                vm.clearAll();
              },
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: Text(
                'Reset all filters',
                style: textTheme.labelLarge?.copyWith(
                  color: AppColors.deepBurgundy,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState(BooksViewModel vm, TextTheme textTheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.softCream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSand),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.menu_book_outlined,
            size: 38,
            color: AppColors.warmBrown,
          ),
          const SizedBox(height: 10),
          Text(
            vm.confirmedOnly
                ? 'No live stock entries confirmed online right now'
                : 'No titles match your active filters',
            style: textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            vm.confirmedOnly
                ? 'Book stock is managed physically per book fair stall. Turn off "Confirmed In-Stock Only" to view previously carried titles or ask us directly on WhatsApp.'
                : 'Try clearing your filters or message us directly with the title you want.',
            style: textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () {
                  _searchController.clear();
                  vm.clearAll();
                },
                child: const Text('Show Curated Collection'),
              ),
              FilledButton.icon(
                onPressed: () => widget.launcher.openUri(
                  widget.siteConfig.buildWhatsappUri(
                    'Hello Paper Pen Publishing House! I want to check current stall availability for ${vm.searchQuery.isNotEmpty ? vm.searchQuery : "a book"}.',
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.whatsappGreen,
                ),
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                label: const Text('Enquire via WhatsApp'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
