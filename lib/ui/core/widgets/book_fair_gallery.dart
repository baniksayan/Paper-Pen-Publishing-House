import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import 'package:paper_pen_publishing_house/domain/models/gallery_photo.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/tilt_3d_card.dart';

/// Responsive tactile 3D photo gallery showcasing real Paper Pen Publishing House
/// book fair stall photos with a fullscreen lightbox viewer.
class BookFairGalleryGrid extends StatefulWidget {
  /// Creates a [BookFairGalleryGrid].
  const BookFairGalleryGrid({
    super.key,
    required this.photos,
    this.initialPreviewCount = 8,
    this.showAllInitially = false,
  });

  final List<GalleryPhoto> photos;
  final int initialPreviewCount;
  final bool showAllInitially;

  @override
  State<BookFairGalleryGrid> createState() => _BookFairGalleryGridState();
}

class _BookFairGalleryGridState extends State<BookFairGalleryGrid> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.showAllInitially;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.photos.isEmpty) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;
    final visiblePhotos = _expanded ||
            widget.photos.length <= widget.initialPreviewCount
        ? widget.photos
        : widget.photos.take(widget.initialPreviewCount).toList(growable: false);

    final headerInfo = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          headingLevel: 3,
          child: Text(
            'Book Fair Stall Photo Gallery (${widget.photos.length} Photos)',
            style: textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Real moments from our stalls, book shelves, and display tables — tap any photo to inspect full screen.',
          style: textTheme.bodySmall,
        ),
      ],
    );

    final toggleButton = widget.photos.length > widget.initialPreviewCount
        ? OutlinedButton.icon(
            onPressed: () => setState(() => _expanded = !_expanded),
            icon: Icon(
              _expanded
                  ? Icons.unfold_less_rounded
                  : Icons.collections_outlined,
              size: 18,
            ),
            label: Text(
              _expanded
                  ? 'Show Fewer Photos'
                  : 'View All ${widget.photos.length} Photos',
            ),
          )
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= AppBreakpoints.tablet;
            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: headerInfo),
                  if (toggleButton != null) ...[
                    const SizedBox(width: 16),
                    toggleButton,
                  ],
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headerInfo,
                if (toggleButton != null) ...[
                  const SizedBox(height: 12),
                  toggleButton,
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final columns = maxW >= 1020
                ? 4
                : maxW >= 680
                ? 3
                : 2;
            const spacing = 14.0;
            final cardW = (maxW - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (var i = 0; i < visiblePhotos.length; i++)
                  SizedBox(
                    width: cardW,
                    child: _GalleryPhotoTile(
                      photo: visiblePhotos[i],
                      index: i,
                      total: widget.photos.length,
                      onTap: () => showGalleryLightbox(
                        context: context,
                        photos: widget.photos,
                        initialIndex: i,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _GalleryPhotoTile extends StatelessWidget {
  const _GalleryPhotoTile({
    required this.photo,
    required this.index,
    required this.total,
    required this.onTap,
  });

  final GalleryPhoto photo;
  final int index;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Tilt3DCard(
      maxTiltRadians: 0.05,
      hoverScale: 1.02,
      borderRadius: 14,
      child: Semantics(
        button: true,
        label:
            'Open book fair photo ${index + 1} of $total: ${photo.caption}',
        excludeSemantics: true,
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        photo.assetPath,
                        fit: BoxFit.cover,
                        semanticLabel: photo.caption,
                      ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.charcoal.withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            photo.category,
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.warmIvory,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Text(
                    photo.caption,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.charcoal,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Interactive fullscreen gallery lightbox with arrow buttons, keyboard
/// navigation (Left / Right / Esc), and thumbnail strip.
Future<void> showGalleryLightbox({
  required BuildContext context,
  required List<GalleryPhoto> photos,
  required int initialIndex,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: AppColors.charcoal.withValues(alpha: 0.92),
    builder: (dialogContext) => _GalleryLightboxDialog(
      photos: photos,
      initialIndex: initialIndex,
    ),
  );
}

class _GalleryLightboxDialog extends StatefulWidget {
  const _GalleryLightboxDialog({
    required this.photos,
    required this.initialIndex,
  });

  final List<GalleryPhoto> photos;
  final int initialIndex;

  @override
  State<_GalleryLightboxDialog> createState() => _GalleryLightboxDialogState();
}

class _GalleryLightboxDialogState extends State<_GalleryLightboxDialog> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, widget.photos.length - 1);
  }

  void _previous() {
    setState(() {
      _index = (_index - 1 + widget.photos.length) % widget.photos.length;
    });
  }

  void _next() {
    setState(() {
      _index = (_index + 1) % widget.photos.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photos[_index];
    final textTheme = Theme.of(context).textTheme;
    final isCompact = MediaQuery.sizeOf(context).width < AppBreakpoints.tablet;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowLeft): _previous,
        const SingleActivator(LogicalKeyboardKey.arrowRight): _next,
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: true,
        child: Semantics(
          scopesRoute: true,
          explicitChildNodes: true,
          namesRoute: true,
          role: SemanticsRole.dialog,
          label:
              'Gallery photo ${_index + 1} of ${widget.photos.length}: ${photo.caption}',
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.all(isCompact ? 12 : 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1020, maxHeight: 760),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.paperWhite,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderSand),
                ),
                padding: EdgeInsets.all(isCompact ? 14 : 20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.mutedRoseSoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${photo.category}  •  ${_index + 1} / ${widget.photos.length}',
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.deepBurgundy,
                            ),
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Previous photo',
                          onPressed: _previous,
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        IconButton(
                          tooltip: 'Next photo',
                          onPressed: _next,
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                        IconButton(
                          tooltip: 'Close gallery viewer',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.charcoal,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InteractiveViewer(
                          minScale: 1.0,
                          maxScale: 3.0,
                          child: Image.asset(
                            photo.assetPath,
                            fit: BoxFit.contain,
                            semanticLabel: photo.caption,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      photo.caption,
                      textAlign: TextAlign.center,
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 56,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.photos.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final item = widget.photos[idx];
                          final active = idx == _index;
                          return Semantics(
                            button: true,
                            selected: active,
                            label: 'Select photo ${idx + 1}: ${item.caption}',
                            excludeSemantics: true,
                            child: InkWell(
                              onTap: () => setState(() => _index = idx),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                width: 68,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: active
                                        ? AppColors.deepBurgundy
                                        : AppColors.borderSand,
                                    width: active ? 2.5 : 1,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.asset(
                                  item.assetPath,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
