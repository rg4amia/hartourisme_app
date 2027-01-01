import '../../../core/error/result.dart';
import 'user.dart';

abstract interface class AuthRepository {
  /// Le serveur a mis fin à la session.
  Stream<void> get sessionExpired;

  /// Profil enregistré sur l'appareil, disponible hors ligne.
  Future<User?> cachedUser();
  Future<Result<User>> fetchUser();
  Future<Result<User>> login({required String email, required String password});
  Future<Result<User>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });
  Future<Result<User>> verifyEmail(String code);
  Future<Result<void>> resendEmailCode();
  Future<Result<void>> requestPasswordReset(String email);
  Future<void> logout();

  /// Envoie les pièces d'identité ; le compte devient hôte, en attente.
  Future<Result<User>> sendHostDocuments({
    required String idNumber,
    required String idDocumentPath,
    required String proofOfAddressPath,
  });
}
