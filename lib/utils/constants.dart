import 'package:intl/intl.dart';

/// App-wide constants
class AppConstants {
  static const List<String> locations = [
    'Goa',
    'Lonavala',
    'Alibaug',
    'Coorg',
  ];

  static const List<String> allTags = [
    'Pet-friendly',
    'Event-friendly',
    'Senior-friendly',
    'Kid-friendly',
    'Couple-friendly',
    'Pool Villa',
    'Beachfront',
    'Mountain View',
  ];

  static const List<String> sortOptions = [
    'Popularity',
    'Price: Low to High',
    'Price: High to Low',
  ];

  /// Maps sort display name to API sort + order values
  static Map<String, Map<String, String>> sortApiMap = {
    'Popularity': {'sort': 'popularity', 'order': 'desc'},
    'Price: Low to High': {'sort': 'avg_price_per_night', 'order': 'asc'},
    'Price: High to Low': {'sort': 'avg_price_per_night', 'order': 'desc'},
  };

  static const double gstRate = 0.18;
}

/// Formatting utilities
class Formatters {
  static final _currencyFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final _dateFormat = DateFormat('dd MMM');
  static final _dateFormatFull = DateFormat('dd MMM yyyy');
  static final _dateFormatApi = DateFormat('yyyy-MM-dd');

  /// Format amount as Indian currency: ₹40,000
  static String currency(double amount) {
    return _currencyFormat.format(amount);
  }

  /// Short date: "10 Jan"
  static String dateShort(DateTime date) {
    return _dateFormat.format(date);
  }

  /// Full date: "10 Jan 2025"
  static String dateFull(DateTime date) {
    return _dateFormatFull.format(date);
  }

  /// API format: "2025-01-10"
  static String dateApi(DateTime date) {
    return _dateFormatApi.format(date);
  }

  /// Format rating: "4.8"
  static String rating(double value) {
    return value.toStringAsFixed(1);
  }

  /// Format stay dates summary: "10 Jan - 13 Jan"
  static String stayDates(DateTime checkIn, DateTime checkOut) {
    return '${dateShort(checkIn)} - ${dateShort(checkOut)}';
  }
}
