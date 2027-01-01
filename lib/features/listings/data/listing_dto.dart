import '../domain/listing.dart';
import '../domain/search_filters.dart';

typedef Json = Map<String, dynamic>;

Json _data(Json body) => body['data'] as Json;

String _day(DateTime date) => date.toIso8601String().substring(0, 10);

Json searchQuery(SearchFilters filters, int page) => {
  'page': page,
  if (filters.destination.isNotEmpty) 'destination': filters.destination,
  if ((filters.checkIn, filters.checkOut) case (
    final checkIn?,
    final checkOut?,
  )) ...{
    'check_in': _day(checkIn),
    'check_out': _day(checkOut),
  },
  if (filters.guests > 1) 'guests': filters.guests,
  'max_price': ?filters.maxPrice,
  'property_type': ?filters.propertyType,
  if (filters.amenityIds.isNotEmpty) 'amenity_ids': filters.amenityIds.toList(),
  if (filters.sort != ListingSort.recommended)
    'sort': filters.sort == ListingSort.cheapest ? 'price_asc' : 'price_desc',
};

ListingPage listingPage(Json body) {
  final meta = body['meta'] as Json;
  return ListingPage(
    [for (final item in body['data'] as List) _summary(item as Json)],
    total: meta['total'] as int,
    hasMore: (meta['current_page'] as int) < (meta['last_page'] as int),
  );
}

ListingSummary _summary(Json json) => ListingSummary(
  id: json['id'] as String,
  title: json['title'] as String,
  typeLabel: json['property_type_label'] as String,
  place: [
    json['commune'],
    json['city'],
  ].whereType<String>().where((part) => part.isNotEmpty).join(', '),
  position: switch ((json['latitude'], json['longitude'])) {
    (final num latitude, final num longitude) => (
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
    ),
    _ => null,
  },
  pricePerNight: json['price_per_night'] as int,
  maxGuests: json['max_guests'] as int,
  bedrooms: json['bedrooms'] as int,
  rating: (json['average_rating'] as num?)?.toDouble(),
  reviewCount: json['review_count'] as int,
  hasTour: json['has_tour'] as bool,
  thumbnailUrl: json['thumbnail_url'] as String?,
);

Listing listing(Json body) {
  final json = _data(body);
  final host = json['host'] as Json;
  return Listing(
    summary: _summary(json),
    description: json['description'] as String,
    roomTypeLabel: json['room_type_label'] as String,
    beds: json['beds'] as int,
    bathrooms: json['bathrooms'] as int,
    cleaningFee: json['cleaning_fee'] as int,
    securityDeposit: json['security_deposit'] as int,
    minimumNights: json['minimum_nights'] as int,
    checkInTime: json['check_in_time'] as String?,
    checkOutTime: json['check_out_time'] as String?,
    cancellationLabel: json['cancellation_policy_label'] as String,
    houseRules: json['house_rules'] as String?,
    amenities: List<String>.from(json['amenities'] as List),
    photoUrls: List<String>.from(json['photos'] as List),
    hostFirstName: host['first_name'] as String?,
    hostIsVerified: host['is_verified'] as bool,
  );
}

Availability availabilityFrom(Json body) {
  final json = _data(body);
  return Availability(
    from: DateTime.parse(json['from'] as String),
    to: DateTime.parse(json['to'] as String),
    unavailableNights: {
      for (final night in json['unavailable_nights'] as List)
        DateTime.parse(night as String),
    },
  );
}

ListingOptions optionsFrom(Json body) {
  final json = _data(body);
  List<Choice> choices(String key) => [
    for (final item in json[key] as List)
      Choice((item as Json)['value'] as String, item['label'] as String),
  ];
  return ListingOptions(
    propertyTypes: choices('property_types'),
    roomTypes: choices('room_types'),
    cancellationPolicies: choices('cancellation_policies'),
    amenities: choices('amenities'),
    destinations: List<String>.from(json['destinations'] as List),
  );
}
