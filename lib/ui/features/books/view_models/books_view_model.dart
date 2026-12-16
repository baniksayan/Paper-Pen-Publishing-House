import 'package:flutter/foundation.dart';

import 'package:paper_pen_publishing_house/data/repositories/catalog_repository.dart';
import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/domain/use_cases/filter_books_use_case.dart';

/// ViewModel managing the full `/books` explorer page with URL-synced filters.
class BooksViewModel extends ChangeNotifier {
  /// Creates a [BooksViewModel].
  BooksViewModel({
    required BookCatalogRepository catalogRepository,
    FilterBooksUseCase filterUseCase = const FilterBooksUseCase(),
    String? initialGenreLabel,
  }) : _catalogRepository = catalogRepository,
       _filterUseCase = filterUseCase {
    if (initialGenreLabel != null && initialGenreLabel.isNotEmpty) {
      _selectedGenre = BookGenre.tryParse(initialGenreLabel);
    }
    final cached = _catalogRepository.cachedCatalog;
    if (cached != null) {
      _catalogNotice = cached.catalogNotice;
      _allBooks = cached.books;
      _isLoading = false;
    }
  }

  final BookCatalogRepository _catalogRepository;
  final FilterBooksUseCase _filterUseCase;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String _catalogNotice = '';
  String get catalogNotice => _catalogNotice;

  List<Book> _allBooks = const [];

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  BookGenre? _selectedGenre;
  BookGenre? get selectedGenre => _selectedGenre;

  String _selectedLanguage = 'All';
  String get selectedLanguage => _selectedLanguage;

  BookCollectionTag? _selectedCollection;
  BookCollectionTag? get selectedCollection => _selectedCollection;

  BookSortOption _sortOption = BookSortOption.featured;
  BookSortOption get sortOption => _sortOption;

  bool _confirmedOnly = false;
  bool get confirmedOnly => _confirmedOnly;

  /// Filtered books matching all active controls.
  List<Book> get filteredBooks => _filterUseCase.execute(
        _allBooks,
        BookFilterCriteria(
          searchQuery: _searchQuery,
          genre: _selectedGenre,
          language: _selectedLanguage == 'All' ? null : _selectedLanguage,
          collectionTag: _selectedCollection,
          confirmedOnly: _confirmedOnly,
          sortOption: _sortOption,
        ),
      );

  /// Loads catalog data and applies optional initial genre/collection from URL query.
  Future<void> load({String? initialGenreLabel}) async {
    if (initialGenreLabel != null && initialGenreLabel.isNotEmpty) {
      _selectedGenre = BookGenre.tryParse(initialGenreLabel);
    }

    final cached = _catalogRepository.cachedCatalog;
    if (cached != null) {
      _catalogNotice = cached.catalogNotice;
      _allBooks = cached.books;
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _catalogRepository.getCatalog();
      _catalogNotice = snapshot.catalogNotice;
      _allBooks = snapshot.books;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectGenre(BookGenre? genre) {
    _selectedGenre = genre;
    notifyListeners();
  }

  void selectLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }

  void selectCollection(BookCollectionTag? tag) {
    _selectedCollection = tag;
    notifyListeners();
  }

  void setSortOption(BookSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void setConfirmedOnly(bool value) {
    _confirmedOnly = value;
    notifyListeners();
  }

  void clearAll() {
    _searchQuery = '';
    _selectedGenre = null;
    _selectedLanguage = 'All';
    _selectedCollection = null;
    _confirmedOnly = false;
    _sortOption = BookSortOption.featured;
    notifyListeners();
  }
}
