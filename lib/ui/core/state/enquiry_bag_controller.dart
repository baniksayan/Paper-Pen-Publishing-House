import 'package:flutter/foundation.dart';

import 'package:paper_pen_publishing_house/domain/models/book.dart';

/// Item saved inside a reader's WhatsApp Enquiry List (future-ready cart model).
class EnquiryBagItem {
  /// Creates an [EnquiryBagItem].
  const EnquiryBagItem({
    required this.book,
    this.quantity = 1,
  });

  final Book book;
  final int quantity;

  /// Returns a copy with updated [quantity].
  EnquiryBagItem copyWith({int? quantity}) => EnquiryBagItem(
        book: book,
        quantity: quantity ?? this.quantity,
      );
}

/// Manages selected titles for WhatsApp stock & fair price enquiries,
/// structured to evolve seamlessly into an online shopping cart when enabled.
class EnquiryBagController extends ChangeNotifier {
  final Map<String, EnquiryBagItem> _items = <String, EnquiryBagItem>{};

  /// Unmodifiable list of current enquiry selections.
  List<EnquiryBagItem> get items => List<EnquiryBagItem>.unmodifiable(_items.values);

  /// Total number of requested copies across all selected titles.
  int get totalCount =>
      _items.values.fold<int>(0, (sum, item) => sum + item.quantity);

  /// Whether [bookId] is already in the reader's enquiry list.
  bool contains(String bookId) => _items.containsKey(bookId);

  /// Toggles presence of [book] in the enquiry list.
  void toggleBook(Book book) {
    if (_items.containsKey(book.id)) {
      _items.remove(book.id);
    } else {
      _items[book.id] = EnquiryBagItem(book: book);
    }
    notifyListeners();
  }

  /// Adds [book] (or increments quantity if already present).
  void addBook(Book book) {
    final existing = _items[book.id];
    if (existing == null) {
      _items[book.id] = EnquiryBagItem(book: book);
    } else {
      _items[book.id] = existing.copyWith(quantity: existing.quantity + 1);
    }
    notifyListeners();
  }

  /// Increments requested quantity for [bookId].
  void increment(String bookId) {
    final existing = _items[bookId];
    if (existing == null) return;
    _items[bookId] = existing.copyWith(quantity: existing.quantity + 1);
    notifyListeners();
  }

  /// Decrements quantity for [bookId] or removes it when reaching zero.
  void decrement(String bookId) {
    final existing = _items[bookId];
    if (existing == null) return;
    if (existing.quantity <= 1) {
      _items.remove(bookId);
    } else {
      _items[bookId] = existing.copyWith(quantity: existing.quantity - 1);
    }
    notifyListeners();
  }

  /// Removes [bookId] from the enquiry list.
  void remove(String bookId) {
    if (_items.remove(bookId) != null) {
      notifyListeners();
    }
  }

  /// Clears all selected enquiry items.
  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }

  /// Formats a concise WhatsApp enquiry message listing all selected books.
  String buildCombinedWhatsappMessage({String? readerName, String? city}) {
    if (_items.isEmpty) {
      return 'Hello Paper Pen Publishing House! I would like to enquire about book availability and upcoming book fair schedules in North Bengal.';
    }
    final buffer = StringBuffer('Hello Paper Pen Publishing House!');
    if (readerName != null && readerName.trim().isNotEmpty) {
      buffer.write(' My name is ${readerName.trim()}');
      if (city != null && city.trim().isNotEmpty) {
        buffer.write(' from ${city.trim()}');
      }
      buffer.write('.');
    }
    buffer.writeln(
      '\n\nI would like to check current availability and fair pricing for:',
    );
    var idx = 1;
    for (final entry in _items.values) {
      final authorPart = entry.book.author != null
          ? ' — ${entry.book.author}'
          : '';
      final qtyPart = entry.quantity > 1 ? ' (Qty: ${entry.quantity})' : '';
      buffer.writeln('$idx. ${entry.book.title}$authorPart$qtyPart');
      idx++;
    }
    buffer.write('\nPlease let me know what copies are currently available.');
    return buffer.toString();
  }
}
