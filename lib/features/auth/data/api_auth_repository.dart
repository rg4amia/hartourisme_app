import 'dart:convert';

import '../../../core/error/result.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/token_store.dart';
import '../../../core/storage/secure_store.dart';
import '../domain/auth_repository.dart';
import '../domain/user.dart';
import 'user_dto.dart';

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(
    this._api,
    this._tokens,
    this._store, {
    required this.deviceName,
  });

  static const _userKey = 'session_user';

  final ApiClient _api;
  final TokenStore _tokens;
  final SecureStore _store;
  final String deviceName;

  @override
  Stream<void> get sessionExpired => _api.sessionExpired;

  @override
  Future<User?> cachedUser() async {
    if (await _tokens.read() == null) return null;
    final raw = await _store.read(_userKey);
    if (raw == null) return null;
    return UserDto(jsonDecode(raw) as Map<String, dynamic>).toEntity();
  }

  @override
  Future<Result<User>> sendHostDocuments({
    required String idNumber,
    required String idDocumentPath,
    required String proofOfAddressPath,
  }) => _saveUser(
    _api.send(
      'POST',
      'host/verification',
      data: {'government_id_number': idNumber},
      files: {
        'id_document': idDocumentPath,
        'proof_of_address': proofOfAddressPath,
      },
      parse: _user,
    ),
  );

  @override
  Future<Result<User>> fetchUser() =>
      _saveUser(_api.send('GET', 'me', parse: _user));

  @override
  Future<Result<User>> login({
    required String email,
    required String password,
  }) => _openSession('auth/login', {'email': email, 'password': password});

  @override
  Future<Result<User>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) => _openSession('auth/register', {
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'password': password,
  });

  @override
  Future<Result<User>> verifyEmail(String code) => _saveUser(
    _api.send('POST', 'auth/email/verify', data: {'code': code}, parse: _user),
  );

  @override
  Future<Result<void>> resendEmailCode() =>
      _api.send<void>('POST', 'auth/email/code', parse: (_) {});

  @override
  Future<Result<void>> requestPasswordReset(String email) => _api.send<void>(
    'POST',
    'auth/forgot-password',
    data: {'email': email},
    anonymous: true,
    parse: (_) {},
  );

  @override
  Future<void> logout() async {
    // Hors ligne, l'appareil oublie quand même la session.
    await _api.send<void>('POST', 'auth/logout', parse: (_) {});
    await _tokens.clear();
    await _store.delete(_userKey);
  }

  Future<Result<User>> _openSession(
    String path,
    Map<String, dynamic> data,
  ) async {
    final result = await _api.send(
      'POST',
      path,
      data: {...data, 'device_name': deviceName},
      anonymous: true,
      parse: (body) {
        final session = body['data'] as Map<String, dynamic>;
        return (
          SessionTokens.fromJson(session),
          _checked(session['user'] as Map<String, dynamic>),
        );
      },
    );
    switch (result) {
      case Failed(:final failure):
        return Failed(failure);
      case Success(value: (final tokens, final user)):
        await _tokens.write(tokens);
        return _saveUser(Future.value(Success(user)));
    }
  }

  UserDto _user(Map<String, dynamic> body) =>
      _checked(body['data'] as Map<String, dynamic>);

  /// Convertit tout de suite, pour qu'une réponse invalide soit une erreur
  /// serveur et non un plantage plus tard.
  UserDto _checked(Map<String, dynamic> json) => UserDto(json)..toEntity();

  Future<Result<User>> _saveUser(Future<Result<UserDto>> request) async {
    switch (await request) {
      case Failed(:final failure):
        return Failed(failure);
      case Success(value: final dto):
        // Déconnexion pendant l'appel : ne rien réenregistrer.
        if (await _tokens.read() != null) {
          await _store.write(_userKey, jsonEncode(dto.toCache()));
        }
        return Success(dto.toEntity());
    }
  }
}
