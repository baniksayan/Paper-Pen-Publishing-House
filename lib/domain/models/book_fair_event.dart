/// Lifecycle state of a book fair event entry.
enum BookFairStatus {
  confirmedUpcoming('confirmed_upcoming', 'Confirmed Upcoming'),
  pastMilestone('past_milestone', 'Book Fair Footprint'),
  completed('completed', 'Completed Fair');

  const BookFairStatus(this.key, this.label);

  /// JSON key.
  final String key;

  /// Reader-facing badge label.
  final String label;

  /// Parses status from JSON key.
  static BookFairStatus fromKey(String? raw) {
    final normalized = raw?.trim().toLowerCase();
    for (final status in BookFairStatus.values) {
      if (status.key == normalized) {
        return status;
      }
    }
    return BookFairStatus.pastMilestone;
  }
}

/// Reusable event entry for Paper Pen Publishing House book fair operations.
class BookFairEvent {
  /// Creates a [BookFairEvent].
  const BookFairEvent({
    required this.id,
    required this.name,
    required this.city,
    required this.region,
    required this.status,
    required this.summary,
    this.sinceLabel,
    this.dateRange,
    this.stallLocation,
    this.specialOffers = const [],
    this.highlights = const [],
  });

  final String id;
  final String name;
  final String city;
  final String region;
  final BookFairStatus status;
  final String summary;
  final String? sinceLabel;
  final String? dateRange;
  final String? stallLocation;
  final List<String> specialOffers;
  final List<String> highlights;
}
