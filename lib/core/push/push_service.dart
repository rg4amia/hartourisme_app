/// Ce que désigne une notification : une réservation ou une conversation.
typedef PushTarget = ({String type, String id});

typedef PushNotice = ({String title, String body, PushTarget? target});

abstract interface class PushService {
  String get platform;

  /// Demande l'autorisation ; `null` si refusée ou si le service est absent.
  Future<String?> token();
  Stream<String> tokenChanges();

  /// Notifications touchées, application fermée ou en arrière-plan.
  Stream<PushTarget> opened();

  /// Reçues pendant que l'application est à l'écran.
  Stream<PushNotice> received();
}

/// Sans configuration Firebase : l'application fonctionne sans notifications.
class NoPush implements PushService {
  const NoPush();

  @override
  String get platform => 'android';
  @override
  Future<String?> token() async => null;
  @override
  Stream<String> tokenChanges() => const Stream.empty();
  @override
  Stream<PushTarget> opened() => const Stream.empty();
  @override
  Stream<PushNotice> received() => const Stream.empty();
}

/// Rattache le téléphone au compte connecté.
abstract interface class DeviceRegistry {
  Future<void> register(String token, String platform);
  Future<void> unregister(String token);
}
