import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hartourisme_app/core/error/result.dart';
import 'package:hartourisme_app/core/network/api_client.dart';
import 'package:hartourisme_app/core/network/token_store.dart';
import 'package:hartourisme_app/features/auth/data/api_auth_repository.dart';
import 'package:hartourisme_app/features/auth/domain/use_cases.dart';
import 'package:hartourisme_app/features/auth/domain/user.dart';

import '../../support/fakes.dart';

void main() {
  late MemoryStore store;
  setUp(() => store = MemoryStore());

  ApiAuthRepository repository(FakeServer server) {
    final tokens = TokenStore(store);
    return ApiAuthRepository(
      ApiClient(
        baseUrl: 'https://api.test',
        tokens: tokens,
        adapter: server,
        retryDelay: Duration.zero,
      ),
      tokens,
      store,
      deviceName: 'test',
    );
  }

  final online = FakeServer(
    (request) async => request.path == 'auth/logout'
        ? (204, null)
        : (
            200,
            {
              'data': {
                'access_token': 'a',
                'refresh_token': 'r',
                'user': userJson,
              },
            },
          ),
  );
  FakeServer offline() => FakeServer(
    (request) async => throw DioException.connectionError(
      requestOptions: request,
      reason: 'hors ligne',
    ),
  );

  test('la session survit à un redémarrage hors ligne', () async {
    final result = await LogIn(repository(online))(
      email: ' awa@example.com ',
      password: 'secret-123',
    );
    expect(result, isA<Success<User>>());
    expect((online.requests.last.data as Map)['email'], 'awa@example.com');
    expect(store.values.values.join(), isNot(contains('secret-123')));

    final restored = await RestoreSession(repository(offline()))().toList();
    expect(restored.single.fullName, 'Awa Koné');
  });

  test('se déconnecter hors ligne efface la session', () async {
    await LogIn(repository(online))(email: 'a@b.ci', password: 'x');
    await LogOut(repository(offline()))();
    expect(store.values, isEmpty);
  });

  test('un visiteur n’a rien à restaurer', () async {
    expect(await RestoreSession(repository(online))().toList(), isEmpty);
  });
}
