import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paper_pen_publishing_house/app/paper_pen_app.dart';
import 'package:paper_pen_publishing_house/data/services/external_launcher_service.dart';

class _RecordingLauncherService extends ExternalLauncherService {
  final List<Uri> launchedUris = [];

  @override
  Future<bool> openUri(Uri uri) async {
    launchedUris.add(uri);
    return true;
  }
}

void main() {
  testWidgets('Homepage renders full Paper Pen Publishing House experience on desktop', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final launcher = _RecordingLauncherService();
    await tester.pumpWidget(PaperPenApp(launcher: launcher));
    await tester.pumpAndSettle();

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
  });

  testWidgets('Homepage adapts cleanly to narrow mobile viewport without overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PaperPenApp());
    await tester.pumpAndSettle();

    expect(find.text('Good Books Shouldn\'t Be a Luxury.'), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
  });

  testWidgets('Books page filters by search query and navigates cleanly', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final launcher = _RecordingLauncherService();
    await tester.pumpWidget(
      PaperPenApp(launcher: launcher, initialLocation: '/books'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Explore Books Across Every Genre.'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField).first,
      'Silent Patient',
    );
    await tester.pumpAndSettle();

    expect(find.text('Showing 1 curated title'), findsOneWidget);
    expect(find.text('The Silent Patient'), findsOneWidget);

    await tester.tap(find.text('Enquire').first);
    await tester.pump();
    expect(launcher.launchedUris, hasLength(1));
    expect(launcher.launchedUris.single.host, 'wa.me');
    expect(launcher.launchedUris.single.queryParameters['text'], contains('The Silent Patient'));
  });

  testWidgets('Secondary publishing route states ₹499 service transparently', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PaperPenApp(initialLocation: '/publishing'));
    await tester.pumpAndSettle();

    expect(find.text('Support for Independent Authors.'), findsOneWidget);
    expect(find.textContaining('₹499'), findsAtLeastNWidgets(1));
    expect(find.textContaining('terms and conditions'), findsAtLeastNWidgets(1));
  });
}
