import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/paper_pen_emblem.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';

/// Layout skeleton variants matching the destination page structure.
enum LiteraryLoadingVariant {
  /// Hero + editorial cards skeleton for homepage, fairs, or contact pages.
  editorialPage,

  /// Search bar + responsive 4/2/1-column book card skeletons for `/books`.
  catalogGrid,
}

/// Editorial warm-paper loading state replacing bare spinners with branded
/// progress feedback and layout-matched skeleton placeholders.
class LiteraryLoadingView extends StatefulWidget {
  /// Creates a [LiteraryLoadingView].
  const LiteraryLoadingView({
    super.key,
    required this.message,
    this.variant = LiteraryLoadingVariant.editorialPage,
  });

  final String message;
  final LiteraryLoadingVariant variant;

  @override
  State<LiteraryLoadingView> createState() => _LiteraryLoadingViewState();
}

class _LiteraryLoadingViewState extends State<LiteraryLoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      liveRegion: true,
      label: widget.message,
      child: ResponsiveContainer(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final pulse = reduceMotion ? 0.55 : (0.45 + _controller.value * 0.45);
              final shimmerColor = AppColors.softCream.withValues(alpha: pulse);
              final cardTone = Color.lerp(
                AppColors.paperWhite,
                AppColors.softCream,
                reduceMotion ? 0.35 : _controller.value * 0.55,
              )!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderBanner(textTheme),
                  const SizedBox(height: 24),
                  if (widget.variant == LiteraryLoadingVariant.catalogGrid)
                    _buildCatalogSkeleton(shimmerColor, cardTone)
                  else
                    _buildEditorialSkeleton(shimmerColor, cardTone),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBanner(TextTheme textTheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.paperWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderSand),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const PaperPenEmblem(size: 34),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Paper Pen Publishing House',
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.deepBurgundy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.message,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.warmBrown,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: const LinearProgressIndicator(
              minHeight: 3,
              backgroundColor: AppColors.softCream,
              color: AppColors.deepBurgundy,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogSkeleton(Color shimmerColor, Color cardTone) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final columns = maxW >= 1040
            ? 4
            : maxW >= 740
            ? 3
            : maxW >= 480
            ? 2
            : 1;
        const spacing = 18.0;
        final cardW = (maxW - spacing * (columns - 1)) / columns;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 48,
              width: double.infinity,
              decoration: BoxDecoration(
                color: cardTone,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.borderSand),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < 6; i++)
                  Container(
                    width: i.isEven ? 96 : 124,
                    height: 34,
                    decoration: BoxDecoration(
                      color: shimmerColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.borderSand),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (var i = 0; i < columns; i++)
                  Container(
                    width: cardW,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.paperWhite,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderSand),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 152,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: cardTone,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          height: 14,
                          width: 90,
                          decoration: BoxDecoration(
                            color: shimmerColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          height: 18,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: shimmerColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 14,
                          width: 130,
                          decoration: BoxDecoration(
                            color: shimmerColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          height: 44,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: cardTone,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildEditorialSkeleton(Color shimmerColor, Color cardTone) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 220,
          width: double.infinity,
          decoration: BoxDecoration(
            color: cardTone,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderSand),
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 740 ? 3 : 1;
            const gap = 16.0;
            final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (var i = 0; i < cols; i++)
                  Container(
                    width: w,
                    height: 140,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.paperWhite,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.borderSand),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 14,
                          width: 100,
                          decoration: BoxDecoration(
                            color: shimmerColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          height: 18,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: shimmerColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 14,
                          width: 170,
                          decoration: BoxDecoration(
                            color: shimmerColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ],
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
