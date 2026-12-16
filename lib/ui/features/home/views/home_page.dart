import 'package:flutter/material.dart';

import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/literary_loading_view.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/site_shell.dart';
import 'package:paper_pen_publishing_house/ui/features/home/view_models/home_view_model.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/affordable_reading_section.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/author_publishing_secondary_section.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/book_collections_section.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/book_fair_experience_section.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/contact_section.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/explore_books_section.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/faq_section.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/hero_section.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/our_story_section.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/reader_community_section.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/sections/reader_rewards_section.dart';

/// Complete 11-section Paper Pen Publishing House editorial storefront homepage.
class HomePage extends StatefulWidget {
  /// Creates a [HomePage].
  const HomePage({
    super.key,
    required this.viewModel,
    required this.enquiryBag,
    required this.launcher,
  });

  final HomeViewModel viewModel;
  final EnquiryBagController enquiryBag;
  final ExternalLauncherService launcher;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey _exploreBooksKey = GlobalKey();
  final GlobalKey _bookFairsKey = GlobalKey();
  final FocusNode _exploreBooksFocus = FocusNode();
  final FocusNode _bookFairsFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  void dispose() {
    _exploreBooksFocus.dispose();
    _bookFairsFocus.dispose();
    super.dispose();
  }

  void _scrollToSection(GlobalKey key, FocusNode focusNode) {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
    focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        return SiteShell(
          currentPath: '/',
          siteConfig: vm.siteConfig,
          enquiryBag: widget.enquiryBag,
          launcher: widget.launcher,
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOut,
            child: vm.isLoading
                ? const LiteraryLoadingView(
                    key: ValueKey('loading-home'),
                    message:
                        'Preparing books, book fair updates, and our story...',
                    variant: LiteraryLoadingVariant.editorialPage,
                  )
                : Column(
                    key: const ValueKey('loaded-home'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HeroSection(
                      siteConfig: vm.siteConfig,
                      onExploreBooks: () => _scrollToSection(
                        _exploreBooksKey,
                        _exploreBooksFocus,
                      ),
                      onDiscoverFairs: () =>
                          _scrollToSection(_bookFairsKey, _bookFairsFocus),
                    ),
                    OurStorySection(
                      siteConfig: vm.siteConfig,
                      launcher: widget.launcher,
                    ),
                    Focus(
                      focusNode: _exploreBooksFocus,
                      child: KeyedSubtree(
                        key: _exploreBooksKey,
                        child: ExploreBooksSection(
                          viewModel: vm,
                          enquiryBag: widget.enquiryBag,
                          siteConfig: vm.siteConfig,
                          launcher: widget.launcher,
                        ),
                      ),
                    ),
                    AffordableReadingSection(
                      siteConfig: vm.siteConfig,
                      launcher: widget.launcher,
                    ),
                    Focus(
                      focusNode: _bookFairsFocus,
                      child: KeyedSubtree(
                        key: _bookFairsKey,
                        child: BookFairExperienceSection(
                          upcomingNotice: vm.upcomingEventsNotice,
                          upcomingEvents: vm.upcomingEvents,
                          historyEvents: vm.historyEvents,
                          galleryPhotos: vm.galleryPhotos,
                          siteConfig: vm.siteConfig,
                          launcher: widget.launcher,
                        ),
                      ),
                    ),
                    const ReaderRewardsSection(),
                    BookCollectionsSection(
                      viewModel: vm,
                      enquiryBag: widget.enquiryBag,
                      siteConfig: vm.siteConfig,
                      launcher: widget.launcher,
                    ),
                    ReaderCommunitySection(
                      testimonials: vm.testimonials,
                      highlights: vm.communityHighlights,
                      siteConfig: vm.siteConfig,
                      launcher: widget.launcher,
                    ),
                    FaqSection(faqs: vm.faqs, useCreamBackground: false),
                    ContactSection(
                      siteConfig: vm.siteConfig,
                      launcher: widget.launcher,
                      useCreamBackground: true,
                    ),
                    AuthorPublishingSecondarySection(
                      siteConfig: vm.siteConfig,
                    ),
                  ],
                ),
          ),
        );
      },
    );
  }
}
