import '../../../core/error/result.dart';
import '../../../core/network/api_client.dart';
import '../domain/host_listing.dart';
import '../domain/hosting_repository.dart';
import 'host_listing_dto.dart';

class ApiHostingRepository implements HostingRepository {
  ApiHostingRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<HostListing>>> listings() async {
    final all = <HostListing>[];
    for (var page = 1; ; page++) {
      final result = await _api.send(
        'GET',
        'host/listings',
        query: {'page': page},
        parse: (body) => (
          items: [
            for (final item in body['data'] as List) hostListing(item as Json),
          ],
          last: (body['meta'] as Json)['last_page'] as int,
        ),
      );
      switch (result) {
        case Failed(:final failure):
          return Failed(failure);
        case Success(:final value):
          all.addAll(value.items);
          if (page >= value.last) return Success(all);
      }
    }
  }

  @override
  Future<Result<HostListing>> find(String id) => _one('GET', id);

  @override
  Future<Result<HostListing>> create({
    required String title,
    required String propertyType,
    required String roomType,
  }) => _api.send(
    'POST',
    'host/listings',
    data: {
      'title': title.trim(),
      'property_type': propertyType,
      'room_type': roomType,
    },
    parse: hostListingFrom,
  );

  @override
  Future<Result<HostListing>> save(String id, ListingSection section) =>
      _one('PATCH', id, sectionJson(section));

  @override
  Future<Result<HostListing>> setActive(String id, {required bool active}) =>
      _one('PATCH', id, {'is_active': active});

  @override
  Future<Result<HostListing>> submit(String id) => _one('POST', '$id/submit');

  @override
  Future<Result<void>> delete(String id) =>
      _api.send<void>('DELETE', 'host/listings/$id', parse: (_) {});

  @override
  Future<Result<HostListing>> addPhoto(String id, String path) => _api.send(
    'POST',
    'host/listings/$id/photos',
    files: {'photo': path},
    parse: hostListingFrom,
  );

  @override
  Future<Result<HostListing>> orderPhotos(String id, List<String> photoIds) =>
      _one('PATCH', '$id/photos', {'photo_ids': photoIds});

  @override
  Future<Result<HostListing>> deletePhoto(String id, String photoId) =>
      _one('DELETE', '$id/photos/$photoId');

  Future<Result<HostListing>> _one(String method, String path, [Json? data]) =>
      _api.send(
        method,
        'host/listings/$path',
        data: data,
        parse: hostListingFrom,
      );
}
