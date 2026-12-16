import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:paper_pen_publishing_house/data/repositories/catalog_repository.dart';
import 'package:paper_pen_publishing_house/data/repositories/community_repository.dart';
import 'package:paper_pen_publishing_house/data/repositories/events_repository.dart';
import 'package:paper_pen_publishing_house/data/repositories/gallery_repository.dart';
import 'package:paper_pen_publishing_house/data/repositories/site_config_repository.dart';
import 'package:paper_pen_publishing_house/data/services/asset_json_service.dart';
import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/domain/models/site_config.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_colors.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_theme.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/responsive_layout.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/site_shell.dart';
import 'package:paper_pen_publishing_house/ui/features/books/views/book_detail_page.dart';
import 'package:paper_pen_publishing_house/ui/features/books/views/books_page.dart';
import 'package:paper_pen_publishing_house/ui/features/contact/views/contact_page.dart';
import 'package:paper_pen_publishing_house/ui/features/fairs/views/fairs_page.dart';
import 'package:paper_pen_publishing_house/ui/features/home/view_models/home_view_model.dart';
import 'package:paper_pen_publishing_house/ui/features/home/views/home_page.dart';
import 'package:paper_pen_publishing_house/ui/features/legal/views/legal_pages.dart';
import 'package:paper_pen_publishing_house/ui/features/publishing/views/publishing_page.dart';
import 'package:paper_pen_publishing_house/ui/features/story/views/story_page.dart';

/// Root dependency container and declarative router for Paper Pen Publishing House.
class PaperPenApp extends StatefulWidget {
  /// Creates a [PaperPenApp], allowing dependency overrides for testing.
  const PaperPenApp({
    super.key,
    this.jsonService,
    this.launcher,
    this.initialLocation = '/',
  });

  final AssetJsonService? jsonService;
  final ExternalLauncherService? launcher;
  final String initialLocation;

  @override
  State<PaperPenApp> createState() => _PaperPenAppState();
}

class _PaperPenAppState extends State<PaperPenApp> {
  late final AssetJsonService _jsonService;
  late final ExternalLauncherService _launcher;
  late final BookCatalogRepository _catalogRepository;
  late final BookFairRepository _bookFairRepository;
  late final CommunityRepository _communityRepository;
  late final SiteConfigRepository _siteConfigRepository;
  late final GalleryRepository _galleryRepository;
  late final EnquiryBagController _enquiryBag;
  late final HomeViewModel _homeViewModel;
  late final GoRouter _router;

  SiteConfig _siteConfig = SiteConfigRepository.defaults;

  @override
  void initState() {
    super.initState();
    _jsonService = widget.jsonService ?? AssetJsonService();
    _launcher = widget.launcher ?? const ExternalLauncherService();
    _catalogRepository = BookCatalogRepository(jsonService: _jsonService);
    _bookFairRepository = BookFairRepository(jsonService: _jsonService);
    _communityRepository = CommunityRepository(jsonService: _jsonService);
    _siteConfigRepository = SiteConfigRepository(jsonService: _jsonService);
    _galleryRepository = GalleryRepository(jsonService: _jsonService);
    _enquiryBag = EnquiryBagController();
    _homeViewModel = HomeViewModel(
      catalogRepository: _catalogRepository,
      bookFairRepository: _bookFairRepository,
      communityRepository: _communityRepository,
      siteConfigRepository: _siteConfigRepository,
      galleryRepository: _galleryRepository,
    );

    _loadSiteConfig();
    _prefetchSecondaryCaches();
    _router = _buildRouter();
  }

  void _prefetchSecondaryCaches() {
    _catalogRepository.getCatalog().catchError((_) => const BookCatalogSnapshot(catalogNotice: '', books: []));
    _bookFairRepository.getSchedule().catchError((_) => const BookFairScheduleSnapshot(upcomingNotice: '', upcomingEvents: [], historyEvents: []));
    _communityRepository.getCommunityData().catchError((_) => const CommunitySnapshot(testimonials: [], highlights: [], faqs: []));
    _galleryRepository.getGallery().catchError((_) => const GallerySnapshot(title: '', subtitle: '', photos: []));
  }

