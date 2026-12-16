import 'package:paper_pen_publishing_house/domain/models/book.dart';

/// Query criteria applied to the book catalogue.
class BookFilterCriteria {
  /// Creates [BookFilterCriteria].
  const BookFilterCriteria({
    this.searchQuery = '',
    this.genre,
    this.language,
    this.collectionTag,
    this.confirmedOnly = false,
    this.sortOption = BookSortOption.featured,
  });

  final String searchQuery;
  final BookGenre? genre;
  final String? language;
  final BookCollectionTag? collectionTag;
  final bool confirmedOnly;
  final BookSortOption sortOption;
}

/// Pure domain use case for filtering and sorting catalogue books cleanly.
class FilterBooksUseCase {
  /// Creates a [FilterBooksUseCase].
  const FilterBooksUseCase();

  /// Applies [criteria] to [books] and returns a new immutable list.
  List<Book> execute(List<Book> books, BookFilterCriteria criteria) {
    final query = criteria.searchQuery.trim().toLowerCase();
    final languageFilter = criteria.language?.trim().toLowerCase();

    final filtered = books.where((book) {
      if (criteria.genre != null && !book.genres.contains(criteria.genre)) {
        return false;
      }

      if (languageFilter != null &&
          languageFilter.isNotEmpty &&
          languageFilter != 'all' &&
          book.language.toLowerCase() != languageFilter) {
        return false;
      }

      if (criteria.collectionTag != null &&
          !book.collectionTags.contains(criteria.collectionTag)) {
        return false;
      }

      if (criteria.confirmedOnly && !book.isConfirmedAvailable) {
        return false;
      }

      if (query.isNotEmpty) {
        final haystack = [
          book.title,
          book.author ?? '',
          book.primaryGenre.label,
          ...book.genres.map((g) => g.label),
          book.language,
          book.isbn ?? '',
        ].join(' ').toLowerCase();
        if (!haystack.contains(query)) {
          return false;
        }
      }

      return true;
    }).toList();

    switch (criteria.sortOption) {
      case BookSortOption.featured:
        break;
      case BookSortOption.titleAsc:
        filtered.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      case BookSortOption.genreAsc:
        filtered.sort((a, b) {
          final genreCmp = a.primaryGenre.label.compareTo(b.primaryGenre.label);
          if (genreCmp != 0) return genreCmp;
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        });
      case BookSortOption.confirmedFirst:
        filtered.sort((a, b) {
          final aRank = a.isConfirmedAvailable ? 0 : 1;
          final bRank = b.isConfirmedAvailable ? 0 : 1;
          if (aRank != bRank) return aRank.compareTo(bRank);
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        });
    }

    return List<Book>.unmodifiable(filtered);
  }
}
