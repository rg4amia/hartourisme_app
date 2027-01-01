import 'package:hartourisme_app/app.dart';
import 'package:hartourisme_app/core/error/failure.dart';
import 'package:hartourisme_app/core/push/push_service.dart';
import 'package:hartourisme_app/features/favorites/domain/favorites_repository.dart';
import 'package:hartourisme_app/features/messaging/domain/conversation.dart';
import 'package:hartourisme_app/features/messaging/domain/messaging_repository.dart';
import 'package:hartourisme_app/features/reviews/domain/review.dart';
import 'package:hartourisme_app/features/reviews/domain/review_repository.dart';
import 'package:hartourisme_app/core/error/result.dart';
import 'package:hartourisme_app/core/media/link_opener.dart';
import 'package:hartourisme_app/core/media/motion_source.dart';
import 'package:hartourisme_app/core/media/photo_picker.dart';
import 'package:hartourisme_app/core/widgets/app_map.dart';
import 'package:hartourisme_app/features/auth/domain/auth_repository.dart';
import 'package:hartourisme_app/features/booking/domain/booking_repository.dart';
import 'package:hartourisme_app/features/hosting/domain/host_listing.dart';
import 'package:hartourisme_app/features/hosting/domain/hosting_repository.dart';
import 'package:hartourisme_app/features/listings/domain/listing.dart';
import 'package:hartourisme_app/features/listings/domain/listing_repository.dart';
import 'package:hartourisme_app/features/listings/domain/search_filters.dart';
import 'package:hartourisme_app/features/tour/domain/tour.dart';
import 'package:hartourisme_app/features/tour/domain/virtual_tour_repository.dart';
import 'package:mocktail/mocktail.dart';