  @override
  void didUpdateWidget(covariant PaperPenApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialLocation != widget.initialLocation) {
      _router.go(widget.initialLocation);
    }
  }

  Future<void> _loadSiteConfig() async {
    try {
      final cfg = await _siteConfigRepository.getConfig();
      if (mounted) {
        setState(() => _siteConfig = cfg);
      }
    } catch (_) {
      // Retain safe confirmed defaults if config asset fails to parse.
    }
  }

  GoRouter _buildRouter() {
    return GoRouter(
      initialLocation: widget.initialLocation,
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => _withTitle(
            'Paper Pen Publishing House | Affordable Books & Book Fairs in North Bengal',
            HomePage(
              viewModel: _homeViewModel,
              enquiryBag: _enquiryBag,
              launcher: _launcher,
            ),
          ),
        ),
        GoRoute(
          path: '/books',
          builder: (context, state) {
            final genreParam = state.uri.queryParameters['genre'];
            return _withTitle(
              'Explore Books | Paper Pen Publishing House',
              BooksPage(
                catalogRepository: _catalogRepository,
                enquiryBag: _enquiryBag,
                siteConfig: _siteConfig,
                launcher: _launcher,
                initialGenreLabel: genreParam,
              ),
            );
          },
          routes: [
            GoRoute(
              path: ':id',
              builder: (context, state) {
                final bookId = state.pathParameters['id'] ?? '';
                return _withTitle(
                  'Book Details | Paper Pen Publishing House',
                  BookDetailPage(
                    bookId: bookId,
                    catalogRepository: _catalogRepository,
                    enquiryBag: _enquiryBag,
                    siteConfig: _siteConfig,
                    launcher: _launcher,
                  ),
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: '/fairs',
          builder: (context, state) => _withTitle(
            'Book Fair Experience | Paper Pen Publishing House',
            FairsPage(
              bookFairRepository: _bookFairRepository,
              galleryRepository: _galleryRepository,
              enquiryBag: _enquiryBag,
              siteConfig: _siteConfig,
              launcher: _launcher,
            ),
          ),
        ),
        GoRoute(
          path: '/story',
          builder: (context, state) => _withTitle(
            'Our Story & Reader Rewards | Paper Pen Publishing House',
            StoryPage(
              enquiryBag: _enquiryBag,
              siteConfig: _siteConfig,
              launcher: _launcher,
            ),
          ),
        ),
        GoRoute(
          path: '/publishing',
          builder: (context, state) => _withTitle(
            'Independent Author & Publishing Support | Paper Pen Publishing House',
            PublishingPage(
              enquiryBag: _enquiryBag,
              siteConfig: _siteConfig,
              launcher: _launcher,
            ),
          ),
        ),
        GoRoute(
          path: '/contact',
          builder: (context, state) => _withTitle(
            'Contact & FAQ | Paper Pen Publishing House',
            ContactPage(
              communityRepository: _communityRepository,
              enquiryBag: _enquiryBag,
              siteConfig: _siteConfig,
              launcher: _launcher,
            ),
          ),
        ),
        GoRoute(
          path: '/privacy',
          builder: (context, state) => _withTitle(
            'Privacy Policy | Paper Pen Publishing House',
            PrivacyPolicyPage(
              enquiryBag: _enquiryBag,
              siteConfig: _siteConfig,
              launcher: _launcher,
            ),
          ),
        ),
        GoRoute(
          path: '/terms',
          builder: (context, state) => _withTitle(
            'Terms and Conditions | Paper Pen Publishing House',
            TermsConditionsPage(
              enquiryBag: _enquiryBag,
              siteConfig: _siteConfig,
              launcher: _launcher,
            ),
          ),
        ),
      ],
      errorBuilder: (context, state) => _withTitle(
        'Page Not Found | Paper Pen Publishing House',
        SiteShell(
          currentPath: state.uri.path,
          siteConfig: _siteConfig,
          enquiryBag: _enquiryBag,
          launcher: _launcher,
          body: SectionSurface(
            useCreamBackground: false,
            verticalPadding: 80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  eyebrow: 'Page Not Found',
                  title: 'We Could Not Find That Page.',
                  headingLevel: 1,
                  subtitle:
                      'The link you followed may have moved. Browse our curated books or return to the Paper Pen Publishing House homepage.',
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton(
                      onPressed: () => context.go('/'),
                      child: const Text('Return to Homepage'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.go('/books'),
                      child: const Text('Explore Books'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _withTitle(String title, Widget child) {
    return Title(
      title: title,
      color: AppColors.deepBurgundy,
      child: child,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _enquiryBag.dispose();
    _homeViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Paper Pen Publishing House',
      theme: AppTheme.lightTheme,
      highContrastTheme: AppTheme.highContrastLightTheme,
      routerConfig: _router,
    );
  }
}
