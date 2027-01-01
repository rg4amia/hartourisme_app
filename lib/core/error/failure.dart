sealed class Failure {
  const Failure();
}

/// Serveur injoignable ou réponse trop lente.
final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure();
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure({this.code});
  final String? code;
}

final class ValidationFailure extends Failure {
  const ValidationFailure(this.fields);

  /// Premier message du serveur pour chaque champ refusé.
  final Map<String, String> fields;
}

final class TooManyRequestsFailure extends Failure {
  const TooManyRequestsFailure();
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure();
}

/// L'action ne correspond plus à l'état du serveur.
final class ConflictFailure extends Failure {
  const ConflictFailure({this.code});
  final String? code;
}

/// Plus de place sur le téléphone, ou fichier illisible.
final class StorageFailure extends Failure {
  const StorageFailure();
}

/// Le prestataire de paiement ne répond pas.
final class PaymentUnavailableFailure extends Failure {
  const PaymentUnavailableFailure();
}

/// Erreur du serveur ou réponse inattendue.
final class ServerFailure extends Failure {
  const ServerFailure();
}
