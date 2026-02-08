/// Villa model - represents a villa from the API
/// Maps to the `villas` table in the database
class Villa {
  final int id;
  final String name;
  final String location;
  final String microLocation; // e.g., "Assagaon, Goa"
  final double rating;
  final int reviewCount;
  final int maxGuests;
  final int bedrooms;
  final int bathrooms;
  final int pools;
  final List<String> tags; // e.g., ["Pet-friendly", "Event-friendly"]
  final List<String> images; // List of image URLs
  final int? nights; // computed from API
  final double? subtotal; // computed from API
  final double? avgPricePerNight; // computed from API

  Villa({
    required this.id,
    required this.name,
    required this.location,
    this.microLocation = '',
    this.rating = 0.0,
    this.reviewCount = 0,
    this.maxGuests = 2,
    this.bedrooms = 1,
    this.bathrooms = 1,
    this.pools = 0,
    this.tags = const [],
    this.images = const [],
    this.nights,
    this.subtotal,
    this.avgPricePerNight,
  });

  /// Factory constructor from API JSON response
  /// Maps to GET /v1/villas/availability response
  factory Villa.fromJson(Map<String, dynamic> json) {
    return Villa(
      id: json['id'] as int,
      name: json['name'] as String,
      location: json['location'] as String,
      microLocation: json['micro_location'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: json['review_count'] as int? ?? 0,
      maxGuests: json['max_guests'] as int? ?? 2,
      bedrooms: json['bedrooms'] as int? ?? 1,
      bathrooms: json['bathrooms'] as int? ?? 1,
      pools: json['pools'] as int? ?? 0,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      images: (json['images'] as List<dynamic>?)?.cast<String>() ?? [],
      nights: json['nights'] as int?,
      subtotal: (json['subtotal'] as num?)?.toDouble(),
      avgPricePerNight: (json['avg_price_per_night'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'micro_location': microLocation,
      'rating': rating,
      'review_count': reviewCount,
      'max_guests': maxGuests,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'pools': pools,
      'tags': tags,
      'images': images,
      'nights': nights,
      'subtotal': subtotal,
      'avg_price_per_night': avgPricePerNight,
    };
  }
}
