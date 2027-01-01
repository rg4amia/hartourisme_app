import '../../../core/error/result.dart';
import '../../../core/network/api_client.dart';
import '../../listings/data/listing_dto.dart';
import '../../listings/domain/listing.dart';
import '../domain/favorites_repository.dart';

class ApiFavoritesRepository implements FavoritesRepository {
  ApiFavoritesRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<ListingSummary>>> all() => _api.send(
    'GET',
    'favorites',
    parse: (body) => listingPage({
      'data': body['data'],
      'meta': {'total': 0, 'current_page': 1, 'last_page': 1},
    }).items,
  );

  @override
  Future<Result<void>> add(String listingId) =>
      _api.send<void>('PUT', 'favorites/$listingId', parse: (_) {});

  @override
  Future<Result<void>> remove(String listingId) =>
      _api.send<void>('DELETE', 'favorites/$listingId', parse: (_) {});
}
