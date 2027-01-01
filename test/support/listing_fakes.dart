import 'package:hartourisme_app/app.dart';
import 'package:hartourisme_app/core/error/result.dart';
import 'package:hartourisme_app/core/media/photo_picker.dart';
import 'package:hartourisme_app/core/widgets/app_map.dart';
import 'package:hartourisme_app/features/auth/domain/auth_repository.dart';
import 'package:hartourisme_app/features/hosting/domain/host_listing.dart';
import 'package:hartourisme_app/features/hosting/domain/hosting_repository.dart';
import 'package:hartourisme_app/features/listings/domain/listing.dart';
import 'package:hartourisme_app/features/listings/domain/listing_repository.dart';
import 'package:hartourisme_app/features/listings/domain/search_filters.dart';
import 'package:mocktail/mocktail.dart';

ListingSummary summary(String id) => ListingSummary(
  id: id,
  title: 'Studio Riviera',
  typeLabel: 'Studio',
  place: 'Cocody, Abidjan',
  position: null,
  pricePerNight: 45000,
  maxGuests: 2,
  bedrooms: 1,
  rating: 4.8,
  reviewCount: 12,
  thumbnailUrl: null,
);

const testOptions = ListingOptions(
  propertyTypes: [Choice('studio', 'Studio'), Choice('villa', 'Villa')],
  roomTypes: [Choice('entire_place', 'Logement entier')],
  cancellationPolicies: [Choice('moderate', 'Modérée')],
  amenities: [Choice('a1', 'Climatisation')],
  destinations: ['Cocody, Abidjan'],
);

/// Catalogue simulé : renvoie `answer` et garde chaque demande.
class FakeListings implements ListingRepository {
  Future<Result<ListingPage>> Function(SearchFilters filters, int page) answer =
      (_, _) async => const Success(ListingPage([], total: 0, hasMore: false));
  final searches = <(SearchFilters, int)>[];

  @override
  Future<Result<ListingPage>> search(SearchFilters filters, {int page = 1}) {
    searches.add((filters, page));
    return answer(filters, page);
  }

  @override
  Future<Result<ListingOptions>> options() async => const Success(testOptions);

  @override
  Future<Result<Listing>> find(String id) async => Success(
    Listing(
      summary: summary(id),
      description: 'Un studio calme et lumineux.',
      roomTypeLabel: 'Logement entier',
      beds: 1,
      bathrooms: 1,
      cleaningFee: 5000,
      securityDeposit: 0,
      minimumNights: 2,
      checkInTime: '15:00',
      checkOutTime: '11:00',
      cancellationLabel: 'Modérée',
      houseRules: null,
      amenities: const ['Climatisation'],
      photoUrls: const [],
      hostFirstName: 'Awa',
      hostIsVerified: true,
    ),
  );

  @override
  Future<Result<Availability>> availability(String id) async => Success(
    Availability(
      from: DateTime(2027, 1, 10),
      to: DateTime(2028, 1, 10),
      unavailableNights: {DateTime(2027, 1, 12)},
    ),
  );
}

class MockHosting extends Mock implements HostingRepository {}

class FakePicker implements PhotoPicker {
  List<String> photos = const [];

  @override
  Future<List<String>> fromGallery({required int limit}) async =>
      photos.take(limit).toList();

  @override
  Future<String?> fromCamera() async => photos.firstOrNull;
}

HostListing hostListing({Set<MissingItem> missing = const {}}) => HostListing(
  id: 'l1',
  status: ListingStatus.draft,
  isActive: false,
  moderationNotes: null,
  missing: missing,
  presentation: const PresentationSection(
    title: 'Villa Lagune',
    description: 'Une villa calme au bord de la lagune.',
    propertyType: 'villa',
    roomType: 'entire_place',
  ),
  place: const PlaceSection(
    streetAddress: '',
    district: '',
    commune: '',
    city: '',
    latitude: null,
    longitude: null,
  ),
  pricing: const PricingSection(
    maxGuests: 1,
    bedrooms: 1,
    beds: 1,
    bathrooms: 1,
    pricePerNight: 0,
    cleaningFee: 0,
    securityDeposit: 0,
    minimumNights: 1,
  ),
  comfort: const ComfortSection(
    amenityIds: {},
    houseRules: '',
    cancellationPolicy: 'moderate',
    instantBook: false,
  ),
  photos: const [],
);

HarTourismeApp testApp({
  required AuthRepository auth,
  ListingRepository? listings,
  HostingRepository? hosting,
  PhotoPicker? picker,
}) => HarTourismeApp(
  authRepository: auth,
  listingRepository: listings ?? FakeListings(),
  hostingRepository: hosting ?? MockHosting(),
  photoPicker: picker ?? FakePicker(),
  mapTiles: const MapTiles('https://tuiles.invalid/{z}/{x}/{y}.png'),
);
