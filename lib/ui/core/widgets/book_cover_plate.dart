import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_theme.dart';

/// Tactile 3D clothbound book cover visual with dimensional spine crease and
/// warm paper page-edge thickness when a verified photograph cover URL is not supplied.
class BookCoverPlate extends StatelessWidget {
  /// Creates a [BookCoverPlate].
  const BookCoverPlate({
    super.key,
    required this.book,
    this.minHeight = 160,
    this.decorativeOnly = false,
  });

  final Book book;
  final double minHeight;
  final bool decorativeOnly;

  @override
  Widget build(BuildContext context) {
    final palette = _resolveTone(book.coverTone);

    if (book.coverImageUrl != null && book.coverImageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: minHeight,
            maxHeight: minHeight + 48,
          ),
          child: SizedBox(
            width: double.infinity,
            child: Image.network(
              book.coverImageUrl!,
              fit: BoxFit.cover,
              excludeFromSemantics: decorativeOnly,
              semanticLabel: decorativeOnly ? null : '${book.title} book cover',
              errorBuilder: (context, error, stackTrace) =>
                  _buildTypographicCover(palette),
            ),
          ),
        ),
      );
    }

    return _buildTypographicCover(palette);
  }

  Widget _buildTypographicCover(_CoverPalette palette) {
    final card = Padding(
      padding: const EdgeInsets.only(right: 5, bottom: 5),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // 3D creamy page-edge depth layer tucked behind bottom-right edge
          Positioned(
            left: 5,
            top: 5,
            right: -5,
            bottom: -5,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.warmIvory,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.borderInteractive.withValues(alpha: 0.65),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.charcoal.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(2, 4),
                  ),
                ],
              ),
            ),
          ),
          // Hardcover front board + left spine
          Container(
            width: double.infinity,
            constraints: BoxConstraints(minHeight: minHeight),
            decoration: BoxDecoration(
              color: palette.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: palette.border, width: 1),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 15,
                    decoration: BoxDecoration(
                      color: palette.spine,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(9),
                        bottomLeft: Radius.circular(9),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: palette.rule.withValues(alpha: 0.45),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    book.primaryGenre.label.toUpperCase(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: AppTheme.bodyFontFamily,
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.1,
                                      color: palette.eyebrow,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: palette.rule,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  book.title,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: AppTheme.displayFontFamily,
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w700,
                                    height: 1.18,
                                    color: palette.foreground,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  width: 28,
                                  height: 1.5,
                                  color: palette.rule,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  book.author ?? '${book.language} Edition',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: AppTheme.bodyFontFamily,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: palette.foreground.withValues(
                                      alpha: 0.9,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (decorativeOnly) {
      return ExcludeSemantics(child: card);
    }

    return Semantics(
      image: true,
      excludeSemantics: true,
      label: '${book.title} book cover',
      child: card,
    );
  }

  _CoverPalette _resolveTone(String tone) {
    switch (tone) {
      case 'burgundy':
        return const _CoverPalette(
          background: AppColors.deepBurgundy,
          spine: AppColors.deepBurgundyDark,
          foreground: AppColors.warmIvory,
          eyebrow: Color(0xFFE7C7CB),
          rule: Color(0xFFD6A8AD),
          border: AppColors.deepBurgundyDark,
        );
      case 'sage':
        return const _CoverPalette(
          background: Color(0xFF3E5747),
          spine: Color(0xFF304437),
          foreground: AppColors.warmIvory,
          eyebrow: Color(0xFFD2E2D7),
          rule: Color(0xFFB5CEBE),
          border: Color(0xFF304437),
        );
      case 'warm_brown':
        return const _CoverPalette(
          background: Color(0xFF6B4937),
          spine: Color(0xFF533728),
          foreground: AppColors.warmIvory,
          eyebrow: Color(0xFFEBD9CA),
          rule: Color(0xFFD8BFA9),
          border: Color(0xFF533728),
        );
      case 'rose':
        return const _CoverPalette(
          background: Color(0xFF8B4D54),
          spine: Color(0xFF6E3A40),
          foreground: AppColors.warmIvory,
          eyebrow: Color(0xFFF3DADA),
          rule: Color(0xFFE3B9BC),
          border: Color(0xFF6E3A40),
        );
      case 'charcoal':
        return const _CoverPalette(
          background: Color(0xFF2E2725),
          spine: Color(0xFF1F1A18),
          foreground: AppColors.warmIvory,
          eyebrow: Color(0xFFD9CFC7),
          rule: Color(0xFFB8A699),
          border: Color(0xFF1F1A18),
        );
      case 'cream':
      default:
        return const _CoverPalette(
          background: AppColors.softCream,
          spine: Color(0xFFE3D5C2),
          foreground: AppColors.charcoal,
          eyebrow: AppColors.deepBurgundy,
          rule: AppColors.warmBrown,
          border: AppColors.borderSand,
        );
    }
  }
}

class _CoverPalette {
  const _CoverPalette({
    required this.background,
    required this.spine,
    required this.foreground,
    required this.eyebrow,
    required this.rule,
    required this.border,
  });

  final Color background;
  final Color spine;
  final Color foreground;
  final Color eyebrow;
  final Color rule;
  final Color border;
}
