import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'push_service.dart';

// `getToken` est déprécié au profit de l'inscription par identifiant
// d'installation, désactivée par défaut et qui change l'envoi côté serveur.
// ignore_for_file: deprecated_member_use

/// Firebase configuré à la compilation, sans `google-services.json`.
/// Android seulement pour l'instant : iOS demande un compte Apple Developer.
class FirebasePush implements PushService {
  FirebasePush._(this._messaging);

  final FirebaseMessaging _messaging;

  static Future<PushService> start() async {
    const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
    const appId = String.fromEnvironment('FIREBASE_APP_ID');
    const senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
    const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
    if (defaultTargetPlatform != TargetPlatform.android ||
        [apiKey, appId, senderId, projectId].any((value) => value.isEmpty)) {
      return const NoPush();
    }
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: apiKey,
          appId: appId,
          messagingSenderId: senderId,
          projectId: projectId,
        ),
      );
      return FirebasePush._(FirebaseMessaging.instance);
    } catch (_) {
      return const NoPush();
    }
  }

  @override
  String get platform => 'android';

  @override
  Future<String?> token() async {
    try {
      final settings = await _messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return null;
      }
      return await _messaging.getToken();
    } catch (_) {
      // Services Google absents ou réseau coupé.
      return null;
    }
  }

  @override
  Stream<String> tokenChanges() => _messaging.onTokenRefresh;

  @override
  Stream<PushTarget> opened() async* {
    final first = await _messaging.getInitialMessage();
    if (first != null) {
      if (_target(first) case final target?) yield target;
    }
    await for (final message in FirebaseMessaging.onMessageOpenedApp) {
      if (_target(message) case final target?) yield target;
    }
  }

  @override
  Stream<PushNotice> received() => FirebaseMessaging.onMessage.map(
    (message) => (
      title: message.notification?.title ?? '',
      body: message.notification?.body ?? '',
      target: _target(message),
    ),
  );

  PushTarget? _target(RemoteMessage message) {
    final type = message.data['type'];
    final id = message.data['${type}_id'] ?? message.data['conversation_id'];
    return type is String && id is String ? (type: type, id: id) : null;
  }
}
