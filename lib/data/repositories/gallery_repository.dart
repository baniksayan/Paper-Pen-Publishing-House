import 'package:paper_pen_publishing_house/data/services/asset_json_service.dart';
import 'package:paper_pen_publishing_house/domain/models/gallery_photo.dart';

/// Snapshot returned by [GalleryRepository].
class GallerySnapshot {
  /// Creates a [GallerySnapshot].
  const GallerySnapshot({
    required this.title,
    required this.subtitle,
    required this.photos,
  });

  final String title;
  final String subtitle;
  final List<GalleryPhoto> photos;
}

/// Loads authentic book fair stall photography from `assets/data/gallery.json`.
class GalleryRepository {
  /// Creates a [GalleryRepository].
  GalleryRepository({
    required AssetJsonService jsonService,
    this.assetPath = 'assets/data/gallery.json',
  }) : _jsonService = jsonService;

  final AssetJsonService _jsonService;
  final String assetPath;

  GallerySnapshot? _cached;

  /// Returns cached gallery snapshot synchronously if already loaded.
  GallerySnapshot? get cachedGallery => _cached;

  /// Loads and caches the gallery photo entries.
  Future<GallerySnapshot> getGallery() async {
    if (_cached != null) return _cached!;
    final map = await _jsonService.loadJsonMap(assetPath);
    final title = (map['galleryTitle'] as String?)?.trim() ?? 'Book Fair Gallery';
    final subtitle = (map['gallerySubtitle'] as String?)?.trim() ?? '';
    final photos = (map['photos'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(
          (p) => GalleryPhoto(
            id: (p['id'] as String?)?.trim() ?? '',
            assetPath: (p['assetPath'] as String?)?.trim() ?? '',
            caption: (p['caption'] as String?)?.trim() ?? '',
            category: (p['category'] as String?)?.trim() ?? 'Book Fair',
            aspectRatio: (p['aspectRatio'] as num?)?.toDouble() ?? 1.0,
          ),
        )
        .where((p) => p.assetPath.isNotEmpty)
        .toList(growable: false);

    _cached = GallerySnapshot(
      title: title,
      subtitle: subtitle,
      photos: List<GalleryPhoto>.unmodifiable(photos),
    );
    return _cached!;
  }
}
