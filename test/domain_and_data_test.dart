import 'package:flutter_test/flutter_test.dart';
import 'package:paper_pen_publishing_house/data/repositories/catalog_repository.dart';
import 'package:paper_pen_publishing_house/data/repositories/community_repository.dart';
import 'package:paper_pen_publishing_house/data/repositories/events_repository.dart';
import 'package:paper_pen_publishing_house/data/repositories/gallery_repository.dart';
import 'package:paper_pen_publishing_house/data/repositories/site_config_repository.dart';
import 'package:paper_pen_publishing_house/data/services/asset_json_service.dart';
import 'package:paper_pen_publishing_house/domain/models/book.dart';
import 'package:paper_pen_publishing_house/domain/use_cases/filter_books_use_case.dart';
import 'package:paper_pen_publishing_house/ui/core/state/enquiry_bag_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Book domain & truthfulness checks', () {
    test('verifiedDiscountPercent is null unless both MRP and selling price exist', () {
      const unverified = Book(
        id: 'test-1',
        title: 'Test Title',
        primaryGenre: BookGenre.fiction,
        genres: [BookGenre.fiction],
        language: 'English',
      );
      expect(unverified.hasVerifiedPricing, isFalse);
      expect(unverified.verifiedDiscountPercent, isNull);
      expect(unverified.isConfirmedAvailable, isFalse);
      expect(unverified.availabilityStatus, BookAvailabilityStatus.enquire);

      const verified = Book(
        id: 'test-2',
        title: 'Verified Book',
        primaryGenre: BookGenre.selfHelp,
        genres: [BookGenre.selfHelp],
        language: 'English',
        originalMrp: 500,
        sellingPrice: 200,
        availabilityStatus: BookAvailabilityStatus.confirmedInStock,
      );
      expect(verified.hasVerifiedPricing, isTrue);
      expect(verified.verifiedDiscountPercent, 60);
      expect(verified.isConfirmedAvailable, isTrue);
    });

    test('FilterBooksUseCase filters by query, genre, language and collection', () {
      const useCase = FilterBooksUseCase();
      const books = [
        Book(
          id: 'b1',
          title: 'The Silent Patient',
          author: 'Alex Michaelides',
          primaryGenre: BookGenre.thrillerMystery,
          genres: [BookGenre.thrillerMystery, BookGenre.psychology],
          language: 'English',
          collectionTags: [BookCollectionTag.thrillerPicks],
        ),
        Book(
          id: 'b2',
          title: 'Bengali Literary Collections',
          primaryGenre: BookGenre.bengaliBooks,
          genres: [BookGenre.bengaliBooks, BookGenre.literature],
          language: 'Bengali',
          collectionTags: [BookCollectionTag.bengaliEditions],
        ),
      ];

      expect(
        useCase.execute(
          books,
          const BookFilterCriteria(genre: BookGenre.psychology),
        ),
        hasLength(1),
      );
      expect(
        useCase.execute(
          books,
          const BookFilterCriteria(language: 'Bengali'),
        ).single.id,
        'b2',
      );
      expect(
        useCase.execute(
          books,
          const BookFilterCriteria(searchQuery: 'michaelides'),
        ).single.id,
        'b1',
      );
    });
  });

  group('EnquiryBagController', () {
    test('builds structured WhatsApp message with selected books', () {
      final bag = EnquiryBagController();
      const book = Book(
        id: 'alchemist',
        title: 'The Alchemist',
        author: 'Paulo Coelho',
        primaryGenre: BookGenre.fiction,
        genres: [BookGenre.fiction],
        language: 'English',
      );
      bag.addBook(book);
      bag.increment(book.id);

      expect(bag.totalCount, 2);
      final msg = bag.buildCombinedWhatsappMessage(
        readerName: 'Rituparna',
        city: 'Cooch Behar',
      );
      expect(msg, contains('Rituparna'));
      expect(msg, contains('Cooch Behar'));
      expect(msg, contains('The Alchemist — Paulo Coelho (Qty: 2)'));
    });
  });

  group('Repository asset integrity checks', () {
    final jsonService = AssetJsonService();

    test('books.json contains curated books with zero unverified prices or stock claims', () async {
      final repo = BookCatalogRepository(jsonService: jsonService);
      final snapshot = await repo.getCatalog();

      expect(snapshot.books.length, greaterThanOrEqualTo(30));
      for (final book in snapshot.books) {
        expect(book.isConfirmedAvailable, isFalse);
        expect(book.originalMrp, isNull);
        expect(book.sellingPrice, isNull);
        expect(book.isbn, isNull);
      }
    });

    test('events.json contains no unconfirmed upcoming dates and lists North Bengal fairs', () async {
      final repo = BookFairRepository(jsonService: jsonService);
      final schedule = await repo.getSchedule();

      expect(schedule.upcomingEvents, isEmpty);
      expect(schedule.historyEvents.map((e) => e.city), containsAll([
        'Cooch Behar',
        'Dinhata',
        'Alipurduar',
      ]));
    });

    test('community.json contains zero fabricated testimonials and all 10 FAQs', () async {
      final repo = CommunityRepository(jsonService: jsonService);
      final community = await repo.getCommunityData();

      expect(community.testimonials, isEmpty);
      expect(community.faqs, hasLength(10));
    });

    test('site_config.json preserves verified brand, founder story & official Instagram', () async {
      final repo = SiteConfigRepository(jsonService: jsonService);
      final cfg = await repo.getConfig();

      expect(cfg.brandName, 'Paper Pen Publishing House');
      expect(cfg.founder, 'Sayan Banik');
      expect(cfg.founderRole, 'Software Engineer & Author');
      expect(
        cfg.founderInstagramUrl,
        'https://www.instagram.com/sayanbanikauthor/',
      );
      expect(cfg.coFounder, 'Rahul Kumar Routh');
      expect(cfg.establishedYear, 2022);
      expect(cfg.phoneDisplay, '+91 8768412832');
      expect(cfg.email, 'sayanbanikcob@gmail.com');
      expect(cfg.hasPermanentPhysicalStore, isFalse);
      expect(cfg.onlineCheckoutEnabled, isFalse);
      expect(cfg.hasConfirmedInstagram, isTrue);
      expect(
        cfg.instagramUrl,
        'https://www.instagram.com/paper_pen_publishing_house/',
      );
      expect(cfg.hasConfirmedFounderInstagram, isTrue);
      expect(cfg.hasConfirmedFacebook, isFalse);
      expect(cfg.publishingStartingPriceInr, 499);
    });

    test('gallery.json loads all 17 book fair gallery photographs', () async {
      final repo = GalleryRepository(jsonService: jsonService);
      final gallery = await repo.getGallery();

      expect(gallery.photos, hasLength(17));
      expect(
        gallery.photos.first.assetPath,
        'assets/images/gallery/fair_gallery_01.jpg',
      );
      expect(
        gallery.photos.last.assetPath,
        'assets/images/gallery/fair_gallery_17.jpg',
      );
    });
  });
}
