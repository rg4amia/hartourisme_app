import 'dart:io';

import 'package:dio/dio.dart';

import '../error/failure.dart';
import '../error/result.dart';

/// Garde sur le téléphone les images publiques déjà téléchargées.
class MediaCache {
  MediaCache(
    this._directory, {
    HttpClientAdapter? adapter,
    this.maxBytes = 150 * 1024 * 1024,
  }) : _dio = Dio(
         BaseOptions(
           connectTimeout: const Duration(seconds: 15),
           receiveTimeout: const Duration(seconds: 30),
         ),
       ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final Future<Directory> Function() _directory;
  final int maxBytes;
  final Dio _dio;
  final _running = <String, Future<Result<String>>>{};

  Future<Result<String>> file(
    String url,
  ) => _running[url] ??= _file(url).whenComplete(() {
    // Sans accolades, `remove` renverrait ce futur, qui s'attendrait lui-même.
    _running.remove(url);
  });

  Future<Result<String>> _file(String url) async {
    try {
      final directory = await _directory();
      await directory.create(recursive: true);
      // Le serveur donne un nom unique à chaque image et ne la modifie jamais.
      final name = Uri.parse(
        url,
      ).pathSegments.last.replaceAll(RegExp(r'[^\w.-]'), '_');
      final file = File('${directory.path}/$name');
      if (await file.exists()) {
        await file.setLastModified(DateTime.now());
        return Success(file.path);
      }

      // Un téléchargement coupé ne doit jamais passer pour une image complète.
      final partial = '${file.path}.part';
      await _dio.download(url, partial);
      await File(partial).rename(file.path);
      await _prune(directory, keep: file.path);
      return Success(file.path);
    } on DioException catch (error) {
      return Failed(switch (error.response?.statusCode) {
        null => const NetworkFailure(),
        404 => const NotFoundFailure(),
        _ => const ServerFailure(),
      });
    } on FileSystemException {
      return const Failed(StorageFailure());
    }
  }

  Future<void> _prune(Directory directory, {required String keep}) async {
    final files = [
      await for (final entry in directory.list())
        if (entry is File && !entry.path.endsWith('.part'))
          (file: entry, stat: await entry.stat()),
    ]..sort((a, b) => a.stat.modified.compareTo(b.stat.modified));
    var total = files.fold(0, (sum, entry) => sum + entry.stat.size);
    for (final entry in files) {
      if (total <= maxBytes) return;
      if (entry.file.path == keep) continue;
      await entry.file.delete();
      total -= entry.stat.size;
    }
  }
}
