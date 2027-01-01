import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hartourisme_app/core/error/failure.dart';
import 'package:hartourisme_app/core/error/result.dart';
import 'package:hartourisme_app/core/network/media_cache.dart';

class _Images implements HttpClientAdapter {
  int requests = 0;
  int status = 200;
  bool cut = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests++;
    return ResponseBody(() async* {
      yield Uint8List(60);
      if (cut) throw const SocketException('coupure');
      yield Uint8List(40);
    }(), status);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory directory;
  late _Images server;
  late MediaCache cache;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('cache');
    server = _Images();
    cache = MediaCache(() async => directory, adapter: server, maxBytes: 250);
  });
  tearDown(() => directory.delete(recursive: true));

  Future<String> path(String name) async =>
      (await cache.file('https://a.test/$name') as Success<String>).value;

  test('une image n’est téléchargée qu’une fois', () async {
    await Future.wait([path('a.jpg'), path('a.jpg')]);
    expect(await File(await path('a.jpg')).length(), 100);
    expect(server.requests, 1);
  });

  test('un téléchargement coupé n’entre pas dans le cache', () async {
    server.cut = true;
    final result = await cache.file('https://a.test/a.jpg');
    expect((result as Failed<String>).failure, isA<NetworkFailure>());

    server.cut = false;
    expect(await File(await path('a.jpg')).length(), 100);
  });

  test('une image absente du serveur est signalée', () async {
    server.status = 404;
    final result = await cache.file('https://a.test/a.jpg');
    expect((result as Failed<String>).failure, isA<NotFoundFailure>());
  });

  test('les plus anciennes images laissent la place', () async {
    final old = File(await path('a.jpg'));
    await old.setLastModified(DateTime(2020));
    await path('b.jpg');
    final recent = await path('c.jpg');
    expect(await old.exists(), isFalse);
    expect(await File(recent).exists(), isTrue);
  });
}
