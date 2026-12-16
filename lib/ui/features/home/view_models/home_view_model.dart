import 'package:flutter/foundation.dart';

import 'package:paper_pen_publishing_house/data/repositories/catalog_repository.dart';
import 'package:paper_pen_publishing_house/data/repositories/community_repository.dart';
import 'package:paper_pen_publishing_house/data/repositories/events_repository.dart';
import 'package:paper_pen_publishing_house/data/repositories/gallery_repository.dart';
import 'package:paper_pen_publishing_house/data/repositories/site_config_repository.dart';
import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/domain/models/book_fair_event.dart';
import 'package:paper_pen_publishing_house/domain/models/community_models.dart';
import 'package:paper_pen_publishing_house/domain/models/gallery_photo.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/domain/use_cases/filter_books_use_case.dart';

/// ViewModel powering the Paper Pen Publishing House homepage experience.
class HomeViewModel extends ChangeNotifier {
  /// Creates a [HomeViewModel].
  HomeViewModel({
    required BookCatalogRepository catalogRepository,
    required BookFairRepository bookFairRepository,
    required CommunityRepository communityRepository,
    required SiteConfigRepository siteConfigRepository,
    required GalleryRepository galleryRepository,
    FilterBooksUseCase filterUseCase = const FilterBooksUseCase(),
  })  : _catalogRepository = catalogRepository,
        _bookFairRepository = bookFairRepository,
        _communityRepository = communityRepository,
        _siteConfigRepository = siteConfigRepository,
        _galleryRepository = galleryRepository,
        _filterUseCase = filterUseCase;

  final BookCatalogRepository _catalogRepository;
  final BookFairRepository _bookFairRepository;
  final CommunityRepository _communityRepository;
  final SiteConfigRepository _siteConfigRepository;
  final GalleryRepository _galleryRepository;
  final FilterBooksUseCase _filterUseCase;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  SiteConfig _siteConfig = SiteConfigRepository.defaults;
  SiteConfig get siteConfig => _siteConfig;

  String _catalogNotice = '';
  String get catalogNotice => _catalogNotice;

  List<Book> _allBooks = const [];
  List<Book> get allBooks => _allBooks;

  String _upcomingEventsNotice = '';
  String get upcomingEventsNotice => _upcomingEventsNotice;

  List<BookFairEvent> _upcomingEvents = const [];
  List<BookFairEvent> get upcomingEvents => _upcomingEvents;

  List<BookFairEvent> _historyEvents = const [];
  List<BookFairEvent> get historyEvents => _historyEvents;

  List<CommunityTestimonial> _testimonials = const [];
  List<CommunityTestimonial> get testimonials => _testimonials;

  List<CommunityHighlight> _communityHighlights = const [];
  List<CommunityHighlight> get communityHighlights => _communityHighlights;

  List<FaqItem> _faqs = const [];
  List<FaqItem> get faqs => _faqs;

  List<GalleryPhoto> _galleryPhotos = const [];
  List<GalleryPhoto> get galleryPhotos => _galleryPhotos;

  // Section 03 — Explore Books filter state
  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  BookGenre? _selectedGenre;
  BookGenre? get selectedGenre => _selectedGenre;

  String _selectedLanguage = 'All';
  String get selectedLanguage => _selectedLanguage;

  BookSortOption _sortOption = BookSortOption.featured;
  BookSortOption get sortOption => _sortOption;

  // Section 07 — Collection Shelf active tab
  BookCollectionTag _activeCollectionTag = BookCollectionTag.bestsellers;
  BookCollectionTag get activeCollectionTag => _activeCollectionTag;

  /// Filtered list of books for Section 03 (capped on homepage unless expanded
  /// or searched, with clear link to `/books`).
  List<Book> get filteredBooks => _filterUseCase.execute(
        _allBooks,
        BookFilterCriteria(
          searchQuery: _searchQuery,
          genre: _selectedGenre,
          language: _selectedLanguage == 'All' ? null : _selectedLanguage,
          sortOption: _sortOption,
        ),
      );

  /// Books matching the currently active Section 07 collection tab.
  List<Book> get activeCollectionBooks => _filterUseCase.execute(
        _allBooks,
        BookFilterCriteria(collectionTag: _activeCollectionTag),
      );

  /// Loads all homepage datasets concurrently, skipping reload if already ready.
  Future<void> load({bool forceRefresh = false}) async {
    if (!forceRefresh && !_isLoading && _allBooks.isNotEmpty) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _siteConfigRepository.getConfig(),
        _catalogRepository.getCatalog(),
        _bookFairRepository.getSchedule(),
        _communityRepository.getCommunityData(),
        _galleryRepository.getGallery(),
      ]);

      _siteConfig = results[0] as SiteConfig;
      final catalog = results[1] as BookCatalogSnapshot;
      final schedule = results[2] as BookFairScheduleSnapshot;
      final community = results[3] as CommunitySnapshot;
      final gallery = results[4] as GallerySnapshot;

      _catalogNotice = catalog.catalogNotice;
      _allBooks = catalog.books;
      _upcomingEventsNotice = schedule.upcomingNotice;
      _upcomingEvents = schedule.upcomingEvents;
      _historyEvents = schedule.historyEvents;
      _testimonials = community.testimonials;
      _communityHighlights = community.highlights;
      _faqs = community.faqs;
      _galleryPhotos = gallery.photos;
    } catch (err) {
      _errorMessage = 'Unable to load storefront data: $err';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates the search text query.
  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    notifyListeners();
  }

  /// Selects a [BookGenre] filter or `null` for all genres.
  void selectGenre(BookGenre? genre) {
    if (_selectedGenre == genre) return;
    _selectedGenre = genre;
    notifyListeners();
  }

  /// Selects a language filter (`All`, `English`, `Bengali`).
  void selectLanguage(String language) {
    if (_selectedLanguage == language) return;
    _selectedLanguage = language;
    notifyListeners();
  }

  /// Changes the active sort order.
  void setSortOption(BookSortOption option) {
    if (_sortOption == option) return;
    _sortOption = option;
    notifyListeners();
  }

  /// Resets all Section 03 search and filter controls.
  void clearFilters() {
    _searchQuery = '';
    _selectedGenre = null;
    _selectedLanguage = 'All';
    _sortOption = BookSortOption.featured;
    notifyListeners();
  }

  /// Selects the active collection shelf tab in Section 07.
  void selectCollectionTag(BookCollectionTag tag) {
    if (_activeCollectionTag == tag) return;
    _activeCollectionTag = tag;
    notifyListeners();
  }
}
