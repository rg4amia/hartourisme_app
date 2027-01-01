import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:hartourisme_app/core/storage/secure_store.dart';
import 'package:hartourisme_app/features/auth/domain/auth_repository.dart';
import 'package:hartourisme_app/features/auth/domain/user.dart';
import 'package:mocktail/mocktail.dart';

export 'listing_fakes.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MemoryStore implements SecureStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// Serveur simulé : reçoit la requête, renvoie (statut, corps).
class FakeServer implements HttpClientAdapter {
  FakeServer(this.respond);

  final Future<(int, Object?)> Function(RequestOptions request) respond;
  final requests = <RequestOptions>[];

  int count(String path) => requests.where((r) => r.path == path).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = await respond(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const testUser = User(
  id: 'u1',
  firstName: 'Awa',
  lastName: 'Koné',
  email: 'awa@example.com',
  emailVerified: true,
  isHost: false,
);

const unverifiedUser = User(
  id: 'u1',
  firstName: 'Awa',
  lastName: 'Koné',
  email: 'awa@example.com',
  emailVerified: false,
  isHost: false,
);

const userJson = {
  'id': 'u1',
  'first_name': 'Awa',
  'last_name': 'Koné',
  'email': 'awa@example.com',
  'email_verified': true,
  'is_host': false,
};
