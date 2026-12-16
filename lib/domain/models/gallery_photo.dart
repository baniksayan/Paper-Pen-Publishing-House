/// Photo entry in the Paper Pen Publishing House book fair gallery.
class GalleryPhoto {
  /// Creates a [GalleryPhoto].
  const GalleryPhoto({
    required this.id,
    required this.assetPath,
    required this.caption,
    required this.category,
    this.aspectRatio = 1.0,
  });

  final String id;
  final String assetPath;
  final String caption;
  final String category;
  final double aspectRatio;
}
