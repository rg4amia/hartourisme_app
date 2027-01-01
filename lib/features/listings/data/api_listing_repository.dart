import '../../../core/error/result.dart';
import '../../../core/network/api_client.dart';
import '../domain/listing.dart';
import '../domain/listing_repository.dart';
import '../domain/search_filters.dart';
import 'listing_dto.dart';

class ApiListingRepository implements ListingRepository {
  ApiListingRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<ListingPage>> search(SearchFilters filters, {int page = 1}) =>
      _api.send(
        'GET',
        'listings',
        anonymous: true,
        query: searchQuery(filters, page),
        parse: listingPage,
      );

  @override
  Future<Result<Listing>> find(String id) =>
      _api.send('GET', 'listings/$id', anonymous: true, parse: listing);

  @override
  Future<Result<Availability>> availability(String id) => _api.send(
    'GET',
    'listings/$id/availability',
    anonymous: true,
    parse: availabilityFrom,
  );

  @override
  Future<Result<ListingOptions>> options() =>
      _api.send('GET', 'listing-options', anonymous: true, parse: optionsFrom);
}
