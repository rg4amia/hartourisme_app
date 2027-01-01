import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Ouvre une page hors de l'application.
abstract interface class LinkOpener {
  /// Page de paiement : un onglet du navigateur, où l'application ne peut pas
  /// lire ce que le client saisit.
  Future<bool> openPayment(Uri page);

  Future<bool> openDocument(Uri file);
}

class DeviceLinkOpener implements LinkOpener {
  const DeviceLinkOpener();

  @override
  Future<bool> openPayment(Uri page) => _open(
    page,
    // Sur iOS, on passe par Safari : le retour à l'application, qui lance la
    // vérification, est alors toujours signalé.
    defaultTargetPlatform == TargetPlatform.iOS
        ? LaunchMode.externalApplication
        : LaunchMode.inAppBrowserView,
  );

  @override
  Future<bool> openDocument(Uri file) =>
      _open(file, LaunchMode.externalApplication);

  Future<bool> _open(Uri uri, LaunchMode mode) async {
    try {
      return await launchUrl(uri, mode: mode);
    } catch (_) {
      return false;
    }
  }
}
