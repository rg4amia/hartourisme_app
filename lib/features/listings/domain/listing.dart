typedef MapPosition = ({double latitude, double longitude});

class ListingSummary {
  const ListingSummary({
    required this.id,
    required this.title,
    required this.typeLabel,
    required this.place,
    required this.position,
    required this.pricePerNight,
    required this.maxGuests,
    required this.bedrooms,
    required this.rating,
    required this.reviewCount,
    required this.hasTour,
    required this.thumbnailUrl,
  });

  final String id;
  final String title;
  final String typeLabel;

  /// Commune et ville.
  final String place;

  /// Arrondie à environ 1 km par le serveur.
  final MapPosition? position;
  final int pricePerNight;
  final int maxGuests;
  final int bedrooms;
  final double? rating;
  final int reviewCount;
  final bool hasTour;
  final String? thumbnailUrl;
}

class Listing {
  const Listing({
    required this.summary,
    required this.description,
    required this.roomTypeLabel,
    required this.beds,
    required this.bathrooms,
    required this.cleaningFee,
    required this.securityDeposit,
    required this.minimumNights,
    required this.checkInTime,
    required this.checkOutTime,
    required this.cancellationLabel,
    required this.houseRules,
    required this.amenities,
    required this.photoUrls,
    required this.hostFirstName,
    required this.hostIsVerified,
  });

  final ListingSummary summary;
  final String description;
  final String roomTypeLabel;
  final int beds;
  final int bathrooms;
  final int cleaningFee;
  final int securityDeposit;
  final int minimumNights;
  final String? checkInTime;
  final String? checkOutTime;
  final String cancellationLabel;
  final String? houseRules;
  final List<String> amenities;
  final List<String> photoUrls;
  final String? hostFirstName;
  final bool hostIsVerified;
}

class Availability {
  const Availability({
    required this.from,
    required this.to,
    required this.unavailableNights,
  });

  final DateTime from;

  /// Exclue.
  final DateTime to;
  final Set<DateTime> unavailableNights;
}

class Choice {
  const Choice(this.value, this.label);
  final String value;
  final String label;
}

class ListingOptions {
  const ListingOptions({
    required this.propertyTypes,
    required this.roomTypes,
    required this.cancellationPolicies,
    required this.amenities,
    required this.destinations,
  });

  final List<Choice> propertyTypes;
  final List<Choice> roomTypes;
  final List<Choice> cancellationPolicies;
  final List<Choice> amenities;
  final List<String> destinations;
}

class ListingPage {
  const ListingPage(this.items, {required this.total, required this.hasMore});
  final List<ListingSummary> items;
  final int total;
  final bool hasMore;
}