ListingSummary summary(String id, {bool hasTour = false}) => ListingSummary(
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
  hasTour: hasTour,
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
      summary: summary(id, hasTour: true),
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

TourRoom tourRoom(String id, {List<TourLink> links = const []}) => TourRoom(
  id: id,
  name: 'Pièce $id',
  capturedOn: DateTime(2026, 12, 4),
  planX: 0.3,
  planY: 0.4,
  previewUrl: '$id-preview',
  standardUrl: '$id-standard',
  highUrl: '$id-high',
  links: links,
);

/// Visite simulée ; `onImage` donne le chemin local de chaque image.
class FakeTours implements VirtualTourRepository, HostTourRepository {
  List<TourRoom> current = [];
  Future<Result<String>> Function(String url) onImage = (url) async =>
      Success(url);
  final images = <String>[];
  final calls = <String>[];

  Result<List<TourRoom>> _done(String call) {
    calls.add(call);
    return Success(current);
  }

  @override
  Future<Result<String>> image(String url) {
    images.add(url);
    return onImage(url);
  }

  @override
  Future<Result<List<TourRoom>>> rooms(String listingId) async =>
      Success(current);

  @override
  Future<Result<List<TourRoom>>> hostRooms(String listingId) async =>
      Success(current);

  @override
  Future<Result<List<TourRoom>>> addRoom(
    String listingId, {
    required String name,
    required DateTime capturedOn,
    required String path,
  }) async {
    current = [...current, tourRoom('${current.length + 1}')];
    return _done('ajout $name $path');
  }

  @override
  Future<Result<List<TourRoom>>> moveRoom(
    String listingId,
    String roomId, {
    required double planX,
    required double planY,
  }) async => _done(
    'place $roomId ${planX.toStringAsFixed(2)} ${planY.toStringAsFixed(2)}',
  );

  @override
  Future<Result<List<TourRoom>>> setLinks(
    String listingId,
    String roomId,
    List<TourLink> links,
  ) async => _done('passages $roomId ${links.map((l) => l.roomId).join(',')}');

  @override
  Future<Result<List<TourRoom>>> deleteRoom(
    String listingId,
    String roomId,
  ) async {
    current = [
      for (final room in current)
        if (room.id != roomId) room,
    ];
    return _done('suppression $roomId');
  }
}

class FakeMotion implements MotionSource {
  @override
  Stream<({double yaw, double pitch})> turns() => const Stream.empty();
}

class MockBookings extends Mock implements BookingRepository {}

class FakeLinks implements LinkOpener {
  final opened = <Uri>[];
  bool works = true;

  @override
  Future<bool> openPayment(Uri page) async {
    opened.add(page);
    return works;
  }

  @override
  Future<bool> openDocument(Uri file) => openPayment(file);
}

class MockHosting extends Mock implements HostingRepository {}

class FakePicker implements PhotoPicker {
  List<String> photos = const [];

  @override
  Future<List<String>> fromGallery({required int limit}) async =>
      photos.take(limit).toList();

  @override
  Future<String?> fromCamera() async => photos.firstOrNull;

  @override
  Future<String?> panorama() async => photos.firstOrNull;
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

class FakeMessaging implements MessagingRepository {
  final thread = <Message>[];
  Failure? sendFailure;

  Conversation get conversation => Conversation(
    id: 'c1',
    listingTitle: 'Studio Riviera',
    thumbnailUrl: null,
    counterpartName: 'Yao',
    unread: 0,
    contactsUnlocked: false,
    lastMessage: thread.lastOrNull,
  );

  @override
  Future<Result<List<Conversation>>> conversations() async =>
      Success([conversation]);
  @override
  Future<Result<Conversation>> openForListing(String listingId) async =>
      Success(conversation);
  @override
  Future<Result<Conversation>> openForBooking(String bookingId) async =>
      Success(conversation);
  @override
  Future<Result<List<Message>>> messages(String conversationId) async =>
      Success([...thread]);

  @override
  Future<Result<Message>> send(String conversationId, String body) async {
    if (sendFailure case final failure?) return Failed(failure);
    final message = Message(
      id: '${thread.length}',
      body: body,
      isMine: true,
      isRead: false,
      sentAt: DateTime(2027, 1, 2, 10),
    );
    thread.add(message);
    return Success(message);
  }
}

class FakeReviews implements ReviewRepository {
  List<Review> items = const [];
  final published = <(String, int, String)>[];

  @override
  Future<Result<List<Review>>> forListing(String listingId) async =>
      Success(items);

  @override
  Future<Result<void>> publish(
    String bookingId, {
    required int rating,
    required String comment,
  }) async {
    published.add((bookingId, rating, comment));
    return const Success(null);
  }
}

class FakeFavorites implements FavoritesRepository {
  final ids = <String>{};
  bool works = true;

  @override
  Future<Result<List<ListingSummary>>> all() async =>
      Success([for (final id in ids) summary(id)]);
  @override
  Future<Result<void>> add(String listingId) async {
    if (!works) return const Failed(NetworkFailure());
    ids.add(listingId);
    return const Success(null);
  }

  @override
  Future<Result<void>> remove(String listingId) async {
    if (!works) return const Failed(NetworkFailure());
    ids.remove(listingId);
    return const Success(null);
  }
}

class FakeDevices implements DeviceRegistry {
  final calls = <String>[];

  @override
  Future<void> register(String token, String platform) async =>
      calls.add('register $token $platform');
  @override
  Future<void> unregister(String token) async => calls.add('unregister $token');
}

class FakePush extends NoPush {
  const FakePush();

  @override
  Future<String?> token() async => 'jeton';
}

HarTourismeApp testApp({
  required AuthRepository auth,
  ListingRepository? listings,
  HostingRepository? hosting,
  PhotoPicker? picker,
  FakeTours? tours,
  MotionSource? motion,
  BookingRepository? bookings,
  LinkOpener? links,
  FakeMessaging? messaging,
  FakeReviews? reviews,
  FakeFavorites? favorites,
  FakeDevices? devices,
  PushService? push,
}) => HarTourismeApp(
  authRepository: auth,
  listingRepository: listings ?? FakeListings(),
  hostingRepository: hosting ?? MockHosting(),
  tourRepository: tours ?? FakeTours(),
  hostTourRepository: tours ?? FakeTours(),
  bookingRepository: bookings ?? MockBookings(),
  messagingRepository: messaging ?? FakeMessaging(),
  reviewRepository: reviews ?? FakeReviews(),
  favoritesRepository: favorites ?? FakeFavorites(),
  deviceRegistry: devices ?? FakeDevices(),
  pushService: push ?? const NoPush(),
  photoPicker: picker ?? FakePicker(),
  linkOpener: links ?? FakeLinks(),
  motionSource: motion ?? FakeMotion(),
  mapTiles: const MapTiles('https://tuiles.invalid/{z}/{x}/{y}.png'),
);
