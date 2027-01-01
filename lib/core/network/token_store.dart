import 'dart:convert';

import '../storage/secure_store.dart';

class SessionTokens {
  const SessionTokens({required this.access, required this.refresh});

  factory SessionTokens.fromJson(Map<String, dynamic> json) => SessionTokens(
    access: json['access_token'] as String,
    refresh: json['refresh_token'] as String,
  );

  final String access;
  final String refresh;
}

class TokenStore {
  TokenStore(this._store);

  static const _key = 'session_tokens';

  final SecureStore _store;
  SessionTokens? _cached;
  bool _loaded = false;

  Future<SessionTokens?> read() async {
    if (_loaded) return _cached;
    final raw = await _store.read(_key);
    if (_loaded) return _cached;
    _loaded = true;
    if (raw != null) {
      _cached = SessionTokens.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }
    return _cached;
  }

  Future<void> write(SessionTokens tokens) {
    _loaded = true;
    _cached = tokens;
    return _store.write(
      _key,
      jsonEncode({
        'access_token': tokens.access,
        'refresh_token': tokens.refresh,
      }),
    );
  }

  Future<void> clear() {
    _loaded = true;
    _cached = null;
    return _store.delete(_key);
  }
}
