enum ListingStatus { draft, pending, approved, rejected }

/// Ce que le serveur attend encore avant l'envoi en validation.
enum MissingItem { title, description, price, address, position, photos }

class ListingPhoto {
  const ListingPhoto(this.id, this.thumbnailUrl);
  final String id;
  final String? thumbnailUrl;
}

class HostListing {
  const HostListing({
    required this.id,
    required this.status,
    required this.isActive,
    required this.moderationNotes,
    required this.missing,
    required this.presentation,
    required this.place,
    required this.pricing,
    required this.comfort,
    required this.photos,
  });

  static const maxPhotos = 20;

  final String id;
  final ListingStatus status;
  final bool isActive;
  final String? moderationNotes;
  final Set<MissingItem> missing;
  final PresentationSection presentation;
  final PlaceSection place;
  final PricingSection pricing;
  final ComfortSection comfort;

  /// La première est la photo principale.
  final List<ListingPhoto> photos;

  bool get canBeSubmitted =>
      (status == ListingStatus.draft || status == ListingStatus.rejected) &&
      missing.isEmpty;
}

/// Partie d'une annonce enregistrée en une seule fois.
sealed class ListingSection {
  const ListingSection();
}

final class PresentationSection extends ListingSection {
  const PresentationSection({
    required this.title,
    required this.description,
    required this.propertyType,
    required this.roomType,
  });

  final String title;
  final String description;
  final String propertyType;
  final String roomType;
}

final class PlaceSection extends ListingSection {
  const PlaceSection({
    required this.streetAddress,
    required this.district,
    required this.commune,
    required this.city,
    required this.latitude,
    required this.longitude,
  });

  final String streetAddress;
  final String district;
  final String commune;
  final String city;
  final double? latitude;
  final double? longitude;
}

final class PricingSection extends ListingSection {
  const PricingSection({
    required this.maxGuests,
    required this.bedrooms,
    required this.beds,
    required this.bathrooms,
    required this.pricePerNight,
    required this.cleaningFee,
    required this.securityDeposit,
    required this.minimumNights,
  });

  final int maxGuests;
  final int bedrooms;
  final int beds;
  final int bathrooms;
  final int pricePerNight;
  final int cleaningFee;
  final int securityDeposit;
  final int minimumNights;
}

final class ComfortSection extends ListingSection {
  const ComfortSection({
    required this.amenityIds,
    required this.houseRules,
    required this.cancellationPolicy,
    required this.instantBook,
  });

  final Set<String> amenityIds;
  final String houseRules;
  final String cancellationPolicy;
  final bool instantBook;
}
