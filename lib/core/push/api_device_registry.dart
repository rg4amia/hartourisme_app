import '../network/api_client.dart';
import 'push_service.dart';

class ApiDeviceRegistry implements DeviceRegistry {
  ApiDeviceRegistry(this._api);

  final ApiClient _api;

  @override
  Future<void> register(String token, String platform) => _api.send<void>(
    'POST',
    'me/devices',
    data: {'token': token, 'platform': platform},
    parse: (_) {},
  );

  @override
  Future<void> unregister(String token) => _api.send<void>(
    'DELETE',
    'me/devices',
    data: {'token': token},
    parse: (_) {},
  );
}
