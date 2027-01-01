import '../../../core/error/result.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/media_cache.dart';
import '../domain/tour.dart';
import '../domain/virtual_tour_repository.dart';

typedef Json = Map<String, dynamic>;

class ApiTourRepository implements VirtualTourRepository, HostTourRepository {
  ApiTourRepository(this._api, this._cache);

  final ApiClient _api;
  final MediaCache _cache;

  @override
  Future<Result<List<TourRoom>>> rooms(String listingId) => _api.send(
    'GET',
    'listings/$listingId/tour',
    anonymous: true,
    parse: roomsFrom,
  );

  @override
  Future<Result<String>> image(String url) => _cache.file(url);

  @override
  Future<Result<List<TourRoom>>> hostRooms(String listingId) =>
      _send('GET', listingId);

  @override
  Future<Result<List<TourRoom>>> addRoom(
    String listingId, {
    required String name,
    required DateTime capturedOn,
    required String path,
  }) => _api.send(
    'POST',
    'host/listings/$listingId/rooms',
    data: {
      'name': name.trim(),
      'captured_on': capturedOn.toIso8601String().substring(0, 10),
    },
    files: {'panorama': path},
    parse: roomsFrom,
  );

  @override
  Future<Result<List<TourRoom>>> moveRoom(
    String listingId,
    String roomId, {
    required double planX,
    required double planY,
  }) => _send('PATCH', listingId, roomId, {'plan_x': planX, 'plan_y': planY});

  @override
  Future<Result<List<TourRoom>>> setLinks(
    String listingId,
    String roomId,
    List<TourLink> links,
  ) => _send('PATCH', listingId, roomId, {
    'links': [
      for (final link in links)
        {
          'room_id': link.roomId,
          'yaw': link.direction.yaw,
          'pitch': link.direction.pitch,
        },
    ],
  });

  @override
  Future<Result<List<TourRoom>>> deleteRoom(String listingId, String roomId) =>
      _send('DELETE', listingId, roomId);

  Future<Result<List<TourRoom>>> _send(
    String method,
    String listingId, [
    String? roomId,
    Json? data,
  ]) => _api.send(
    method,
    ['host/listings/$listingId/rooms', ?roomId].join('/'),
    data: data,
    parse: roomsFrom,
  );
}

List<TourRoom> roomsFrom(Json body) => [
  for (final item in body['data'] as List) _room(item as Json),
];

TourRoom _room(Json json) {
  final images = json['images'] as Json;
  double number(Json source, String key) => (source[key] as num).toDouble();
  return TourRoom(
    id: json['id'] as String,
    name: json['name'] as String,
    capturedOn: DateTime.parse(json['captured_on'] as String),
    planX: number(json, 'plan_x'),
    planY: number(json, 'plan_y'),
    previewUrl: images['preview'] as String,
    standardUrl: images['standard'] as String,
    highUrl: images['high'] as String,
    links: [
      for (final link in json['links'] as List)
        TourLink((link as Json)['room_id'] as String, (
          yaw: number(link, 'yaw'),
          pitch: number(link, 'pitch'),
        )),
    ],
  );
}
