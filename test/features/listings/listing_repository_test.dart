import 'package:flutter_test/flutter_test.dart';
import 'package:hartourisme_app/core/error/failure.dart';
import 'package:hartourisme_app/core/error/result.dart';
import 'package:hartourisme_app/core/network/api_client.dart';
import 'package:hartourisme_app/core/network/token_store.dart';
import 'package:hartourisme_app/features/listings/data/api_listing_repository.dart';
import 'package:hartourisme_app/features/listings/domain/listing.dart';
import 'package:hartourisme_app/features/listings/domain/search_filters.dart';

import '../../support/fakes.dart';

void main() {
  ApiListingRepository repository(FakeServer server) => ApiListingRepository(
    ApiClient(
      baseUrl: 'https://api.test/v1',
      tokens: TokenStore(MemoryStore()),
      adapter: server,
      retryDelay: Duration.zero,
    ),
  );

  test('les filtres deviennent une requête comprise par Laravel', () async {
    final server = FakeServer(
      (_) async => (
        200,
        {
          'data': [
            {
              'id': 'l1',
              'title': 'Studio',
              'property_type': 'studio',
              'property_type_label': 'Studio',
              'city': 'Abidjan',
              'commune': null,
              'latitude': 5,
              'longitude': -4.01,
              'price_per_night': 45000,
              'currency': 'XOF',
              'max_guests': 2,
              'bedrooms': 1,
              'average_rating': 5,
              'review_count': 1,
              'has_tour': false,
              'thumbnail_url': null,
            },
          ],
          'meta': {'current_page': 1, 'last_page': 2, 'total': 21},
        },
      ),
    );

    final result = await repository(server).search(
      SearchFilters(
        destination: 'Cocody',
        checkIn: DateTime(2027, 2, 1),
        checkOut: DateTime(2027, 2, 4),
        guests: 3,
        amenityIds: const {'a', 'b'},
        sort: ListingSort.cheapest,
      ),
    );

    final query = server.requests.single.uri.queryParametersAll;
    expect(query['check_in'], ['2027-02-01']);
    expect(query['check_out'], ['2027-02-04']);
    expect(query['amenity_ids[]'], ['a', 'b']);
    expect(query['sort'], ['price_asc']);
    expect(query.containsKey('max_price'), isFalse);

    final page = (result as Success<ListingPage>).value;
    expect(page.hasMore, isTrue);
    expect(page.items.single.place, 'Abidjan');
    expect(page.items.single.position?.latitude, 5.0);
  });

  test('une annonce retirée donne une erreur claire', () async {
    final result = await repository(
      FakeServer((_) async => (404, {'message': 'Not found'})),
    ).find('l1');
    expect((result as Failed<Listing>).failure, isA<NotFoundFailure>());
  });
}
