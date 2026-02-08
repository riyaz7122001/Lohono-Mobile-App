/// SearchParams - holds the current search/filter/sort state
/// Used to build query parameters for GET /v1/villas/availability
class SearchParams {
  final String destination;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final int? guests;
  final String sort; // 'popularity', 'avg_price_per_night'
  final String order; // 'asc', 'desc'
  final int page;
  final int limit;
  // Filter fields
  final double? minPrice;
  final double? maxPrice;
  final int? minBedrooms;
  final List<String> selectedTags;

  SearchParams({
    this.destination = '',
    this.checkIn,
    this.checkOut,
    this.guests,
    this.sort = 'popularity',
    this.order = 'desc',
    this.page = 1,
    this.limit = 10,
    this.minPrice,
    this.maxPrice,
    this.minBedrooms,
    this.selectedTags = const [],
  });

  /// Number of nights in the stay window [check_in, check_out)
  int? get nights {
    if (checkIn != null && checkOut != null) {
      return checkOut!.difference(checkIn!).inDays;
    }
    return null;
  }

  bool get hasDates => checkIn != null && checkOut != null;

  bool get hasFilters =>
      minPrice != null ||
      maxPrice != null ||
      minBedrooms != null ||
      selectedTags.isNotEmpty;

  /// Create a copy with some fields updated
  SearchParams copyWith({
    String? destination,
    DateTime? checkIn,
    DateTime? checkOut,
    int? guests,
    String? sort,
    String? order,
    int? page,
    int? limit,
    double? minPrice,
    double? maxPrice,
    int? minBedrooms,
    List<String>? selectedTags,
    bool clearDates = false,
    bool clearGuests = false,
    bool clearFilters = false,
  }) {
    return SearchParams(
      destination: destination ?? this.destination,
      checkIn: clearDates ? null : (checkIn ?? this.checkIn),
      checkOut: clearDates ? null : (checkOut ?? this.checkOut),
      guests: clearGuests ? null : (guests ?? this.guests),
      sort: sort ?? this.sort,
      order: order ?? this.order,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      minPrice: clearFilters ? null : (minPrice ?? this.minPrice),
      maxPrice: clearFilters ? null : (maxPrice ?? this.maxPrice),
      minBedrooms: clearFilters ? null : (minBedrooms ?? this.minBedrooms),
      selectedTags: clearFilters ? [] : (selectedTags ?? this.selectedTags),
    );
  }

  /// Convert to API query parameters
  Map<String, String> toQueryParams() {
    final params = <String, String>{
      'sort': sort,
      'order': order,
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (checkIn != null) {
      params['check_in'] =
          '${checkIn!.year}-${checkIn!.month.toString().padLeft(2, '0')}-${checkIn!.day.toString().padLeft(2, '0')}';
    }
    if (checkOut != null) {
      params['check_out'] =
          '${checkOut!.year}-${checkOut!.month.toString().padLeft(2, '0')}-${checkOut!.day.toString().padLeft(2, '0')}';
    }
    return params;
  }
}
