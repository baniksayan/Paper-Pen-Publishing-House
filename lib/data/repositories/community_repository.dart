import 'package:paper_pen_publishing_house/domain/models/community_models.dart';
import 'package:paper_pen_publishing_house/data/services/asset_json_service.dart';

/// Snapshot of authentic community highlights, confirmed testimonials, and FAQs.
class CommunitySnapshot {
  /// Creates a [CommunitySnapshot].
  const CommunitySnapshot({
    required this.testimonials,
    required this.highlights,
    required this.faqs,
  });

  final List<CommunityTestimonial> testimonials;
  final List<CommunityHighlight> highlights;
  final List<FaqItem> faqs;
}

/// Repository loading community stories and FAQ entries.
class CommunityRepository {
  /// Creates a [CommunityRepository].
  CommunityRepository({
    required AssetJsonService jsonService,
    this.assetPath = 'assets/data/community.json',
  }) : _jsonService = jsonService;

  final AssetJsonService _jsonService;
  final String assetPath;

  CommunitySnapshot? _cached;

  /// Returns cached community snapshot synchronously if already loaded.
  CommunitySnapshot? get cachedCommunityData => _cached;

  /// Loads and caches the community data.
  Future<CommunitySnapshot> getCommunityData() async {
    if (_cached != null) return _cached!;
    final map = await _jsonService.loadJsonMap(assetPath);

    final testimonials =
        (map['testimonials'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(
              (t) => CommunityTestimonial(
                readerName: (t['readerName'] as String?)?.trim() ?? '',
                city: (t['city'] as String?)?.trim() ?? '',
                quote: (t['quote'] as String?)?.trim() ?? '',
                fairVisited: (t['fairVisited'] as String?)?.trim(),
              ),
            )
            .where((t) => t.readerName.isNotEmpty && t.quote.isNotEmpty)
            .toList(growable: false);

    final highlights =
        (map['communityHighlights'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(
              (h) => CommunityHighlight(
                title: (h['title'] as String?)?.trim() ?? '',
                subtitle: (h['subtitle'] as String?)?.trim() ?? '',
                body: (h['body'] as String?)?.trim() ?? '',
              ),
            )
            .toList(growable: false);

    final faqs = (map['faqs'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(
          (f) => FaqItem(
            question: (f['question'] as String?)?.trim() ?? '',
            answer: (f['answer'] as String?)?.trim() ?? '',
          ),
        )
        .toList(growable: false);

    _cached = CommunitySnapshot(
      testimonials: List<CommunityTestimonial>.unmodifiable(testimonials),
      highlights: List<CommunityHighlight>.unmodifiable(highlights),
      faqs: List<FaqItem>.unmodifiable(faqs),
    );
    return _cached!;
  }
}
