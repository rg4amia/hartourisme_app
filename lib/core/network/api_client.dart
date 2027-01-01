import 'dart:async';

import 'package:dio/dio.dart';

import '../error/failure.dart';
import '../error/result.dart';
import 'interceptors.dart';
import 'token_store.dart';

class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenStore tokens,
    HttpClientAdapter? adapter,
    Duration retryDelay = const Duration(seconds: 1),
  }) {
    final options = BaseOptions(
      baseUrl: baseUrl.endsWith('/') ? baseUrl : '$baseUrl/',
      connectTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Accept': 'application/json'},
      // Les codes d'erreur sont traduits en Failure, pas en exceptions.
      validateStatus: (_) => true,
    );
    final bare = Dio(options);
    _dio = Dio(options);
    if (adapter != null) {
      bare.httpClientAdapter = adapter;
      _dio.httpClientAdapter = adapter;
    }
    _dio.interceptors.addAll([
      AuthInterceptor(tokens, bare, () => _expired.add(null)),
      RetryInterceptor(bare, delay: retryDelay),
      SafeLogInterceptor(),
    ]);
  }

  late final Dio _dio;
  final _expired = StreamController<void>.broadcast();

  /// Émis quand le serveur refuse définitivement la session.
  Stream<void> get sessionExpired => _expired.stream;

  Future<Result<T>> send<T>(
    String method,
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? query,

    /// Chemin local de chaque fichier, par nom de champ.
    Map<String, String>? files,
    bool anonymous = false,
    required T Function(Map<String, dynamic> body) parse,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: files == null
            ? data
            : FormData.fromMap({
                ...?data,
                for (final MapEntry(:key, :value) in files.entries)
                  key: await MultipartFile.fromFile(value),
              }, ListFormat.multiCompatible),
        queryParameters: query,
        options: Options(
          method: method,
          extra: {anonymousKey: anonymous},
          listFormat: ListFormat.multiCompatible,
          // Une photo peut partir lentement en 3G.
          sendTimeout: files == null ? null : const Duration(minutes: 3),
        ),
      );
      final raw = response.data;
      final body = raw is Map
          ? Map<String, dynamic>.from(raw)
          : <String, dynamic>{};
      final status = response.statusCode ?? 0;
      return status >= 200 && status < 300
          ? Success(parse(body))
          : Failed(_failure(status, body));
    } on DioException catch (error) {
      return Failed(switch (error.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => const NetworkFailure(),
        _ => const ServerFailure(),
      });
    } on TypeError {
      // Réponse qui ne respecte pas le contrat de l'API.
      return const Failed(ServerFailure());
    }
  }

  Failure _failure(int status, Map<String, dynamic> body) => switch (status) {
    401 => const SessionExpiredFailure(),
    403 => ForbiddenFailure(code: body['code'] as String?),
    404 => const NotFoundFailure(),
    409 => ConflictFailure(code: body['code'] as String?),
    422 => ValidationFailure({
      if (body['errors'] case final Map<dynamic, dynamic> errors)
        for (final MapEntry(:key, :value) in errors.entries)
          if (value case [final String first, ...]) '$key': first,
    }),
    503 when body['code'] == 'payment_unavailable' =>
      const PaymentUnavailableFailure(),
    429 => const TooManyRequestsFailure(),
    _ => const ServerFailure(),
  };
}
