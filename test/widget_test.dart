import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paper_pen_publishing_house/app/paper_pen_app.dart';
import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';
import 'package:paper_pen_publishing_house/ui/core/theme/app_theme.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/literary_loading_view.dart';
import 'package:paper_pen_publishing_house/ui/core/widgets/platform_adaptive_dropdown.dart';

class _RecordingLauncherService extends ExternalLauncherService {
  final List<Uri> launchedUris = [];

  @override
  Future<bool> openUri(Uri uri) async {
    launchedUris.add(uri);
    return true;
  }
}

Future<void> _pumpUntilSettled(WidgetTester tester) async {
  // Allow platform asset bundle futures to resolve across microtasks and frames.
  for (var i = 0; i < 30; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 40));
    if (find.byType(LiteraryLoadingView).evaluate().isEmpty) {
      break;
    }
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Homepage renders full Paper Pen Publishing House experience on desktop',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final launcher = _RecordingLauncherService();
      await tester.pumpWidget(PaperPenApp(launcher: launcher));
      await _pumpUntilSettled(tester);

      expect(find.text('Paper Pen Publishing House'), findsAtLeastNWidgets(1));
      expect(find.text('Good Books Shouldn\'t Be a Luxury.'), findsOneWidget);
      expect(find.text('Explore Books'), findsAtLeastNWidgets(1));
      expect(find.text('Discover Our Book Fairs'), findsOneWidget);
      expect(
        find.text('More Than Books. A Community of Readers.'),
        findsOneWidget,
      );
      expect(find.text('Read More. Spend Less.'), findsOneWidget);
      expect(find.text('Meet Us Where Stories Come Alive.'), findsOneWidget);
      expect(
        find.text('Every Book Deserves a Little Something Extra.'),
        findsOneWidget,
      );
      expect(
        find.text('Built Around Readers, Inspired by Stories.'),
        findsOneWidget,
      );
      expect(find.text('Let\'s Talk Books.'), findsOneWidget);
      expect(
        find.textContaining('Software Engineer & Author'),
        findsAtLeastNWidgets(1),
      );
      expect(
        find.textContaining('@paper_pen_publishing_house'),
        findsAtLeastNWidgets(1),
      );
      expect(
        find.textContaining('@sayanbanikauthor'),
        findsAtLeastNWidgets(1),
      );
      expect(
        find.text('Book Fair Stall Photo Gallery (17 Photos)'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Homepage adapts cleanly to narrow mobile viewport without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const PaperPenApp());
      await _pumpUntilSettled(tester);

      expect(find.text('Good Books Shouldn\'t Be a Luxury.'), findsOneWidget);
      expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'Books page filters by search query and launches WhatsApp enquiry',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final launcher = _RecordingLauncherService();
      await tester.pumpWidget(
        PaperPenApp(launcher: launcher, initialLocation: '/books'),
      );
      await _pumpUntilSettled(tester);

      expect(find.text('Explore Books Across Every Genre.'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField).first,
        'Silent Patient',
      );
      await tester.pumpAndSettle();

      expect(find.text('Showing 1 curated title'), findsOneWidget);
      expect(find.text('The Silent Patient'), findsNWidgets(2));

      // Scroll to the card actions, toggle book into Enquiry List, and tap Enquire.
      final bookmarkFinder = find.byIcon(Icons.bookmark_add_outlined).first;
      await tester.ensureVisible(bookmarkFinder);
      await tester.pumpAndSettle();
      await tester.tap(bookmarkFinder);
      await tester.pump();
      expect(find.text('Enquiry List (1)'), findsOneWidget);

      final enquireFinder = find.text('Enquire').first;
      await tester.ensureVisible(enquireFinder);
      await tester.pumpAndSettle();
      await tester.tap(enquireFinder);
      await tester.pump();
      expect(launcher.launchedUris, hasLength(1));
      expect(launcher.launchedUris.single.host, 'wa.me');
      expect(
        launcher.launchedUris.single.queryParameters['text'],
        contains('The Silent Patient'),
      );

      // Tap book card preview to open Book Detail Modal cleanly in debug mode.
      final detailFinder = find.text('The Silent Patient').last;
      await tester.ensureVisible(detailFinder);
      await tester.pumpAndSettle();
      await tester.tap(detailFinder);
      await tester.pumpAndSettle();
      expect(find.text('Open Book Page →'), findsOneWidget);
      await tester.tap(find.byTooltip('Close book details'));
      await tester.pumpAndSettle();

      // Open Enquiry List dialog cleanly in debug mode.
      await tester.tap(find.text('Enquiry List (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Your Book Enquiry List'), findsOneWidget);
      await tester.tap(find.byTooltip('Close enquiry list'));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Clicking any Book Fair Gallery photo opens lightbox without assertion errors',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const PaperPenApp(
          key: ValueKey('fairs-gallery'),
          initialLocation: '/fairs',
        ),
      );
      await _pumpUntilSettled(tester);

      final firstPhotoTile = find.bySemanticsLabel(
        RegExp(r'^Open book fair photo 1 of 17:'),
      );
      await tester.ensureVisible(firstPhotoTile);
      await tester.pumpAndSettle();
      await tester.tap(firstPhotoTile);
      await tester.pumpAndSettle();

      expect(find.textContaining('1 / 17'), findsOneWidget);
      await tester.tap(find.byTooltip('Next photo'));
      await tester.pumpAndSettle();
      expect(find.textContaining('2 / 17'), findsOneWidget);
      await tester.tap(find.byTooltip('Close gallery viewer'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Book fair, story, contact, legal, and publishing routes render cleanly',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const PaperPenApp(initialLocation: '/publishing'));
      await _pumpUntilSettled(tester);
      expect(find.text('Support for Independent Authors.'), findsOneWidget);
      expect(find.textContaining('₹499'), findsAtLeastNWidgets(1));
      expect(
        find.textContaining('terms and conditions'),
        findsAtLeastNWidgets(1),
      );

      await tester.pumpWidget(
        const PaperPenApp(key: ValueKey('fairs'), initialLocation: '/fairs'),
      );
      await _pumpUntilSettled(tester);
      expect(find.text('Cooch Behar Book Fair'), findsOneWidget);
      expect(find.text('Dinhata Book Fair'), findsOneWidget);
      expect(find.text('Alipurduar Book Fair'), findsOneWidget);

      await tester.pumpWidget(
        const PaperPenApp(key: ValueKey('story'), initialLocation: '/story'),
      );
      await _pumpUntilSettled(tester);
      expect(
        find.text('Bringing Books Closer to the People Who Love Them.'),
        findsOneWidget,
      );

      await tester.pumpWidget(
        const PaperPenApp(key: ValueKey('contact'), initialLocation: '/contact'),
      );
      await _pumpUntilSettled(tester);
      expect(find.text('Let\'s Talk Books.'), findsOneWidget);

      await tester.pumpWidget(
        const PaperPenApp(key: ValueKey('privacy'), initialLocation: '/privacy'),
      );
      await _pumpUntilSettled(tester);
      expect(find.text('Privacy Policy'), findsAtLeastNWidgets(1));

      await tester.pumpWidget(
        const PaperPenApp(key: ValueKey('terms'), initialLocation: '/terms'),
      );
      await _pumpUntilSettled(tester);
      expect(find.text('Terms and Conditions'), findsAtLeastNWidgets(1));
    },
  );

  testWidgets(
    'Routes satisfy WCAG contrast, tap target, and label accessibility guidelines',
    (tester) async {
      final handle = tester.ensureSemantics();

      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      try {
        for (final route in [
          '/',
          '/books',
          '/fairs',
          '/story',
          '/publishing',
          '/contact',
        ]) {
          await tester.pumpWidget(
            PaperPenApp(key: ValueKey('a11y-$route'), initialLocation: route),
          );
          await _pumpUntilSettled(tester);

          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }
      } finally {
        handle.dispose();
      }
    },
  );

  testWidgets(
    'Homepage and Books page render cleanly on mobile at 2.0x text scale',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(() {
        tester.platformDispatcher.clearTextScaleFactorTestValue();
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const PaperPenApp(key: ValueKey('scale-home'), initialLocation: '/'),
      );
      await _pumpUntilSettled(tester);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        const PaperPenApp(
          key: ValueKey('scale-books'),
          initialLocation: '/books',
        ),
      );
      await _pumpUntilSettled(tester);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'PlatformAdaptiveDropdown adapts across iOS, macOS, Android, and Windows',
    (tester) async {
      String selected = 'a';
      const opts = [
        AdaptiveDropdownOption(value: 'a', label: 'Featured'),
        AdaptiveDropdownOption(value: 'b', label: 'Title (A–Z)'),
      ];

      // 1. iOS / iPadOS -> CupertinoActionSheet
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('platform-ios'),
          theme: AppTheme.lightTheme.copyWith(platform: TargetPlatform.iOS),
          home: Scaffold(
            body: PlatformAdaptiveDropdown<String>(
              label: 'Sort by',
              value: selected,
              options: opts,
              onChanged: (v) => selected = v,
            ),
          ),
        ),
      );
      expect(find.byIcon(CupertinoIcons.chevron_up_chevron_down), findsOneWidget);
      await tester.tap(find.text('Featured'));
      await tester.pumpAndSettle();
      expect(find.byType(CupertinoActionSheet), findsOneWidget);
      await tester.tap(find.text('Title (A–Z)'));
      await tester.pumpAndSettle();
      expect(selected, 'b');

      // 2. macOS -> NSPopUpButton-style PopupMenuButton
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('platform-macos'),
          theme: AppTheme.lightTheme.copyWith(platform: TargetPlatform.macOS),
          home: Scaffold(
            body: PlatformAdaptiveDropdown<String>(
              label: 'Sort by',
              value: selected,
              options: opts,
              onChanged: (v) => selected = v,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PopupMenuButton<String>), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.chevron_up_chevron_down), findsOneWidget);

      // 3. Android -> Material DropdownButtonFormField
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('platform-android'),
          theme: AppTheme.lightTheme.copyWith(platform: TargetPlatform.android),
          home: Scaffold(
            body: PlatformAdaptiveDropdown<String>(
              label: 'Sort by',
              value: selected,
              options: opts,
              onChanged: (v) => selected = v,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);

      // 4. Windows -> Windows-styled PopupMenuButton with keyboard_arrow_down
      await tester.pumpWidget(
        MaterialApp(
          key: const ValueKey('platform-windows'),
          theme: AppTheme.lightTheme.copyWith(platform: TargetPlatform.windows),
          home: Scaffold(
            body: PlatformAdaptiveDropdown<String>(
              label: 'Sort by',
              value: selected,
              options: opts,
              onChanged: (v) => selected = v,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsOneWidget);
    },
  );

  testWidgets(
    'Editorial LiteraryLoadingView replaces bare spinner and tab switching renders instantly from cache',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      // Cold frame shows branded LiteraryLoadingView skeleton, never a bare dot CircularProgressIndicator.
      await tester.pumpWidget(
        const PaperPenApp(key: ValueKey('loading-check'), initialLocation: '/books'),
      );
      expect(find.byType(LiteraryLoadingView), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.textContaining('Arranging curated shelves'), findsOneWidget);

      await _pumpUntilSettled(tester);
      expect(find.text('Showing 35 curated titles'), findsOneWidget);

      // Switching tabs after initial load must render immediately from cache without flashing LiteraryLoadingView.
      await tester.tap(find.text('Book Fairs').first);
      await tester.pump();
      expect(find.byType(LiteraryLoadingView), findsNothing);
      expect(find.text('Cooch Behar Book Fair'), findsOneWidget);
    },
  );

  testWidgets(
    'Ultra-narrow 360x780 mobile viewport renders header, gallery, and contact without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const PaperPenApp(key: ValueKey('mobile-360'), initialLocation: '/'),
      );
      await _pumpUntilSettled(tester);
      expect(find.text('Paper Pen Publishing House'), findsAtLeastNWidgets(1));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        const PaperPenApp(
          key: ValueKey('contact-360'),
          initialLocation: '/contact',
        ),
      );
      await _pumpUntilSettled(tester);
      expect(
        find.text('@paper_pen_publishing_house'),
        findsAtLeastNWidgets(1),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
