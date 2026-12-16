import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/data/services/asset_json_service.dart';

/// Snapshot returned by [BookCatalogRepository].
class BookCatalogSnapshot {
  /// Creates a [BookCatalogSnapshot].
  const BookCatalogSnapshot({
    required this.catalogNotice,
    required this.books,
  });

  final String catalogNotice;
  final List<Book> books;
}

/// Repository providing access to the manageable book catalog dataset.
class BookCatalogRepository {
  /// Creates a [BookCatalogRepository].
  BookCatalogRepository({
    required AssetJsonService jsonService,
    this.assetPath = 'assets/data/books.json',
  }) : _jsonService = jsonService;

  final AssetJsonService _jsonService;
  final String assetPath;

  BookCatalogSnapshot? _cached;

  /// Returns cached catalog synchronously if already loaded, else `null`.
  BookCatalogSnapshot? get cachedCatalog => _cached;

  /// Looks up a cached book synchronously by [id], or `null` if not cached/found.
  Book? findCachedById(String id) {
    final snapshot = _cached;
    if (snapshot == null) return null;
    for (final book in snapshot.books) {
      if (book.id == id) return book;
    }
    return null;
  }

  /// Loads and caches the curated book catalog from [assetPath].
  Future<BookCatalogSnapshot> getCatalog() async {
    if (_cached != null) return _cached!;
    final map = await _jsonService.loadJsonMap(assetPath);
    final notice = (map['catalogNotice'] as String?)?.trim() ?? '';
    final rawBooks = (map['books'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>();

    final books = rawBooks.map(_parseBook).toList(growable: false);
    _cached = BookCatalogSnapshot(
      catalogNotice: notice,
      books: List<Book>.unmodifiable(books),
    );
    return _cached!;
  }

  /// Looks up a single book by [id], or `null` if not found.
  Future<Book?> findById(String id) async {
    final snapshot = await getCatalog();
    for (final book in snapshot.books) {
      if (book.id == id) return book;
    }
    return null;
  }

  Book _parseBook(Map<String, dynamic> json) {
    final genreLabels = (json['genres'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<String>();
    final parsedGenres = genreLabels
        .map(BookGenre.tryParse)
        .whereType<BookGenre>()
        .toList();

    final primary =
        BookGenre.tryParse((json['primaryGenre'] as String?) ?? '') ??
        (parsedGenres.isNotEmpty ? parsedGenres.first : BookGenre.fiction);
    if (!parsedGenres.contains(primary)) {
      parsedGenres.insert(0, primary);
    }

    final parsedTags =
        (json['collectionTags'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<String>()
            .map(BookCollectionTag.tryParse)
            .whereType<BookCollectionTag>()
            .toList(growable: false);

    return Book(
      id: (json['id'] as String?)?.trim() ?? '',
      title: (json['title'] as String?)?.trim() ?? 'Untitled',
      author: (json['author'] as String?)?.trim(),
      primaryGenre: primary,
      genres: List<BookGenre>.unmodifiable(parsedGenres),
      language: (json['language'] as String?)?.trim() ?? 'English',
      originalMrp: (json['originalMrp'] as num?)?.toDouble(),
      sellingPrice: (json['sellingPrice'] as num?)?.toDouble(),
      isbn: (json['isbn'] as String?)?.trim(),
      availabilityStatus: BookAvailabilityStatus.fromKey(
        json['availabilityStatus'] as String?,
      ),
      collectionTags: List<BookCollectionTag>.unmodifiable(parsedTags),
      coverTone: (json['coverTone'] as String?)?.trim() ?? 'burgundy',
      coverImageUrl: (json['coverImageUrl'] as String?)?.trim(),
      editionNote: (json['editionNote'] as String?)?.trim(),
    );
  }
}
