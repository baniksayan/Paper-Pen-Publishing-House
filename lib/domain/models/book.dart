/// Canonical literary genres supported in the Paper Pen Publishing House catalogue.
enum BookGenre {
  romance('Romance'),
  thrillerMystery('Thriller & Mystery'),
  selfHelp('Self-help'),
  psychology('Psychology'),
  financeBusiness('Finance & Business'),
  fiction('Fiction'),
  fantasy('Fantasy'),
  bengaliBooks('Bengali Books'),
  personalDevelopment('Personal Development'),
  literature('Literature');

  const BookGenre(this.label);

  /// Human-readable genre label.
  final String label;

  /// Parses a [BookGenre] from its JSON label, returning `null` if unknown.
  static BookGenre? tryParse(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final genre in BookGenre.values) {
      if (genre.label.toLowerCase() == normalized) {
        return genre;
      }
    }
    return null;
  }
}

/// Curated shelf sections showcased in Section 07 (Our Book Collection / New Arrivals).
enum BookCollectionTag {
  newArrivals('new_arrivals', 'New Arrivals'),
  bestsellers('bestsellers', 'Bestsellers'),
  mostLoved('most_loved', 'Most-Loved Books'),
  bengaliEditions('bengali_editions', 'Bengali Editions'),
  romanceFavourites('romance_favourites', 'Romance Favourites'),
  thrillerPicks('thriller_picks', 'Thriller Picks'),
  selfHelpEssentials('self_help_essentials', 'Self-Help Essentials'),
  specialDiscounted('special_discounted', 'Special Discounted');

  const BookCollectionTag(this.key, this.label);

  /// Stable JSON key identifier.
  final String key;

  /// Display title for shelf tabs.
  final String label;

  /// Parses a [BookCollectionTag] from its JSON key.
  static BookCollectionTag? tryParse(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final tag in BookCollectionTag.values) {
      if (tag.key == normalized) {
        return tag;
      }
    }
    return null;
  }
}

/// Verified stock status for a book title.
enum BookAvailabilityStatus {
  confirmedInStock('confirmed_in_stock', 'Available'),
  enquire('enquire', 'Confirm Stock via WhatsApp'),
  outOfStock('out_of_stock', 'Currently Out of Stock');

  const BookAvailabilityStatus(this.key, this.displayLabel);

  /// JSON key representation.
  final String key;

  /// Reader-facing status text.
  final String displayLabel;

  /// Parses status safely, defaulting to [enquire] so unconfirmed stock is never
  /// falsely displayed as available.
  static BookAvailabilityStatus fromKey(String? raw) {
    final normalized = raw?.trim().toLowerCase();
    for (final status in BookAvailabilityStatus.values) {
      if (status.key == normalized) {
        return status;
      }
    }
    return BookAvailabilityStatus.enquire;
  }
}

/// Sorting modes supported across the book explorer.
enum BookSortOption {
  featured('Curated Order'),
  titleAsc('Title (A–Z)'),
  genreAsc('Genre (A–Z)'),
  confirmedFirst('Confirmed Stock First');

  const BookSortOption(this.label);

  /// Reader-facing label in sort controls.
  final String label;
}

/// Immutable book entry in the Paper Pen Publishing House catalogue.
class Book {
  /// Creates a [Book].
  const Book({
    required this.id,
    required this.title,
    this.author,
    required this.primaryGenre,
    required this.genres,
    required this.language,
    this.originalMrp,
    this.sellingPrice,
    this.isbn,
    this.availabilityStatus = BookAvailabilityStatus.enquire,
    this.collectionTags = const [],
    this.coverTone = 'burgundy',
    this.coverImageUrl,
    this.editionNote,
  });

  /// Stable URL-safe identifier (used for `/books/:id` routes).
  final String id;

  /// Book title.
  final String title;

  /// Author name when known and unambiguous, or `null` for edition-dependent entries.
  final String? author;

  /// Primary display genre.
  final BookGenre primaryGenre;

  /// All matching genres for multi-genre filtering.
  final List<BookGenre> genres;

  /// Primary language (`English`, `Bengali`, etc.).
  final String language;

  /// Verified publisher printed MRP in INR, or `null` if not confirmed.
  final double? originalMrp;

  /// Verified stall selling price in INR, or `null` if not confirmed.
  final double? sellingPrice;

  /// Verified ISBN string, or `null` if edition-specific/unconfirmed.
  final String? isbn;

  /// Truthful stock confirmation state.
  final BookAvailabilityStatus availabilityStatus;

  /// Curated collection memberships.
  final List<BookCollectionTag> collectionTags;

  /// Warm editorial cover plate tone token when no cover image is attached.
  final String coverTone;

  /// Optional verified cover image URL or asset path.
  final String? coverImageUrl;

  /// Helpful note about edition or stall enquiry.
  final String? editionNote;

  /// True only when both MRP and selling price are verified positive values.
  bool get hasVerifiedPricing =>
      originalMrp != null &&
      sellingPrice != null &&
      originalMrp! > 0 &&
      sellingPrice! >= 0;

  /// Verified integer discount percentage computed solely from verified MRP & selling price.
  int? get verifiedDiscountPercent {
    if (!hasVerifiedPricing) return null;
    final mrp = originalMrp!;
    final price = sellingPrice!;
    if (price >= mrp) return null;
    return (((mrp - price) / mrp) * 100).round().clamp(1, 99);
  }

  /// True only when stock has been explicitly confirmed as available.
  bool get isConfirmedAvailable =>
      availabilityStatus == BookAvailabilityStatus.confirmedInStock;

  /// Builds a clean WhatsApp availability enquiry message for this title.
  String buildWhatsappEnquiryMessage() {
    final buffer = StringBuffer(
      'Hello Paper Pen Publishing House! I would like to check current availability and fair pricing for "$title"',
    );
    if (author != null && author!.trim().isNotEmpty) {
      buffer.write(' by $author');
    }
    buffer.write(' ($language).');
    return buffer.toString();
  }
}
