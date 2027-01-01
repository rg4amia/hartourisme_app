import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hartourisme_app/core/config/app_config.dart';
import 'package:hartourisme_app/core/error/failure.dart';
import 'package:hartourisme_app/core/error/result.dart';
import 'package:hartourisme_app/core/network/api_client.dart';
import 'package:hartourisme_app/core/network/token_store.dart';

import '../support/fakes.dart';

void main() {
  late TokenStore tokens;

  setUp(() async {
    tokens = TokenStore(MemoryStore());
    await tokens.write(const SessionTokens(access: 'old', refresh: 'r1'));
  });

  ApiClient client(FakeServer server) => ApiClient(
    baseUrl: 'https://api.test/api/v1',
    tokens: tokens,
    adapter: server,
    retryDelay: Duration.zero,
  );

  Future<Result<String>> getMe(ApiClient api) =>
      api.send('GET', 'me', parse: (body) => body['data'] as String);

  const renewed = {
    'data': {'access_token': 'new', 'refresh_token': 'r2'},
  };

  FakeServer renewingServer({required (int, Object?) refresh}) =>
      FakeServer((request) async {
        if (request.path == 'auth/refresh') {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return refresh;
        }
        return request.headers['Authorization'] == 'Bearer new'
            ? (200, {'data': 'ok'})
            : (401, {'message': 'non'});
      });

  test('renouvelle le jeton une seule fois pour plusieurs requêtes', () async {
    final server = renewingServer(refresh: (200, renewed));
    final api = client(server);

    final results = await Future.wait([getMe(api), getMe(api), getMe(api)]);

    expect(results, everyElement(isA<Success<String>>()));
    expect(server.count('auth/refresh'), 1);
    expect((await tokens.read())!.refresh, 'r2');
  });

  test('un fichier repart intact après le renouvellement du jeton', () async {
    final directory = await Directory.systemTemp.createTemp('photo');
    addTearDown(() => directory.delete(recursive: true));
    final photo = await File('${directory.path}/p.jpg').writeAsString('abc');
    final server = renewingServer(refresh: (200, renewed));

    final result = await client(server).send(
      'POST',
      'photos',
      data: {'numero': '1'},
      files: {'photo': photo.path},
      parse: (body) => body['data'] as String,
    );

    expect(result, isA<Success<String>>());
    final resent = server.requests.last.data as FormData;
    expect(resent.fields.single.value, '1');
    expect(resent.files.single.value.length, 3);
  });

  test('ferme la session quand le renouvellement est refusé', () async {
    final api = client(renewingServer(refresh: (401, {'message': 'non'})));
    final expired = expectLater(api.sessionExpired, emits(null));

    final result = await getMe(api);

    expect((result as Failed).failure, isA<SessionExpiredFailure>());
    expect(await tokens.read(), isNull);
    await expired;
  });

  test('garde la session si le serveur est en panne', () async {
    final result = await getMe(client(renewingServer(refresh: (500, {}))));

    expect((result as Failed).failure, isA<NetworkFailure>());
    expect((await tokens.read())!.refresh, 'r1');
  });

  test('une déconnexion pendant le renouvellement reste définitive', () async {
    final started = Completer<void>();
    final release = Completer<void>();
    final api = client(
      FakeServer((request) async {
        if (request.path != 'auth/refresh') return (401, {});
        started.complete();
        await release.future;
        return (200, renewed);
      }),
    );

    final pending = getMe(api);
    await started.future;
    await tokens.clear();
    release.complete();
    await pending;

    expect(await tokens.read(), isNull);
  });

  group('coupure réseau', () {
    FakeServer broken() => FakeServer(
      (request) async => throw DioException.connectionError(
        requestOptions: request,
        reason: 'coupure',
      ),
    );

    test('les lectures sont rejouées deux fois', () async {
      final server = broken();
      final result = await getMe(client(server));
      expect((result as Failed).failure, isA<NetworkFailure>());
      expect(server.requests, hasLength(3));
    });

    test('les écritures ne sont jamais rejouées', () async {
      final server = broken();
      await client(server).send<void>('POST', 'bookings', parse: (_) {});
      expect(server.requests, hasLength(1));
    });
  });

  test('traduit les erreurs du serveur', () async {
    Future<Failure> failure(int status, Object? body) async {
      final api = client(FakeServer((_) async => (status, body)));
      return (await getMe(api) as Failed<String>).failure;
    }

    expect(
      await failure(422, {
        'errors': {
          'email': ['Déjà pris', 'Autre'],
        },
      }),
      isA<ValidationFailure>().having((f) => f.fields, 'fields', {
        'email': 'Déjà pris',
      }),
    );
    expect(
      await failure(403, {'code': 'account_suspended'}),
      isA<ForbiddenFailure>().having(
        (f) => f.code,
        'code',
        'account_suspended',
      ),
    );
    expect(await failure(404, {}), isA<NotFoundFailure>());
    expect(
      await failure(409, {'code': 'listing_incomplete'}),
      isA<ConflictFailure>().having(
        (f) => f.code,
        'code',
        'listing_incomplete',
      ),
    );
    expect(await failure(429, {}), isA<TooManyRequestsFailure>());
    expect(await failure(500, {}), isA<ServerFailure>());
    expect(await failure(200, {'data': 42}), isA<ServerFailure>());
  });

  test('refuse HTTP hors développement', () {
    void validate(String env, String url) =>
        AppConfig(environment: env, apiBaseUrl: url, mapTileUrl: '').validate();
    expect(() => validate('production', 'http://a.test'), throwsStateError);
    expect(() => validate('dev', ''), throwsStateError);
    validate('dev', 'http://10.0.2.2:8000');
    validate('production', 'https://a.test');
  });
}
