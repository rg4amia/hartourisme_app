import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'token_store.dart';

/// À placer dans `Options.extra` pour les routes sans compte.
const anonymousKey = 'anonymous';

enum _Renewal { renewed, expired, unavailable }

/// Ajoute le jeton, et le renouvelle une seule fois même si plusieurs requêtes
/// reçoivent un 401 en même temps.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokens, this._bare, this._onExpired);

  final TokenStore _tokens;

  /// Client sans intercepteur, pour renouveler et rejouer sans boucle.
  final Dio _bare;
  final void Function() _onExpired;
  Future<_Renewal>? _renewing;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[anonymousKey] != true) {
      _authorize(options, await _tokens.read());
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final options = response.requestOptions;
    final sent = options.headers['Authorization'];
    if (response.statusCode != 401 || sent == null) {
      return handler.next(response);
    }

    try {
      final current = await _tokens.read();
      if (current == null) return handler.next(response);

      // Une autre requête a pu renouveler le jeton entre-temps.
      if (sent == 'Bearer ${current.access}') {
        final renewal = await (_renewing ??= _renew(
          current,
        ).whenComplete(() => _renewing = null));
        if (renewal == _Renewal.expired) return handler.next(response);
        if (renewal == _Renewal.unavailable) {
          return handler.reject(
            DioException.connectionError(
              requestOptions: options,
              reason: 'Renouvellement de session impossible',
            ),
          );
        }
      }

      _authorize(options, await _tokens.read());
      // Un formulaire déjà envoyé ne peut pas repartir tel quel.
      if (options.data case final FormData form) options.data = form.clone();
      handler.next(await _bare.fetch<dynamic>(options));
    } on DioException catch (error) {
      handler.reject(error);
    }
  }

  Future<_Renewal> _renew(SessionTokens used) async {
    final Response<dynamic> response;
    try {
      response = await _bare.post<dynamic>(
        'auth/refresh',
        data: {'refresh_token': used.refresh},
      );
    } on DioException {
      return _Renewal.unavailable;
    }

    // Déconnexion pendant l'appel : ne pas ressusciter la session.
    if ((await _tokens.read())?.refresh != used.refresh) {
      return _Renewal.expired;
    }

    final body = response.data;
    if (response.statusCode == 200 && body is Map && body['data'] is Map) {
      await _tokens.write(
        SessionTokens.fromJson(Map<String, dynamic>.from(body['data'] as Map)),
      );
      return _Renewal.renewed;
    }
    if (response.statusCode == 401) {
      await _tokens.clear();
      _onExpired();
      return _Renewal.expired;
    }
    // Panne du serveur : la session reste valable.
    return _Renewal.unavailable;
  }

  void _authorize(RequestOptions options, SessionTokens? tokens) {
    if (tokens == null) {
      options.headers.remove('Authorization');
    } else {
      options.headers['Authorization'] = 'Bearer ${tokens.access}';
    }
  }
}

/// Rejoue les lectures après une coupure. Jamais les écritures : le serveur a
/// pu les recevoir.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._bare, {this.delay = const Duration(seconds: 1)});

  final Dio _bare;
  final Duration delay;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    var error = err;
    for (var attempt = 1; attempt <= 2 && _canRetry(error); attempt++) {
      await Future<void>.delayed(delay * attempt);
      try {
        return handler.resolve(await _bare.fetch<dynamic>(err.requestOptions));
      } on DioException catch (next) {
        error = next;
      }
    }
    handler.next(error);
  }

  bool _canRetry(DioException error) =>
      error.requestOptions.method == 'GET' &&
      switch (error.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout => true,
        _ => false,
      };
}

/// Journal de développement : ni en-tête, ni corps, ni paramètre.
class SafeLogInterceptor extends Interceptor {
  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _log(response.requestOptions, '${response.statusCode}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log(err.requestOptions, err.type.name);
    handler.next(err);
  }

  void _log(RequestOptions options, String outcome) {
    if (kDebugMode) {
      debugPrint('[api] ${options.method} ${options.uri.path} → $outcome');
    }
  }
}
