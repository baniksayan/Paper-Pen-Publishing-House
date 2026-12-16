import 'package:paper_pen_publishing_house/domain/models/book_fair_event.dart';
import 'package:paper_pen_publishing_house/data/services/asset_json_service.dart';

/// Snapshot of confirmed upcoming events and past North Bengal book fair footprint.
class BookFairScheduleSnapshot {
  /// Creates a [BookFairScheduleSnapshot].
  const BookFairScheduleSnapshot({
    required this.upcomingNotice,
    required this.upcomingEvents,
    required this.historyEvents,
  });

  final String upcomingNotice;
  final List<BookFairEvent> upcomingEvents;
  final List<BookFairEvent> historyEvents;
}

/// Repository reading reusable book fair events data.
class BookFairRepository {
  /// Creates a [BookFairRepository].
  BookFairRepository({
    required AssetJsonService jsonService,
    this.assetPath = 'assets/data/events.json',
  }) : _jsonService = jsonService;

  final AssetJsonService _jsonService;
  final String assetPath;

  BookFairScheduleSnapshot? _cached;

  /// Returns cached schedule synchronously if already loaded, else `null`.
  BookFairScheduleSnapshot? get cachedSchedule => _cached;

  /// Loads and caches confirmed upcoming events and historical milestones.
  Future<BookFairScheduleSnapshot> getSchedule() async {
    if (_cached != null) return _cached!;
    final map = await _jsonService.loadJsonMap(assetPath);
    final notice = (map['upcomingNotice'] as String?)?.trim() ?? '';

    final upcoming =
        (map['upcomingEvents'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map((e) => _parseEvent(e, BookFairStatus.confirmedUpcoming))
            .where((e) => e.status == BookFairStatus.confirmedUpcoming)
            .toList(growable: false);

    final history =
        (map['bookFairHistory'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map((e) => _parseEvent(e, BookFairStatus.pastMilestone))
            .toList(growable: false);

    _cached = BookFairScheduleSnapshot(
      upcomingNotice: notice,
      upcomingEvents: List<BookFairEvent>.unmodifiable(upcoming),
      historyEvents: List<BookFairEvent>.unmodifiable(history),
    );
    return _cached!;
  }

  BookFairEvent _parseEvent(
    Map<String, dynamic> json,
    BookFairStatus fallbackStatus,
  ) {
    final parsedStatus = json['status'] is String
        ? BookFairStatus.fromKey(json['status'] as String)
        : fallbackStatus;
    return BookFairEvent(
      id: (json['id'] as String?)?.trim() ?? '',
      name: (json['name'] as String?)?.trim() ?? '',
      city: (json['city'] as String?)?.trim() ?? '',
      region: (json['region'] as String?)?.trim() ?? 'North Bengal',
      status: parsedStatus,
      summary: (json['summary'] as String?)?.trim() ?? '',
      sinceLabel: (json['sinceLabel'] as String?)?.trim(),
      dateRange: (json['dateRange'] as String?)?.trim(),
      stallLocation: (json['stallLocation'] as String?)?.trim(),
      specialOffers:
          (json['specialOffers'] as List<dynamic>? ?? const <dynamic>[])
              .whereType<String>()
              .toList(growable: false),
      highlights: (json['highlights'] as List<dynamic>? ?? const <dynamic>[])
          .whereType<String>()
          .toList(growable: false),
    );
  }
}
