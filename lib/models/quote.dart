/// NightlyRate - represents a single night's pricing
/// Maps to each item in the nightly_breakdown array from the Quote API
class NightlyRate {
  final DateTime date;
  final double rate;
  final bool isAvailable;

  NightlyRate({
    required this.date,
    required this.rate,
    required this.isAvailable,
  });

  factory NightlyRate.fromJson(Map<String, dynamic> json) {
    return NightlyRate(
      date: DateTime.parse(json['date'] as String),
      rate: (json['rate'] as num).toDouble(),
      isAvailable: json['is_available'] as bool,
    );
  }
}

/// Quote model - represents the full pricing quote for a villa
/// Maps to GET /v1/villas/{villa_id}/quote response
class Quote {
  final int villaId;
  final String villaName;
  final String villaLocation;
  final DateTime checkIn;
  final DateTime checkOut;
  final int nights;
  final bool isAvailable;
  final List<NightlyRate> nightlyBreakdown;
  final double subtotal;
  final double gstRate;
  final double gst;
  final double total;

  Quote({
    required this.villaId,
    required this.villaName,
    required this.villaLocation,
    required this.checkIn,
    required this.checkOut,
    required this.nights,
    required this.isAvailable,
    required this.nightlyBreakdown,
    required this.subtotal,
    required this.gstRate,
    required this.gst,
    required this.total,
  });

  factory Quote.fromJson(Map<String, dynamic> json) {
    final villa = json['villa'] as Map<String, dynamic>;
    return Quote(
      villaId: villa['id'] as int,
      villaName: villa['name'] as String,
      villaLocation: villa['location'] as String,
      checkIn: DateTime.parse(json['check_in'] as String),
      checkOut: DateTime.parse(json['check_out'] as String),
      nights: json['nights'] as int,
      isAvailable: json['is_available'] as bool,
      nightlyBreakdown: (json['nightly_breakdown'] as List<dynamic>)
          .map((e) => NightlyRate.fromJson(e as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      gstRate: (json['gst_rate'] as num).toDouble(),
      gst: (json['gst'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
    );
  }
}
