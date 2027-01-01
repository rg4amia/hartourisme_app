import '../domain/host_listing.dart';

typedef Json = Map<String, dynamic>;

HostListing hostListingFrom(Json body) => hostListing(body['data'] as Json);

HostListing hostListing(Json json) {
  final address = json['address'] as Json;
  return HostListing(
    id: json['id'] as String,
    status: switch (json['status']) {
      'approved' => ListingStatus.approved,
      'pending' => ListingStatus.pending,
      'rejected' => ListingStatus.rejected,
      _ => ListingStatus.draft,
    },
    isActive: json['is_active'] as bool,
    moderationNotes: json['moderation_notes'] as String?,
    missing: {
      for (final item in json['missing'] as List)
        switch (item) {
          'title' => MissingItem.title,
          'price_per_night' => MissingItem.price,
          'address' => MissingItem.address,
          'position' => MissingItem.position,
          'photos' => MissingItem.photos,
          _ => MissingItem.description,
        },
    },
    presentation: PresentationSection(
      title: json['title'] as String,
      description: json['description'] as String,
      propertyType: json['property_type'] as String,
      roomType: json['room_type'] as String,
    ),
    place: PlaceSection(
      streetAddress: address['street_address'] as String? ?? '',
      district: address['district'] as String? ?? '',
      commune: address['commune'] as String? ?? '',
      city: address['city'] as String? ?? '',
      latitude: (address['latitude'] as num?)?.toDouble(),
      longitude: (address['longitude'] as num?)?.toDouble(),
    ),
    pricing: PricingSection(
      maxGuests: json['max_guests'] as int,
      bedrooms: json['bedrooms'] as int,
      beds: json['beds'] as int,
      bathrooms: json['bathrooms'] as int,
      pricePerNight: json['price_per_night'] as int,
      cleaningFee: json['cleaning_fee'] as int,
      securityDeposit: json['security_deposit'] as int,
      minimumNights: json['minimum_nights'] as int,
    ),
    comfort: ComfortSection(
      amenityIds: Set<String>.from(json['amenity_ids'] as List),
      houseRules: json['house_rules'] as String? ?? '',
      cancellationPolicy: json['cancellation_policy'] as String,
      instantBook: json['instant_book'] as bool,
    ),
    photos: [
      for (final photo in json['photos'] as List)
        ListingPhoto(
          (photo as Json)['id'] as String,
          photo['thumbnail_url'] as String?,
        ),
    ],
  );
}

String? _orNull(String text) => text.trim().isEmpty ? null : text.trim();

Json sectionJson(ListingSection section) => switch (section) {
  PresentationSection() => {
    'title': section.title.trim(),
    'description': section.description.trim(),
    'property_type': section.propertyType,
    'room_type': section.roomType,
  },
  PlaceSection(:final latitude, :final longitude) => {
    'address': {
      'street_address': section.streetAddress.trim(),
      'district': _orNull(section.district),
      'commune': _orNull(section.commune),
      'city': section.city.trim(),
      if (latitude != null && longitude != null) ...{
        'latitude': latitude,
        'longitude': longitude,
      },
    },
  },
  PricingSection() => {
    'max_guests': section.maxGuests,
    'bedrooms': section.bedrooms,
    'beds': section.beds,
    'bathrooms': section.bathrooms,
    'price_per_night': section.pricePerNight,
    'cleaning_fee': section.cleaningFee,
    'security_deposit': section.securityDeposit,
    'minimum_nights': section.minimumNights,
  },
  ComfortSection() => {
    'amenity_ids': section.amenityIds.toList(),
    'house_rules': _orNull(section.houseRules),
    'cancellation_policy': section.cancellationPolicy,
    'instant_book': section.instantBook,
  },
};
