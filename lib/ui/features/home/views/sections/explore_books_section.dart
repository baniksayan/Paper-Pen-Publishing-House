import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/book_detail_sheet.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/book_grid.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';
import 'package:paper_pen_publishing_house/ui/features/home/view_models/home_view_model.dart';

/// Section 03 — Interactive Book Discovery with search, sort, language, and genre filters.
class ExploreBooksSection extends StatefulWidget {
  /// Creates an [ExploreBooksSection].
  const ExploreBooksSection({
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
  State<ExploreBooksSection> createState() => _ExploreBooksSectionState();
}

class _ExploreBooksSectionState extends State<ExploreBooksSection> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: widget.viewModel.searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SectionSurface(
      useCreamBackground: false,
      child: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final vm = widget.viewModel;
          final filtered = vm.filteredBooks;
          final hasActiveFilter =
              vm.searchQuery.isNotEmpty ||
              vm.selectedGenre != null ||
              vm.selectedLanguage != 'All';

          final visibleBooks = hasActiveFilter
              ? filtered
              : filtered.take(8).toList(growable: false);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Expanded(
                    child: SectionHeader(
                      eyebrow: 'Explore Our Books',
                      title: 'Stories, Ideas & Bengali Editions for Every Reader.',
                      subtitle:
                          'Browse genres and titles from our curated collection. Availability and edition pricing are verified directly on WhatsApp.',
                    ),
                  ),
                  if (MediaQuery.sizeOf(context).width >= AppBreakpoints.tablet)
                    OutlinedButton.icon(
                      onPressed: () => context.go('/books'),
                      icon: const Icon(Icons.library_books_outlined, size: 17),
                      label: Text('Full Catalogue (${vm.allBooks.length})'),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              if (vm.catalogNotice.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softCream,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderSand),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 17,
                        color: AppColors.warmBrown,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          vm.catalogNotice,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.charcoal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              _buildSearchAndSortBar(vm),
              const SizedBox(height: 14),
              _buildLanguageAndGenreFilters(vm),
              const SizedBox(height: 16),
              Semantics(
                container: true,
                liveRegion: true,
                child: Text(
                  hasActiveFilter
                      ? 'Showing ${filtered.length} matching ${filtered.length == 1 ? 'title' : 'titles'}'
                      : 'Previewing ${visibleBooks.length} of ${filtered.length} curated titles',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.warmBrown,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (visibleBooks.isEmpty)
                _buildEmptyResults(vm, textTheme)
              else ...[
                ResponsiveBookGrid(
                  books: visibleBooks,
                  enquiryBag: widget.enquiryBag,
                  onTapBook: (book) => showBookDetailModal(
                    context: context,
                    book: book,
                    enquiryBag: widget.enquiryBag,
                    siteConfig: widget.siteConfig,
                    launcher: widget.launcher,
                  ),
                  onEnquireBook: (book) => widget.launcher.openUri(
                    widget.siteConfig.buildWhatsappUri(
                      book.buildWhatsappEnquiryMessage(),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Center(
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      if (!hasActiveFilter && filtered.length > 8)
                        FilledButton.icon(
                          onPressed: () => context.go('/books'),
                          icon: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                          ),
                          label: Text(
                            'View All ${filtered.length} Titles in Full Catalogue',
                          ),
                        ),
                      OutlinedButton.icon(
                        onPressed: () => widget.launcher.openUri(
                          widget.siteConfig.buildWhatsappUri(
                            'Hello Paper Pen Publishing House! Could you please share which titles are currently in stock for your upcoming stall?',
                          ),
                        ),
                        icon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 17,
                        ),
                        label: const Text('Ask About Any Title on WhatsApp'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildSearchAndSortBar(HomeViewModel vm) {
    final isWide = MediaQuery.sizeOf(context).width >= AppBreakpoints.tablet;
    final searchField = TextField(
      controller: _searchController,
      onChanged: vm.setSearchQuery,
      decoration: InputDecoration(
        hintText: 'Search title, author, or genre...',
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        suffixIcon: vm.searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();
                  vm.setSearchQuery('');
                },
                icon: const Icon(Icons.close_rounded, size: 18),
              )
            : null,
      ),
    );

    final sortDropdown = DropdownButtonFormField<BookSortOption>(
      initialValue: vm.sortOption,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Sort by',
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      items: BookSortOption.values
          .map(
            (opt) => DropdownMenuItem<BookSortOption>(
              value: opt,
              child: Text(opt.label),
            ),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) vm.setSortOption(value);
      },
    );

    if (isWide) {
      return Row(
        children: [
          Expanded(flex: 7, child: searchField),
          const SizedBox(width: 14),
          Expanded(flex: 3, child: sortDropdown),
        ],
      );
    }

    return Column(
      children: [
        searchField,
        const SizedBox(height: 12),
        sortDropdown,
      ],
    );
  }

  Widget _buildLanguageAndGenreFilters(HomeViewModel vm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
      ],
    );
  }

  Widget _buildEmptyResults(HomeViewModel vm, TextTheme textTheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.paperWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSand),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 36,
            color: AppColors.warmBrown,
          ),
          const SizedBox(height: 10),
          Text(
            'No matching titles in our curated preview',
            style: textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Looking for a specific book or Bengali edition? Ask us on WhatsApp — we frequently source requested titles for our stalls.',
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
                  vm.clearFilters();
                },
                child: const Text('Clear Filters'),
              ),
              FilledButton.icon(
                onPressed: () {
                  final query = vm.searchQuery.trim();
                  final msg = query.isEmpty
                      ? 'Hello Paper Pen Publishing House! I am looking for a book title.'
                      : 'Hello Paper Pen Publishing House! Could you please check if "$query" is available at your stall?';
                  widget.launcher.openUri(widget.siteConfig.buildWhatsappUri(msg));
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.whatsappGreen,
                ),
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 17),
                label: const Text('Request on WhatsApp'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
