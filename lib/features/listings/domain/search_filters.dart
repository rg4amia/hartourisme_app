enum ListingSort { recommended, cheapest, dearest }

class SearchFilters {
  const SearchFilters({
    this.destination = '',
    this.checkIn,
    this.checkOut,
    this.guests = 1,
    this.maxPrice,
    this.propertyType,
    this.amenityIds = const {},
    this.sort = ListingSort.recommended,
  });

  final String destination;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final int guests;
  final int? maxPrice;
  final String? propertyType;
  final Set<String> amenityIds;
  final ListingSort sort;

  /// Nombre de critères actifs, sans compter le lieu déjà visible.
  int get activeCount => [
    checkIn != null,
    guests > 1,
    maxPrice != null,
    propertyType != null,
    amenityIds.isNotEmpty,
    sort != ListingSort.recommended,
  ].where((active) => active).length;

  SearchFilters withDestination(String value) => SearchFilters(
    destination: value.trim(),
    checkIn: checkIn,
    checkOut: checkOut,
    guests: guests,
    maxPrice: maxPrice,
    propertyType: propertyType,
    amenityIds: amenityIds,
    sort: sort,
  );
}
